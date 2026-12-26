// SPDX-License-Identifier: MIT

@preconcurrency import AVFoundation
import AppKit
@preconcurrency import ScreenCaptureKit

/// Films one region of the screen with only this app's windows in it, so menus
/// and popovers show and other apps never do.
final class Recorder: NSObject, SCStreamOutput, @unchecked Sendable {
    private let region: NSRect
    private let screen: NSScreen
    private let queue = DispatchQueue(label: "recorder")
    private var stream: SCStream?
    private var writer: AVAssetWriter?
    private var input: AVAssetWriterInput?
    // Used on `queue` only.
    private var startTime: CMTime?
    private var lastBefore: CMSampleBuffer?
    private var times: [Double] = []
    private var blankCount = 0

    @MainActor
    init(region: NSRect, screen: NSScreen) {
        self.region = region
        self.screen = screen
    }

    @MainActor
    private func setup() async throws -> (SCContentFilter, SCStreamConfiguration) {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
        guard let display = content.displays.first(where: { $0.displayID == id }),
            let app = content.applications.first(where: { $0.processID == getpid() })
        else { throw CocoaError(.featureUnsupported) }
        let filter = SCContentFilter(display: display, including: [app], exceptingWindows: [])
        let configuration = SCStreamConfiguration()
        configuration.sourceRect = CGRect(
            x: region.minX - screen.frame.minX, y: screen.frame.maxY - region.maxY, width: region.width,
            height: region.height)
        configuration.width = Int(region.width * 2)
        configuration.height = Int(region.height * 2)
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: 60)
        configuration.queueDepth = 8
        configuration.showsCursor = false
        configuration.pixelFormat = kCVPixelFormatType_32BGRA
        configuration.colorSpaceName = CGColorSpace.sRGB
        return (filter, configuration)
    }

    @MainActor
    func picture(to url: URL) async throws {
        let (filter, configuration) = try await setup()
        let image = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration)
        guard let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try data.write(to: url)
    }

    @MainActor
    func start(_ url: URL) async throws {
        try? FileManager.default.removeItem(at: url)
        let (filter, configuration) = try await setup()
        let writer = try AVAssetWriter(url: url, fileType: .mov)
        let input = AVAssetWriterInput(
            mediaType: .video,
            outputSettings: [
                AVVideoCodecKey: AVVideoCodecType.hevc,
                AVVideoWidthKey: configuration.width, AVVideoHeightKey: configuration.height,
                AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 80_000_000],
            ])
        input.expectsMediaDataInRealTime = true
        writer.add(input)
        writer.startWriting()
        (self.writer, self.input) = (writer, input)
        let stream = SCStream(filter: filter, configuration: configuration, delegate: nil)
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
        try await stream.startCapture()
        self.stream = stream
    }

    /// The film begins now, with the picture on screen.
    func mark() {
        queue.sync {
            let now = CMClockGetTime(CMClockGetHostTimeClock())
            writer?.startSession(atSourceTime: now)
            startTime = now
            let timing = CMSampleTimingInfo(duration: .invalid, presentationTimeStamp: now, decodeTimeStamp: .invalid)
            if let lastBefore, let first = try? CMSampleBuffer(copying: lastBefore, withNewTiming: [timing]) {
                input?.append(first)
            }
        }
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer buffer: CMSampleBuffer, of type: SCStreamOutputType) {
        let attachments = CMSampleBufferGetSampleAttachmentsArray(buffer, createIfNecessary: false)
        guard let info = (attachments as? [[SCStreamFrameInfo: Any]])?.first,
            (info[.status] as? Int) == SCFrameStatus.complete.rawValue
        else { return }
        guard !Self.isBlank(buffer) else {
            if startTime != nil { blankCount += 1 }
            return
        }
        guard let startTime else {
            lastBefore = buffer
            return
        }
        guard buffer.presentationTimeStamp > startTime, let input else { return }
        if input.isReadyForMoreMediaData, input.append(buffer) {
            times.append((buffer.presentationTimeStamp - startTime).seconds)
        }
    }

    /// Now and then macOS sends a black picture. A real one has the light
    /// backdrop in its corner.
    private static func isBlank(_ buffer: CMSampleBuffer) -> Bool {
        guard let image = buffer.imageBuffer else { return true }
        CVPixelBufferLockBaseAddress(image, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(image, .readOnly) }
        guard let pixels = CVPixelBufferGetBaseAddress(image)?.assumingMemoryBound(to: UInt8.self) else { return true }
        return pixels[0] < 100
    }

    /// Ends the film and reports its frames.
    @MainActor
    func finish(seconds: Double) async throws -> String {
        try await stream?.stopCapture()
        let (count, blank) = queue.sync {
            input?.markAsFinished()
            if let startTime {
                writer?.endSession(atSourceTime: startTime + CMTime(seconds: seconds, preferredTimescale: 600))
            }
            return (times.count, blankCount)
        }
        await writer?.finishWriting()
        guard writer?.status == .completed else { throw writer?.error ?? CocoaError(.fileWriteUnknown) }
        return "\(count) frames in \(seconds) s" + (blank > 0 ? " BLANK: \(blank)" : "")
    }
}
