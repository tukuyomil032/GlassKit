// SPDX-License-Identifier: MIT

import GlassKit
import Observation
import SwiftUI

enum PlaygroundPage: String, CaseIterable, Identifiable {
    case pluginLibrary
    case fileBrowser
    case documentEditor
    case glassSurface
    case buttons
    case pressMotion
    case liquidBar
    case morphingBar
    case segmentedPicker
    case searchField
    case choiceButton
    case textField
    case rollingValues
    case customSample

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pluginLibrary: "Plugin Library"
        case .fileBrowser: "File Browser"
        case .documentEditor: "Document Editor"
        case .glassSurface: "Glass Surface"
        case .buttons: "Buttons"
        case .pressMotion: "Press Motion"
        case .liquidBar: "Glass Liquid Bar"
        case .morphingBar: "Morphing Bar"
        case .segmentedPicker: "Segmented Picker"
        case .searchField: "Search Field"
        case .choiceButton: "Choice Button"
        case .textField: "Text Field"
        case .rollingValues: "Rolling Values"
        case .customSample: "Custom Sample"
        }
    }

    var symbol: String {
        switch self {
        case .pluginLibrary: "square.grid.2x2"
        case .fileBrowser: "folder"
        case .documentEditor: "doc.richtext"
        case .glassSurface: "square.on.circle"
        case .buttons: "button.horizontal"
        case .pressMotion: "hand.point.up.left"
        case .liquidBar: "rectangle.bottomthird.inset.filled"
        case .morphingBar: "rectangle.3.group"
        case .segmentedPicker: "slider.horizontal.3"
        case .searchField: "magnifyingglass"
        case .choiceButton: "list.bullet.circle"
        case .textField: "character.cursor.ibeam"
        case .rollingValues: "number"
        case .customSample: "hammer"
        }
    }

    var summary: String {
        switch self {
        case .pluginLibrary: "Search, filter, and install packages in a storefront layout."
        case .fileBrowser: "Arrange navigation, search, sorting, and file selection in one window."
        case .documentEditor: "Combine a morphing toolbar, document title, and editing controls."
        case .glassSurface: "Shape, tint, and interaction for a glass surface."
        case .buttons: "Button emphasis, control size, and enabled state."
        case .pressMotion: "Spring press, pointer reach, and scripted stretch."
        case .liquidBar: "Grouped toolbar slots, visibility, and melt behavior."
        case .morphingBar: "Groups that animate as controls appear and disappear."
        case .segmentedPicker: "A sliding glass selection across labeled options."
        case .searchField: "Search input, clear action, and focus treatment."
        case .choiceButton: "A glass button that presents a grouped choice list."
        case .textField: "Text entry with glass press and focus feedback."
        case .rollingValues: "Animated numeric text and determinate progress."
        case .customSample: "A source file you can edit and rebuild locally."
        }
    }

    static var appPreviews: [PlaygroundPage] { [.pluginLibrary, .fileBrowser, .documentEditor] }

    static var components: [PlaygroundPage] { allCases.filter { !appPreviews.contains($0) } }

    var isAppPreview: Bool { Self.appPreviews.contains(self) }
}

enum RenderingMode: String, CaseIterable, Identifiable {
    case systemGlass
    case materialFallback

    var id: String { rawValue }

    var title: String {
        switch self {
        case .systemGlass: "System Glass"
        case .materialFallback: "Material Fallback"
        }
    }

    var shortTitle: String {
        switch self {
        case .systemGlass: "System Glass"
        case .materialFallback: "Fallback"
        }
    }
}

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum SurfaceShapeOption: String, CaseIterable, Identifiable {
    case capsule
    case roundedRectangle
    case circle

    var id: String { rawValue }

    var title: String {
        switch self {
        case .capsule: "Capsule"
        case .roundedRectangle: "Rounded Rectangle"
        case .circle: "Circle"
        }
    }

    var shape: AnyShape {
        switch self {
        case .capsule: AnyShape(Capsule())
        case .roundedRectangle: AnyShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        case .circle: AnyShape(Circle())
        }
    }
}

enum TintOption: String, CaseIterable, Identifiable {
    case none
    case blue
    case purple
    case teal
    case orange

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    var color: Color? {
        switch self {
        case .none: nil
        case .blue: .blue
        case .purple: .purple
        case .teal: .teal
        case .orange: .orange
        }
    }
}

enum ButtonSizeOption: String, CaseIterable, Identifiable {
    case mini
    case small
    case regular
    case large

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    var controlSize: ControlSize {
        switch self {
        case .mini: .mini
        case .small: .small
        case .regular: .regular
        case .large: .large
        }
    }
}

@MainActor
@Observable
final class PlaygroundState {
    var selectedPage: PlaygroundPage? = .pluginLibrary
    var renderingMode: RenderingMode = .systemGlass
    var appearanceMode: AppearanceMode = .dark
    var reducesMotion = false
    var slowdown = 1.0
    var isInspectorVisible = true

    var pressStyle: GlassPressStyle = .spring
    var meltStyle: GlassMeltStyle = .custom

    var surfaceShape: SurfaceShapeOption = .capsule
    var surfaceTint: TintOption = .blue
    var surfaceIsInteractive = true

    var isButtonProminent = true
    var buttonSize: ButtonSizeOption = .regular
    var isButtonEnabled = true

    var simulatesPress = false
    var pressDragDistance = 80.0

    var showsNavigationSlots = true
    var showsActionSlots = true
    var showsSearchSlot = true

    var showsPrimaryMorphGroup = true
    var showsSecondaryMorphGroup = true

    var showsSegmentTitles = true
    var selectedSegment = "Browse"

    var searchText = ""
    var selectedChoice = "Automatic"
    var textFieldValue = "GlassKit"
    var rollingValue = 68.0
    var showsIndeterminateProgress = false

    var selectedPluginTab = "Discover"
    var selectedLibrarySort = "Relevance"
    var selectedLibraryCategory = "All Categories"
    var selectedFileLayout = "Icons"
    var selectedFileSort = "Name"
    var selectedFileLocation = "Documents"
    var selectedFileID = "glasskit"
    var selectedDocumentSection = "Draft"
    var selectedDocumentOutline = "Introduction"
    var installedPackages: Set<String> = ["swift-collections", "swift-format"]

    var glassAppearance: GlassAppearance {
        GlassAppearance(
            forcesFallback: renderingMode == .materialFallback,
            slowdown: slowdown,
            reducesMotion: reducesMotion
        )
    }

    var speedTitle: String {
        switch slowdown {
        case 1: "1×"
        case 2: "½×"
        default: "¼×"
        }
    }

    func resetAll() {
        selectedPage = .pluginLibrary
        renderingMode = .systemGlass
        appearanceMode = .dark
        reducesMotion = false
        slowdown = 1
        isInspectorVisible = true
        pressStyle = .spring
        meltStyle = .custom
        surfaceShape = .capsule
        surfaceTint = .blue
        surfaceIsInteractive = true
        isButtonProminent = true
        buttonSize = .regular
        isButtonEnabled = true
        simulatesPress = false
        pressDragDistance = 80
        showsNavigationSlots = true
        showsActionSlots = true
        showsSearchSlot = true
        showsPrimaryMorphGroup = true
        showsSecondaryMorphGroup = true
        showsSegmentTitles = true
        selectedSegment = "Browse"
        searchText = ""
        selectedChoice = "Automatic"
        textFieldValue = "GlassKit"
        rollingValue = 68
        showsIndeterminateProgress = false
        selectedPluginTab = "Discover"
        selectedLibrarySort = "Relevance"
        selectedLibraryCategory = "All Categories"
        selectedFileLayout = "Icons"
        selectedFileSort = "Name"
        selectedFileLocation = "Documents"
        selectedFileID = "glasskit"
        selectedDocumentSection = "Draft"
        selectedDocumentOutline = "Introduction"
        installedPackages = ["swift-collections", "swift-format"]
    }
}
