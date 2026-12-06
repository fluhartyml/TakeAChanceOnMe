//
//  TakeAChanceOnMe_DeveloperNotes.swift
//  TakeAChanceOnMe
//
//  Developer Notes — Persistent Memory for AI Assistants
//  Created: 2026 MAR 18 (Claude Code)
//

// ============================================================================
// MARK: - PROJECT IDENTITY
// ============================================================================
//
//  Name:           TakeAChanceOnMe
//  Bundle ID:      com.inkwell.TakeAChanceOnMe
//  Platform:       iOS (iPhone + iPad)
//  Version:        3.1
//  Apple ID:       6753626820
//  Language:       Swift, SwiftUI
//  GitHub:         fluhartyml/TakeAChanceOnMe (renamed from TakeAChanceOnMeV1.0.2 on 2026-12-06)
//  Location:       ~/Developer.complex/Working Xcode/TakeAChanceOnMe/ (cloned from main 2026-12-06)
//  App Store:      US + Canada only

// ============================================================================
// MARK: - DESCRIPTION
// ============================================================================
//
//  Picks a random number from 1 to a number you choose (100 at most), and rolls a bag of
//  seven dice. Built only from Apple's standard parts (Michael, 2026-12-06: "dont do custom
//  code is should comply with apples HIG").
//
//  Features:
//    - Take A Chance: result, number box, a large blue die with the app's name, Generate.
//      Remembers the number; always opens with "?".
//      No stepper: Michael had it removed the day it was added (2026-12-06)
//    - Dice Bag: seven named dice, each with a switch, result and 1 to 100 sides; all saved
//    - About: die, feedback with an optional screenshot, share, support, privacy, license
//    - Light and Dark Mode, Dynamic Type, VoiceOver, Voice Control, iPhone sideways

// ============================================================================
// MARK: - FILE STRUCTURE
// ============================================================================
//
//  TakeAChanceOnMe/
//    TakeAChanceOnMeApp.swift  — App entry point
//    ContentView.swift         — Take A Chance tab
//    DiceBagView.swift         — Dice Bag tab
//    AboutView.swift           — About tab
//    FeedbackView.swift        — feedback form and Apple's mail screen
//    Dice.swift                — number rules, the dice, saving, and the upgrade from 3.1 (18)
//    ScreenStyle.swift         — shared screen settings, Generate button, number box
//    AppInfo.swift             — name, version and links
//    PrivacyInfo.xcprivacy     — Apple's privacy file
//  TakeAChanceOnMeTests/       — number rules, rolls, saved dice
//  TakeAChanceOnMeUITests/     — layout, behavior and Apple's accessibility audit

// ============================================================================
// MARK: - VERSION HISTORY
// ============================================================================
//
//  v1.0.0 — Initial release. Range: 0 to max.
//  v1.0.1 — Published to App Store.
//  v1.0.2 — Fixed keyboard dead-end bug (Generate button not actionable when
//           keyboard covered it on smaller iPhones). Changed range from
//           0-max to 1-max ("0 is a conceptual number, a placeholder with
//           no value"). Added keyboard dismissal (tap anywhere + Done button).
//           Reduced App Store availability from 175 countries to US + Canada.
//           Bug reported → fixed → submitted in under 12 hours.
//  v2.0   — Added DiceBagView feature.
//  v3.0   — iOS 27 is the floor.
//  v3.1   — Rebuilt on Apple's standard screens; audit 2 (below).

// ============================================================================
// MARK: - ABOUT THIS APP
// ============================================================================
//
//  TakeAChanceOnMe
//  Version 3.1
//
//  Pick a number, take a chance.
//
//  Engineered with Claude by Anthropic
//
//  Copyright (c) 2025 Michael Fluharty
//  Licensed under Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)
//  https://creativecommons.org/licenses/by-sa/4.0/
//
//  You are free to share and adapt this work under the following terms:
//  - Attribution: Give appropriate credit, provide a link to the license
//  - ShareAlike: Distribute contributions under the same license
//
//  Website: https://fluharty.me
//  Contact: michael@fluharty.me
//  Feedback and suggestions welcome!

// ============================================================================
// MARK: - DEVELOPER NOTES LOG
// ============================================================================
//
//  2026 MAR 18 — Developer notes file created with version history,
//                About This App section, and CC BY-SA 4.0 license. (Claude Code)
//
//  2026 DEC 06 — HIG review (Grok audit + Claude, Amber Sheet in the CIC), all 11 items
//                picked Now by Michael: contrast, Dynamic Type, VoiceOver, 44 pt targets,
//                Apple List for the Dice Bag, borderedProminent Generate, AccentColor from
//                the icon, iPad column, field hints, Feedback placeholder overlay, and
//                Generate no longer under the tab bar. LayoutTests added. (Claude Code)
//
//  2026 DEC 06 — Audit 2 (Grok's 64 items, 19 picks on the Amber Sheet). Michael picked all
//                but 16 (Mac) and 18 (dark and tinted icons). Siri and Shortcuts dropped: by
//                "usable by a chat bot" he meant accessibility. (Claude Code)
