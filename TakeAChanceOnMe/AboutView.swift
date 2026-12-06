//
//  AboutView.swift
//  TakeAChanceOnMe
//
//  Created by Michael Fluharty on 4/6/26.
//

import SwiftUI

struct AboutView: View {
    @State private var showingFeedback = false

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "v\(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Group {
                        Text("Take A Chance On Me")
                            .font(.headline)
                        Text("Pick a number, take a chance.")
                        LabeledContent("Version", value: version)
                    }
                    .listRowInsets(.vertical, 6)
                }
                Section {
                    Group {
                        Label("Michael Lee Fluharty", systemImage: "person.fill")
                        Label("Engineered with Claude by Anthropic", systemImage: "cpu")
                        Label("CC BY-SA 4.0", systemImage: "doc.text.fill")
                    }
                    .listRowInsets(.vertical, 6)
                }
                .listItemTint(.monochrome)
            }
            .themedScreen()
            .mainButton("Send Feedback") { showingFeedback = true }
            .navigationTitle("About")
            .sheet(isPresented: $showingFeedback) {
                FeedbackView(appName: "TakeAChanceOnMe")
            }
        }
    }
}
