// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin motion-numbers
struct PlayerCount: View {
    @State private var players = 8
    @State private var version = "1.2.9"

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 40) {
                Text("\(players) players").rollingNumber(Double(players))
                Text("v\(version)").rollingText(version)
            }
            .font(.title.weight(.semibold))
            Button("Refresh") { (players, version) = (players + 17, "1.3.0") }
                .glassButtonStyle()
        }
    }
}
// docs:end motion-numbers

// docs:begin motion-percent
struct DownloadProgress: View {
    /// From 0 to 1; nil while the size is unknown.
    let fraction: Double?

    var body: some View {
        RollingPercent(label: "Downloading", fraction: fraction)
            .frame(width: 280)
    }
}
// docs:end motion-percent

// docs:begin motion-transitions
struct NoticePanel: View {
    @State private var isShown = false

    var body: some View {
        VStack(spacing: 16) {
            Button(isShown ? "Hide" : "Show") {
                withAnimation(Motion.standard) { isShown.toggle() }
            }
            .glassButtonStyle()
            if isShown {
                HStack(spacing: 14) {
                    card("Rise").transition(.motionRise)
                    card("Slide").transition(.motionSlide(edge: .trailing))
                    card("Pop").transition(.motionPop)
                    card("Blur").transition(.glassBlur.combined(with: .opacity))
                }
            }
        }
        .frame(height: 110, alignment: .top)
    }

    private func card(_ name: String) -> some View {
        Text(name).frame(width: 74, height: 44)
            .background(.background, in: RoundedRectangle(cornerRadius: 10))
    }
}
// docs:end motion-transitions

// docs:begin motion-blur
struct WeatherCard: View {
    @State private var city = "Tokyo"

    var body: some View {
        VStack(spacing: 14) {
            Text(city == "Tokyo" ? "Tokyo 18°" : "Oslo 4°")
                .font(.title.weight(.semibold))
                .glassBlurPulse(city)
            Button("Next city") { city = city == "Tokyo" ? "Oslo" : "Tokyo" }
                .glassButtonStyle()
        }
    }
}
// docs:end motion-blur

// docs:begin motion-hold
struct Library<Sidebar: View, Page: View>: View {
    @State private var columns = NavigationSplitViewVisibility.all
    @ViewBuilder let sidebar: Sidebar
    @ViewBuilder let page: Page

    var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            sidebar
        } detail: {
            page.glassBlurPulse(columns, hold: 0.48)
        }
    }
}
// docs:end motion-hold

// docs:begin motion-focus
struct BackupCard: View {
    let fraction: Double

    var body: some View {
        Label("World backup", systemImage: "externaldrive.fill")
            .font(.title2)
            .glassProgressFocus(fraction)
    }
}
// docs:end motion-focus

/// Runs `fraction` from 0 to 1 in steps, as progress events arrive.
private struct Progress<Content: View>: View {
    @ViewBuilder let content: (Double) -> Content
    @State private var fraction = 0.0

    var body: some View {
        content(fraction).task {
            while !Task.isCancelled, fraction < 1 {
                try? await Task.sleep(for: .milliseconds(420))
                fraction = min(fraction + 0.13, 1)
            }
        }
    }
}

extension Example {
    static let motion: [Example] = [
        Example("motion-numbers", height: 140, duration: 3.4) {
            PlayerCount()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Refresh")
            await hand.wait(1.2)
            await hand.rest()
        },
        Example("motion-percent", height: 100, duration: 4.4) { Progress { DownloadProgress(fraction: $0) } },
        Example("motion-transitions", height: 150, duration: 4.2) {
            NoticePanel()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Show")
            await hand.wait(1.1)
            await hand.click("Hide", over: 0.2)
            await hand.wait(0.6)
            await hand.rest()
        },
        Example("motion-blur", height: 140, duration: 4) {
            WeatherCard()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Next city")
            await hand.wait(0.9)
            await hand.click("Next city", over: 0.2)
            await hand.wait(0.7)
            await hand.rest()
        },
        Example("motion-focus", height: 100, duration: 4.4) { Progress { BackupCard(fraction: $0) } },
    ]
}
