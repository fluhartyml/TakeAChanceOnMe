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
                Tab("Take A Chance", systemImage: "die.face.6.fill") { ContentView() }
                Tab("Dice Bag", systemImage: "bag.fill") { DiceBagView() }
                Tab("About", systemImage: "info.circle.fill") { AboutView() }
            }
            .preferredColorScheme(.dark)
        }
    }
}
