//
//  AboutView.swift
//  TakeAChanceOnMe
//
//  Created by Michael Fluharty on 4/6/26.
//

import SwiftUI

struct AboutView: View {
    @State private var showingFeedback = false
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        NavigationStack {
            List {
                Section {
                    // REM: His question, 2026-12-06: "whered the die glyph go?" It is back.
                    VStack(spacing: 4) {
                        Image(systemName: "die.face.6.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.tint)
                            .accessibilityHidden(true)
                        Text(AppInfo.name)
                            .font(.headline)
                        // The tagline steps aside at the largest sizes, so the links fit.
                        if !textSize.isAccessibilitySize {
                            Text("Pick a number, take a chance.")
                                .font(.subheadline)
                        }
                        Text("Version \(AppInfo.version) (\(AppInfo.build))")
                            .font(.subheadline)
                            .accessibilityLabel("Version \(AppInfo.version), build \(AppInfo.build)")
                            .accessibilityIdentifier("about.version")
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                    .listRowInsets(.vertical, 0)
                }

                Section {
                    Button("Send Feedback", systemImage: "envelope") { showingFeedback = true }
                        .accessibilityIdentifier("about.feedback")
                    ShareLink("Share This App", item: AppInfo.store)
                        .accessibilityIdentifier("about.share")
                    Link(destination: AppInfo.support) { Label("Support", systemImage: "questionmark.circle") }
                        .accessibilityIdentifier("about.support")
                    Link(destination: AppInfo.privacy) { Label("Privacy Policy", systemImage: "hand.raised") }
                        .accessibilityIdentifier("about.privacy")
                    // REM: His word 2026-12-06: "you shouldnt really need to scroll in take a chance
                    // on me". The credits have their own page, so this one fits at large text.
                    NavigationLink("Credits") { CreditsView() }
                        .accessibilityIdentifier("about.credits")
                }
            }
            .compactScreen()
            .navigationTitle("About")
            .sheet(isPresented: $showingFeedback) {
                FeedbackView()
            }
        }
    }
}

private struct CreditsView: View {
    var body: some View {
        List {
            LabeledContent("Created by", value: "Michael Lee Fluharty")
            LabeledContent("Engineered with", value: "Claude by Anthropic")
            Link("License: CC BY-SA 4.0", destination: AppInfo.license)
                .accessibilityIdentifier("about.license")
        }
        .compactScreen()
        .navigationTitle("Credits")
    }
}

#Preview {
    AboutView()
}
