//
//  AboutView.swift
//  TakeAChanceOnMe
//
//  Created by Michael Fluharty on 4/6/26.
//

import SwiftUI
import MessageUI

struct AboutView: View {
    @State private var showingFeedback = false
    // REM: HIG review 2026-12-06 — the die icon scales with the text-size setting.
    @ScaledMetric(relativeTo: .largeTitle) private var iconSize: CGFloat = 60

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "v\(v) (\(b))"
    }

    var body: some View {
        ZStack {
            // REM: HIG review 2026-12-06 — shared higher-contrast gradient (Theme.swift).
            ThemeBackground()

            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Image(systemName: "die.face.6.fill")
                            .font(.system(size: iconSize))
                            .accessibilityHidden(true)
                            .foregroundStyle(.white)

                        Text("TakeAChanceOnMe")
                            .font(.title2.weight(.bold).monospaced())
                            .foregroundStyle(.white)

                        Text(version)
                            .font(.body.monospaced())
                            .foregroundStyle(.white)

                        Text("Pick a number, take a chance.")
                            .font(.body.monospaced())
                            .foregroundStyle(.white)
                    }
                    .padding(.top, 40)

                    VStack(spacing: 12) {
                        aboutRow("Michael Lee Fluharty", icon: "person.fill")
                        aboutRow("Engineered with Claude by Anthropic", icon: "cpu")
                        Divider().overlay(.white.opacity(0.2))
                        aboutRow("CC BY-SA 4.0", icon: "doc.text.fill")
                    }
                    .padding(16)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    Button {
                        showingFeedback = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "envelope.fill")
                                .font(.body)
                            Text("Send Feedback")
                                .font(.body.weight(.semibold).monospaced())
                        }
                        .foregroundStyle(Theme.onWhite)
                        .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.roundedRectangle(radius: 12))
                    .controlSize(.large)
                    .tint(.white)
                    .sheet(isPresented: $showingFeedback) {
                        FeedbackView(appName: "TakeAChanceOnMe")
                    }
                }
                .padding(20)
                .frame(maxWidth: Theme.maxContentWidth)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func aboutRow(_ text: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(.white)
                .accessibilityHidden(true)
            Text(text)
                .font(.body.monospaced())
                .foregroundStyle(.white)
            Spacer()
        }
    }
}
