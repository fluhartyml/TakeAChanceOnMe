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
// REM: The gradient is the app's look and it is a dark background, so the app uses Apple's dark
// appearance everywhere (TakeAChanceOnMeApp). Titles, rows and the tab bar then get their
// readable colors from the system instead of from hand-picked ones.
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

    /// Widest the main button grows on iPad.
    static let maxContentWidth: CGFloat = 560
}

/// The full-screen gradient behind each tab.
struct ThemeBackground: View {
    @Environment(\.colorSchemeContrast) private var contrast
    var body: some View {
        Theme.gradient(contrast).ignoresSafeArea()
    }
}

extension View {
    // REM: His word 2026-12-06: "dont do custom code is should comply with apples HIG". Every
    // screen is Apple's NavigationStack + Form or List. The gradient is the only look added.
    func themedScreen() -> some View {
        scrollContentBackground(.hidden)
            .background { ThemeBackground() }
    }

    // REM: Build 15 on his iPhone, 2026-12-06: the tab bar covered Generate and Send Feedback,
    // because they scrolled with the page. Apple's safeAreaBar keeps the screen's main button
    // directly above the tab bar at every text size, and the page scrolls behind it.
    func mainButton(_ title: String, action: @escaping () -> Void) -> some View {
        safeAreaBar(edge: .bottom) {
            Button(action: action) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Theme.onWhite)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.extraLarge)
            .tint(.white)
            .frame(maxWidth: Theme.maxContentWidth)
            .padding()
        }
    }
}
