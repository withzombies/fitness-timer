import SwiftUI

enum TimerTheme {
    static let background = Color(rgb: 0x0B0B0C)
    static let surface = Color(rgb: 0x18181A)
    static let raised = Color(rgb: 0x26262A)
    static let outline = Color(rgb: 0x3A3A3F)
    static let chalk = Color(rgb: 0xF4F2EE)
    static let secondary = Color(rgb: 0xA3A09A)
    static let orange = Color(rgb: 0xFF6B1A)
    static let blue = Color(rgb: 0x4DA3FF)

    /// The screen colour for a phase tint, and the ink that reads on it.
    static func background(_ tint: PhaseTint) -> Color {
        switch tint {
        case .neutral: background
        case .work: orange
        case .rest: blue
        }
    }

    static func ink(_ tint: PhaseTint) -> Color {
        tint == .neutral ? chalk : background
    }

    static func body(_ size: CGFloat = 17, strong: Bool = false) -> Font {
        .custom(strong ? "Barlow-SemiBold" : "Barlow-Regular", size: size, relativeTo: .body)
    }

    static func digits(_ size: CGFloat, bold: Bool = false) -> Font {
        .custom(bold ? "BarlowCondensed-Bold" : "BarlowCondensed-SemiBold", size: size, relativeTo: .largeTitle)
            .monospacedDigit()
    }
}

private extension Color {
    init(rgb: UInt32) {
        self.init(red: Double((rgb >> 16) & 255) / 255,
                  green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
    }
}
