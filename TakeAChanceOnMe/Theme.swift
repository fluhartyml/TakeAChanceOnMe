//
//  Theme.swift
//  TakeAChanceOnMe
//
//  One gradient and one set of colors for every screen.
//

import SwiftUI

// REM: His question 2026-12-06 11:13: "why doesnt light mode dark mode change the black
// background?" The app was locked to dark. Now it follows the setting: the app's original pale
// gradient in Light Mode, the deep one in Dark Mode. Text, rows and buttons use system colors,
// which read on both.
/// The gradient behind each tab, the app's only look of its own.
struct ThemeBackground: View {
    @Environment(\.colorScheme) private var scheme

    private var colors: [Color] {
        scheme == .dark
            ? [Color(red: 0.26, green: 0.33, blue: 0.80), Color(red: 0.45, green: 0.24, blue: 0.78)]
            : [Color(red: 0.6, green: 0.7, blue: 1.0), Color(red: 0.8, green: 0.6, blue: 1.0)]
    }

    var body: some View {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
    }
}

extension View {
    // REM: His word 2026-12-06: "dont do custom code is should comply with apples HIG". Every
    // screen is Apple's NavigationStack + Form or List. The gradient is the only look added.
    func themedScreen() -> some View {
        // REM: He asked for Dice Bag and About to fit with no scrolling (2026-12-06 11:04, via
        // Grok), at the large text size he uses. Inline titles and compact spacing make the
        // room; the page still scrolls when the text is too large to fit.
        scrollContentBackground(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .listSectionSpacing(.compact)
            .contentMargins(.top, 8, for: .scrollContent)
            .navigationBarTitleDisplayMode(.inline)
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
                    .foregroundStyle(Color(.systemBackground))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(.primary)
            .frame(maxWidth: 560)
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }
}
