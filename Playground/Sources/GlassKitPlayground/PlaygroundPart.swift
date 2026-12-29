// SPDX-License-Identifier: MIT

/// The parts listed on the left of the Playground.
enum PlaygroundPart: String, CaseIterable, Identifiable {
    case glassMotion, tearOff, breadcrumbs, morphingBar, segmented, search, choice, buttons, textField, numbers
    case tilt, blur

    var id: Self { self }

    @MainActor var title: String { text("part.\(rawValue)") }

    var symbol: String {
        switch self {
        case .glassMotion: "drop"
        case .tearOff: "drop.degreesign"
        case .breadcrumbs: "chevron.forward.2"
        case .morphingBar: "rectangle.3.group"
        case .segmented: "slider.horizontal.below.rectangle"
        case .search: "magnifyingglass"
        case .choice: "list.bullet.circle"
        case .buttons: "button.horizontal"
        case .textField: "character.cursor.ibeam"
        case .numbers: "number"
        case .tilt: "rotate.3d"
        case .blur: "aqi.medium"
        }
    }
}
