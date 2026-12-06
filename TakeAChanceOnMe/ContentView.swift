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

    // REM: HIG review 2026-12-06. The big result number scales with the text-size setting
    // (Dynamic Type) instead of a fixed 120 pt, and shrinks to fit when space is short.
    @ScaledMetric(relativeTo: .largeTitle) private var resultSize: CGFloat = 120

    var body: some View {
        ZStack {
            ThemeBackground()
                .onTapGesture { isInputFocused = false }

            // REM: HIG review 2026-12-06, the item Claude found in his 16e screenshot: the old
            // fixed spacing (60 pt top, 40 pt gaps, 40 pt bottom) was taller than the room above
            // the tab bar, so the tab bar covered half of Generate. Now the gaps are flexible and
            // everything stays inside the safe area. At the largest text sizes, when it can't
            // fit, the screen scrolls instead of overlapping.
            ViewThatFits(in: .vertical) {
                content(flexible: true)
                ScrollView { content(flexible: false) }
                    .scrollDismissesKeyboard(.interactively)
            }
            .frame(maxWidth: Theme.maxContentWidth)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isInputFocused = false }
            }
        }
    }

    @ViewBuilder
    private func content(flexible: Bool) -> some View {
        VStack(spacing: 20) {
            Text("Take A Chance On Me")
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 12)

            if flexible { Spacer(minLength: 8) }

            Group {
                if let number = generatedNumber {
                    Text(formatNumber(number))
                        .foregroundStyle(.white)
                        .accessibilityLabel("Result \(formatNumber(number))")
                } else {
                    // REM: Large text needs 3:1; white at 80% on the gradient is about 4:1.
                    Text("?")
                        .foregroundStyle(.white.opacity(0.8))
                        .accessibilityLabel("No result yet")
                }
            }
            .font(.system(size: resultSize, weight: .bold, design: .rounded))
            .minimumScaleFactor(0.2)
            .lineLimit(1)

            if flexible { Spacer(minLength: 8) }

            VStack(spacing: 10) {
                Text("Maximum Number")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)

                // REM: HIG review 2026-12-06. A spoken name for VoiceOver, and a "100" hint when
                // the box is empty. The comma in results stays: his apps are USA only (his 11-10).
                TextField("Maximum Number", text: $inputText, prompt: Text("100").foregroundStyle(.black.opacity(0.5)))
                    .font(.title.weight(.medium))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .padding(12)
                    .background(Theme.field, in: RoundedRectangle(cornerRadius: 12))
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

                Text("Range: 1 to \(formatNumber(maxNumber))")
                    .font(.body)
                    .foregroundStyle(.white)
            }

            GenerateButton(action: generateNumber)
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 32)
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
