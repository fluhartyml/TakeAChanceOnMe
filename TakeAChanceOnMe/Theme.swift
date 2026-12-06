//
//  Theme.swift
//  TakeAChanceOnMe
//
//  One gradient and one set of colors for every screen.
//

import SwiftUI

// REM: HIG review 2026-12-06, his pick "all now". The old gradient (0.6,0.7,1.0 → 0.8,0.6,1.0)
// put white text at about 2:1 contrast; Apple's minimum is 4.5:1. These two colors keep the
// same blue-to-violet look but measure about 6.2:1 and 6.5:1 against white.
// REM: With Increase Contrast on, the gradient darkens further (≈ 9:1).
// REM: The gradient is the app's look, so it stays the same in Light and Dark Mode.
enum Theme {
    static func gradient(_ contrast: ColorSchemeContrast) -> LinearGradient {
        let k = contrast == .increased ? 0.7 : 1.0
        return LinearGradient(
            colors: [
                Color(red: 0.26 * k, green: 0.33 * k, blue: 0.80 * k),
                Color(red: 0.45 * k, green: 0.24 * k, blue: 0.78 * k)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Text on a white Generate button: the gradient's own deep violet.
    static let onWhite = Color(red: 0.24, green: 0.16, blue: 0.52)

    /// Number entry boxes: light gray with black digits (about 11:1).
    static let field = Color(white: 0.85)

    /// Widest the content grows on iPad, so it stays one comfortable column.
    static let maxContentWidth: CGFloat = 560
}

/// The full-screen gradient behind each tab.
struct ThemeBackground: View {
    @Environment(\.colorSchemeContrast) private var contrast
    var body: some View {
        Theme.gradient(contrast).ignoresSafeArea()
    }
}

/// Apple's prominent button, white with violet text, for the one Generate per screen.
struct GenerateButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text("Generate")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.onWhite)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: 16))
        .controlSize(.extraLarge)
        .tint(.white)
    }
}
