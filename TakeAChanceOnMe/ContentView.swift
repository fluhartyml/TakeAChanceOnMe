//
//  ContentView.swift
//  TakeAChanceOnMe
//
//  Picks one random number from 1 to a number you choose.
//

import SwiftUI

struct ContentView: View {
    // REM: The top number survives closing the app (audit 2 item 12). The result does not: build 23
    // opened with his last roll "where the ? used to be" (his word, 2026-12-06).
    @AppStorage("chanceMaximum") private var savedMaximum = 100
    @State private var result: Int?
    @State private var maximum: Int? = UserDefaults.standard.object(forKey: "chanceMaximum") as? Int ?? 100
    @State private var rollCount = 0
    @State private var screenBottom: CGFloat = 0
    @State private var numberBottom: CGFloat = 0
    @FocusState private var isEditing: Bool
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.verticalSizeClass) private var heightClass

    private var isReady: Bool { NumberRule.isValid(maximum) }

    // The die steps aside when the phone is sideways or the text is at its largest, so nothing scrolls.
    private var showsHero: Bool { heightClass != .compact && textSize <= .accessibility2 }

    /// The room between the number box and Generate, less the gaps around the die.
    private var heroHeight: CGFloat { max(screenBottom - numberBottom - 48, 100) }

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
                Section {
                    ResultNumber(result: result)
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
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { bottom in
                        if !isEditing { numberBottom = bottom }
                    }
                } footer: {
                    if !isReady {
                        Text("Enter a number from 1 to 100.")
                            .foregroundStyle(.red)
                            .accessibilityIdentifier("chance.error")
                    }
                }

                // REM: His word, 2026-12-06: "i want the title and glyph moved to below the number
                // 100 and above generate", arranged like About. Then: "size to fit height and width
                // so its really big". The die takes all the room the words leave.
                if showsHero {
                    Section {
                        VStack(spacing: 4) {
                            HeroDie(fills: true)
                            // REM: His word: "the text under the glyph should be normal body text".
                            Text(AppInfo.name)
                                .font(.body)
                                .accessibilityAddTraits(.isHeader)
                                .accessibilityIdentifier("chance.title")
                            if !textSize.isAccessibilitySize {
                                Text("Pick a number, take a chance.")
                                    .font(.body)
                                    .accessibilityIdentifier("chance.tagline")
                            }
                        }
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .frame(height: heroHeight)
                        .listRowBackground(Color.clear)
                        .listRowInsets(.vertical, 0)
                    }
                }
            }
            // The number pad doesn't resize the die: nothing is measured while typing.
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { bottom in
                if !isEditing { screenBottom = bottom }
            }
            .contentMargins(.bottom, 0, for: .scrollContent)
            .scrollDismissesKeyboard(.interactively)
            .compactScreen()
            .generateButton(id: "chance.generate", isEnabled: isReady, action: generate)
            .navigationTitle(showsHero ? "" : "Take A Chance")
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
        let roll = Int.random(in: 1...maximum)
        result = roll
        rollCount += 1
        AccessibilityNotification.Announcement("Result \(roll)").post()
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
