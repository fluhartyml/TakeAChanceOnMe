//
//  TakeAChanceOnMeTests.swift
//  TakeAChanceOnMeTests
//
//  The number rules, the rolls, and keeping saved dice through the update.
//

import Foundation
import Testing
@testable import TakeAChanceOnMe

@MainActor
struct TakeAChanceOnMeTests {

    private func emptyDefaults() -> UserDefaults {
        let name = "test-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test func typedTextBecomesANumber() {
        #expect(NumberRule.number(from: "") == nil)
        #expect(NumberRule.number(from: "abc") == nil)
        #expect(NumberRule.number(from: "42") == 42)
        #expect(NumberRule.number(from: "500") == 100)
        #expect(NumberRule.number(from: "99999999999999999999999") == 100)
        #expect(NumberRule.number(from: "0") == 0)
    }

    @Test func onlyOneToOneHundredIsValid() {
        #expect(!NumberRule.isValid(nil))
        #expect(!NumberRule.isValid(0))
        #expect(NumberRule.isValid(1))
        #expect(NumberRule.isValid(100))
        #expect(!NumberRule.isValid(101))
    }

    @Test func rollsStayInRange() {
        var die = Die(id: 1, sides: 6)
        var seen: Set<Int> = []
        for _ in 0..<500 {
            die.roll()
            seen.insert(die.result!)
        }
        #expect(seen == Set(1...6))
    }

    @Test func aDieThatIsOffOrEmptyKeepsItsResult() {
        var off = Die(id: 1, isOn: false, sides: 6, result: 3)
        off.roll()
        #expect(off.result == 3)
        var empty = Die(id: 2, sides: nil)
        empty.roll()
        #expect(empty.result == nil)
    }

    @Test func aFreshInstallHasSevenReadyDice() {
        let dice = DiceStore.load(from: emptyDefaults())
        #expect(dice.count == 7)
        #expect(dice.allSatisfy { $0.isOn && $0.sides == 6 && $0.result == nil })
    }

    @Test func savedDiceComeBack() {
        let defaults = emptyDefaults()
        var dice = DiceStore.load(from: defaults)
        dice[2].isOn = false
        dice[3].sides = 20
        dice[3].result = 17
        DiceStore.save(dice, to: defaults)
        #expect(DiceStore.load(from: defaults) == dice)
    }

    @Test func updatingKeepsTheOldDice() {
        let defaults = emptyDefaults()
        defaults.set(20, forKey: "die0Max")
        defaults.set(13, forKey: "die0Result")
        defaults.set(0, forKey: "die1Max")
        let dice = DiceStore.load(from: defaults)
        #expect(dice[0] == Die(id: 1, isOn: true, sides: 20, result: 13))
        #expect(dice[1] == Die(id: 2, isOn: false, sides: 6, result: nil))
    }
}
