//
//  DiceBagView.swift
//  TakeAChanceOnMe
//
//  Seven dice, each with its own switch, result and number of sides.
//

import SwiftUI

struct DiceBagView: View {
    @State private var dice = DiceStore.load()
    @State private var rollCount = 0
    @FocusState private var editing: Die.ID?
    @Environment(\.dynamicTypeSize) private var textSize

    private var problem: String? {
        if let die = dice.first(where: { $0.isOn && !$0.isReady }) {
            return "\(die.name) needs a number from 1 to 100."
        }
        return dice.contains(where: \.isOn) ? nil : "Turn on at least one die."
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach($dice) { $die in
                        DieRow(die: $die, editing: $editing)
                            .listRowInsets(.vertical, 4)
                    }
                } footer: {
                    if let problem {
                        Text(problem)
                            .foregroundStyle(.red)
                            .accessibilityIdentifier("dice.error")
                    } else {
                        Text(textSize.isAccessibilitySize
                             ? "Box: number of sides"
                             : "Turn a die off to skip it. The box is its number of sides.")
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .compactScreen()
            .generateButton(id: "dice.generate", isEnabled: problem == nil, action: generate)
            .navigationTitle("Dice Bag")
            .toolbar {
                // REM: Clear stays on the left and Done on the right, so neither one moves.
                ToolbarItem(placement: .topBarLeading) {
                    Button("Clear", action: clear)
                        .disabled(dice.allSatisfy { $0.result == nil })
                        .accessibilityLabel("Clear results")
                        .accessibilityIdentifier("dice.clear")
                }
                if editing != nil {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { editing = nil }
                            .accessibilityIdentifier("dice.done")
                    }
                }
            }
            .sensoryFeedback(.success, trigger: rollCount)
            .onChange(of: dice) { _, newValue in DiceStore.save(newValue) }
        }
    }

    private func generate() {
        guard problem == nil else { return }
        editing = nil
        for index in dice.indices { dice[index].roll() }
        rollCount += 1
        let spoken = dice.filter(\.isOn)
            .map { "\($0.name), \($0.result.map(String.init) ?? "no result")" }
            .joined(separator: ". ")
        AccessibilityNotification.Announcement(spoken).post()
    }

    private func clear() {
        for index in dice.indices { dice[index].result = nil }
        AccessibilityNotification.Announcement("Results cleared").post()
    }
}

private struct DieRow: View {
    @Binding var die: Die
    var editing: FocusState<Die.ID?>.Binding
    @Environment(\.dynamicTypeSize) private var textSize

    // One line per die, up to the large text size he uses. Past that, two lines.
    private var layout: AnyLayout {
        textSize > .accessibility2
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
    }

    var body: some View {
        layout {
            // REM: The name is on the screen, so Voice Control can use it: "tap Die 1".
            Toggle(die.name, isOn: $die.isOn)
                .fixedSize()
                .accessibilityIdentifier("dice.row.\(die.id).on")
            HStack {
                Text(die.result.map(String.init) ?? "?")
                    .bold()
                    .lineLimit(1)
                    .foregroundStyle(die.result == nil ? .secondary : .primary)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("\(die.name) result")
                    .accessibilityValue(die.result.map(String.init) ?? "No result")
                    .accessibilityIdentifier("dice.row.\(die.id).result")
                NumberField(title: "\(die.name) sides", number: $die.sides)
                    .focused(editing, equals: die.id)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("dice.row.\(die.id).sides")
                if !textSize.isAccessibilitySize {
                    Text("sides")
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(die.name)
        .accessibilityIdentifier("dice.row.\(die.id)")
    }
}

#Preview {
    DiceBagView()
}
