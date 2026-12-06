//
//  ContentView.swift
//  TakeAChanceOnMe
//
//  Random number generator with gradient background
//

import SwiftUI

struct ContentView: View {
    @State private var maxNumber: Int = 100
    @State private var generatedNumber: Int?
    @State private var inputText: String = "100"
    @FocusState private var isInputFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(generatedNumber.map(formatNumber) ?? "?")
                        .font(.largeTitle.bold().scaled(by: 3))
                        .lineLimit(1)
                        .minimumScaleFactor(0.3)
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel(generatedNumber.map { "Result \(formatNumber($0))" } ?? "No result yet")
                }

                Section {
                    // REM: His wording, 2026-12-06: "maximum should be more instructive than vague",
                    // "pick a number 1 to [ 100 ]".
                    LabeledContent("Pick a number 1 to") {
                        TextField("Maximum Number", text: $inputText, prompt: Text("100"))
                            .multilineTextAlignment(.trailing)
                            .textFieldStyle(.roundedBorder)
                            .frame(minWidth: 64)
                            .fixedSize()
                            .keyboardType(.numberPad)
                            .focused($isInputFocused)
                            .accessibilityLabel("Maximum number")
                            .onChange(of: inputText) { _, newValue in
                                // Only allow positive integers up to 100
                                let filtered = newValue.filter { $0.isNumber }
                                if filtered != newValue {
                                    inputText = filtered
                                }

                                if let number = Int(filtered), number >= 1 {
                                    if number > 100 {
                                        maxNumber = 100
                                        inputText = "100"
                                    } else {
                                        maxNumber = number
                                    }
                                } else if filtered.isEmpty {
                                    maxNumber = 1
                                }
                            }
                    }
                    // REM: The box alone is a small target; a tap anywhere on the row opens it.
                    .contentShape(Rectangle())
                    .onTapGesture { isInputFocused = true }
                } footer: {
                    Text("Enter any number up to 100.")
                        .foregroundStyle(Color.primary)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .themedScreen()
            .mainButton("Generate", action: generateNumber)
            .navigationTitle("Take A Chance")
            .toolbar {
                // REM: Done is in the navigation bar, not over the keyboard, where it covered Generate.
                if isInputFocused {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { isInputFocused = false }
                    }
                }
            }
        }
    }

    private func generateNumber() {
        // Dismiss keyboard when generating
        isInputFocused = false

        guard maxNumber >= 1 else {
            generatedNumber = nil
            return
        }

        // Generate from 1 to maxNumber (inclusive)
        generatedNumber = Int.random(in: 1...maxNumber)
    }

    private func formatNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }
}

#Preview {
    ContentView()
}
