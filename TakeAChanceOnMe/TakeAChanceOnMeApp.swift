//
//  TakeAChanceOnMeApp.swift
//  TakeAChanceOnMe
//
//  Main app entry point
//

import SwiftUI

@main
struct TakeAChanceOnMeApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Take A Chance", systemImage: "die.face.6") { ContentView() }
                Tab("Dice Bag", systemImage: "bag") { DiceBagView() }
                Tab("About", systemImage: "info.circle") { AboutView() }
            }
            .selectsNumberWhenEditing()
        }
    }
}
