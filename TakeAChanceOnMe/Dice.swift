//
//  Dice.swift
//  TakeAChanceOnMe
//
//  The number rules and the seven saved dice, shared by the screens and the tests.
//

import Foundation

/// Every number in the app goes from 1 to 100.
enum NumberRule {
    static let range = 1...100

    static func isValid(_ number: Int?) -> Bool {
        number.map(range.contains) ?? false
    }

    /// Digits only, never above 100. Empty stays empty, so the screen can ask for a number
    /// instead of quietly using a different one (his pick, audit 2 item 2).
    static func number(from text: String) -> Int? {
        let digits = text.filter { $0.isASCII && $0.isNumber }
        guard !digits.isEmpty else { return nil }
        return min(Int(digits) ?? range.upperBound, range.upperBound)
    }
}

struct Die: Codable, Identifiable, Equatable {
    let id: Int
    var isOn = true
    // REM: A real 6, not a gray hint. On a fresh install the boxes looked filled in but were
    // empty, so Generate did nothing (audit 2 item 1).
    var sides: Int? = 6
    var result: Int?

    var name: String { "Die \(id)" }
    var isReady: Bool { NumberRule.isValid(sides) }

    mutating func roll() {
        guard isOn, let sides, isReady else { return }
        result = Int.random(in: 1...sides)
    }
}

/// Saves the seven dice as one value.
enum DiceStore {
    static let key = "dice"

    static func load(from defaults: UserDefaults = .standard) -> [Die] {
        if let data = defaults.data(forKey: key),
           let dice = try? JSONDecoder().decode([Die].self, from: data), dice.count == 7 {
            return dice
        }
        return upgrade(from: defaults)
    }

    static func save(_ dice: [Die], to defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(dice) else { return }
        defaults.set(data, forKey: key)
    }

    // REM: Versions up to 3.1 (18) kept 14 separate values, die0Max to die6Result, with 0 for
    // empty. Someone updating keeps their dice and results. A die they had left empty was
    // skipped before, so it starts turned off. With nothing saved, all seven start on at 6.
    private static func upgrade(from defaults: UserDefaults) -> [Die] {
        let sides = (0..<7).map { defaults.integer(forKey: "die\($0)Max") }
        let hadDice = sides.contains { NumberRule.isValid($0) }
        return (0..<7).map { index in
            var die = Die(id: index + 1)
            if NumberRule.isValid(sides[index]) {
                die.sides = sides[index]
            } else if hadDice {
                die.isOn = false
            }
            let result = defaults.integer(forKey: "die\(index)Result")
            if NumberRule.isValid(result) { die.result = result }
            return die
        }
    }
}
