//
//  AboutView.swift
//  TakeAChanceOnMe
//
//  Created by Michael Fluharty on 4/6/26.
//

import SwiftUI

struct AboutView: View {
    @State private var showingFeedback = false
    @ScaledMetric(relativeTo: .largeTitle) private var dieSize: CGFloat = 64

    var body: some View {
        NavigationStack {
            List {
                Section {
                    // REM: His question, 2026-12-06: "whered the die glyph go?" It is back.
                    VStack(spacing: 4) {
                        Image(systemName: "die.face.6.fill")
                            .font(.system(size: dieSize))
                            .foregroundStyle(.tint)
                            .accessibilityHidden(true)
                        Text(AppInfo.name)
                            .font(.headline)
                        Text("Pick a number, take a chance.")
                            .font(.subheadline)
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
                }

                Section {
                    LabeledContent("Version", value: "\(AppInfo.version) (\(AppInfo.build))")
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Version")
                        .accessibilityValue("\(AppInfo.version), build \(AppInfo.build)")
                        .accessibilityIdentifier("about.version")
                    LabeledContent("Created by", value: "Michael Lee Fluharty")
                    LabeledContent("Engineered with", value: "Claude by Anthropic")
                    Link("License: CC BY-SA 4.0", destination: AppInfo.license)
                        .accessibilityIdentifier("about.license")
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

#Preview {
    AboutView()
}
