//
//  AppStorage.swift
//  DF860w1
//

import Foundation

struct AppStorage: Codable, Equatable {
    var hasCompletedOnboarding: Bool
    var habits: [Habit]
    var completions: [HabitCompletion]

    static let empty = AppStorage(
        hasCompletedOnboarding: false,
        habits: [],
        completions: []
    )
}
