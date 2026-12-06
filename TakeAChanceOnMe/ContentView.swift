//
//  ContentView.swift
//  TakeAChanceOnMe
//
//  Picks one random number from 1 to a number you choose.
//

import SwiftUI

struct ContentView: View {
    // REM: The number and the last result survive closing the app, like the dice (audit 2 item 12).
    @AppStorage("chanceMaximum") private var savedMaximum = 100
    @AppStorage("chanceResult") private var savedResult = 0
    @State private var maximum: Int? = UserDefaults.standard.object(forKey: "chanceMaximum") as? Int ?? 100
    @State private var rollCount = 0
    @FocusState private var isEditing: Bool
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.verticalSizeClass) private var heightClass

    private var isReady: Bool { NumberRule.isValid(maximum) }

    private var rowLayout: AnyLayout {
        // REM: Build 22 on his phone, 2026-12-06 14:03: at large text the label squeezed the box
        // until it read "1..." instead of "100". Now the label goes above the box sooner.
        textSize >= .xxLarge
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
    }

    var body: some View {
        NavigationStack {
            Form {
                // REM: His ask, 2026-12-06: "a hero image of the blue dice glyph". It steps aside
                // when the phone is sideways or the text is at its largest, so nothing scrolls.
                if heightClass != .compact, textSize <= .accessibility2 {
                    Section {
                        HeroDie()
                    }
                }

                Section {
                    ResultNumber(result: savedResult == 0 ? nil : savedResult)
                        // Apple has no larger style than Large Title, so this one scales from it
                        // and stops growing before it pushes the number box off the screen.
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                }

                Section {
                    // REM: His wording, 2026-12-06: "pick a number 1 to [ 100 ]". The spoken name
                    // is the same words, so Voice Control can use what is on the screen.
                    rowLayout {
                        Text("Pick a number 1 to")
                            .layoutPriority(1)
                            .accessibilityHidden(true)
                        NumberField(title: "Pick a number 1 to", number: $maximum)
                            .focused($isEditing)
                            .accessibilityIdentifier("chance.max")
                    }
                } footer: {
                    if !isReady {
                        Text("Enter a number from 1 to 100.")
                            .foregroundStyle(.red)
                            .accessibilityIdentifier("chance.error")
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .compactScreen()
            .generateButton(id: "chance.generate", isEnabled: isReady, action: generate)
            .navigationTitle("Take A Chance")
            .toolbar {
                if isEditing {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { isEditing = false }
                            .accessibilityIdentifier("chance.done")
                    }
                }
            }
            .sensoryFeedback(.success, trigger: rollCount)
            .onChange(of: maximum) { _, newValue in
                if let newValue, NumberRule.isValid(newValue) { savedMaximum = newValue }
            }
        }
    }

    private func generate() {
        guard let maximum, isReady else { return }
        isEditing = false
        savedResult = Int.random(in: 1...maximum)
        rollCount += 1
        AccessibilityNotification.Announcement("Result \(savedResult)").post()
    }
}

private struct ResultNumber: View {
    let result: Int?
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 96

    var body: some View {
        Text(result.map(String.init) ?? "?")
            .font(.system(size: size, weight: .bold))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity)
            .accessibilityLabel("Result")
            .accessibilityValue(result.map(String.init) ?? "No result yet")
            .accessibilityIdentifier("chance.result")
    }
}

#Preview {
    ContentView()
}
