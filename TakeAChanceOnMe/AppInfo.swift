//
//  AppInfo.swift
//  TakeAChanceOnMe
//
//  The app's name, version and links, in one place.
//

import Foundation

enum AppInfo {
    static let name = "Take A Chance On Me"
    static let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
    static let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"

    static let feedbackAddress = "michael.fluharty@mac.com"
    static let store = URL(string: "https://apps.apple.com/us/app/takeachanceonme/id6753626820")!
    static let support = URL(string: "https://fluharty.me/take-a-chance-on-me-support.html")!
    static let privacy = URL(string: "https://fluhartyml.github.io/takeachanceonme-privacy/")!
    static let license = URL(string: "https://creativecommons.org/licenses/by-sa/4.0/")!
}
