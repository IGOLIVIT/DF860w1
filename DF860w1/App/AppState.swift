//
//  AppState.swift
//  DF860w1
//

import SwiftUI
import Combine

final class AppState: ObservableObject {
    @Published var storage: AppStorage
    private let persistence = PersistenceService.shared

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone.current
        return f
    }()

    init() {
        self.storage = persistence.load()
    }

    var hasCompletedOnboarding: Bool {
        storage.hasCompletedOnboarding
    }

    var habits: [Habit] {
        get { storage.habits.sorted { $0.order < $1.order } }
        set { storage.habits = newValue; save() }
    }

    var activeHabits: [Habit] {
        habits.filter { !$0.isArchived }
    }

    var archivedHabits: [Habit] {
        habits.filter { $0.isArchived }
    }

    func completeOnboarding() {
        storage.hasCompletedOnboarding = true
        save()
    }

    func addHabit(name: String, emoji: String? = nil, category: String? = nil, targetTimesPerWeek: Int? = nil) {
        let order = (storage.habits.map(\.order).max() ?? -1) + 1
        let habit = Habit(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            emoji: emoji.isEmptyOrNil ? nil : emoji,
            category: category.isEmptyOrNil ? nil : category,
            targetTimesPerWeek: targetTimesPerWeek,
            order: order
        )
        storage.habits.append(habit)
        save()
    }

    func updateHabit(_ habit: Habit, name: String?, emoji: String?, category: String?, isArchived: Bool?, targetTimesPerWeek: Int?) {
        guard let idx = storage.habits.firstIndex(where: { $0.id == habit.id }) else { return }
        if let name = name, !name.isEmpty {
            storage.habits[idx].name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if emoji != nil { storage.habits[idx].emoji = emoji.isEmptyOrNil ? nil : emoji }
        if category != nil { storage.habits[idx].category = category.isEmptyOrNil ? nil : category }
        if let archived = isArchived { storage.habits[idx].isArchived = archived }
        if targetTimesPerWeek != nil { storage.habits[idx].targetTimesPerWeek = targetTimesPerWeek }
        save()
    }

    func toggleArchive(_ habit: Habit) {
        guard let idx = storage.habits.firstIndex(where: { $0.id == habit.id }) else { return }
        storage.habits[idx].isArchived.toggle()
        save()
    }

    func moveHabits(from source: IndexSet, to destination: Int) {
        var list = activeHabits
        list.move(fromOffsets: source, toOffset: destination)
        for (i, h) in list.enumerated() {
            if let idx = storage.habits.firstIndex(where: { $0.id == h.id }) {
                storage.habits[idx].order = i
            }
        }
        for (i, h) in archivedHabits.enumerated() {
            if let idx = storage.habits.firstIndex(where: { $0.id == h.id }) {
                storage.habits[idx].order = list.count + i
            }
        }
        save()
    }

    func removeHabit(_ habit: Habit) {
        storage.habits.removeAll { $0.id == habit.id }
        storage.completions.removeAll { $0.habitId == habit.id }
        save()
    }

    func toggleCompletion(for habit: Habit, date: Date = Date()) {
        let dateString = Self.dateFormatter.string(from: date)
        if isCompleted(habit, dateString: dateString) {
            storage.completions.removeAll { $0.habitId == habit.id && $0.dateString == dateString }
        } else {
            storage.completions.append(HabitCompletion(habitId: habit.id, date: date))
        }
        save()
    }

    func isCompleted(_ habit: Habit, date: Date = Date()) -> Bool {
        let dateString = Self.dateFormatter.string(from: date)
        return isCompleted(habit, dateString: dateString)
    }

    func isCompleted(_ habit: Habit, dateString: String) -> Bool {
        storage.completions.contains { $0.habitId == habit.id && $0.dateString == dateString }
    }

    var todayString: String {
        Self.dateFormatter.string(from: Date())
    }

    func dateString(from date: Date) -> String {
        Self.dateFormatter.string(from: date)
    }

    var totalCompletions: Int {
        storage.completions.count
    }

    var currentStreak: Int {
        streak(from: Date(), completions: storage.completions)
    }

    var bestStreak: Int {
        let dates = Set(storage.completions.map(\.dateString)).sorted(by: >)
        guard !dates.isEmpty else { return 0 }
        let cal = Calendar.current
        var best = 1
        var current = 1
        var prevDate = Self.dateFormatter.date(from: dates[0])
        for i in 1..<dates.count {
            guard let prev = prevDate, let curr = Self.dateFormatter.date(from: dates[i]) else { continue }
            let diff = cal.dateComponents([.day], from: curr, to: prev).day ?? 0
            if diff == 1 {
                current += 1
            } else {
                best = max(best, current)
                current = 1
            }
            prevDate = curr
        }
        return max(best, current)
    }

    func completionCount(for habit: Habit) -> Int {
        storage.completions.filter { $0.habitId == habit.id }.count
    }

    func streak(for habit: Habit) -> Int {
        let habitCompletions = storage.completions.filter { $0.habitId == habit.id }
        return streak(from: Date(), completions: habitCompletions)
    }

    func completionsThisWeek() -> Int {
        let cal = Calendar.current
        guard let weekStart = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) else { return 0 }
        let weekStartString = Self.dateFormatter.string(from: weekStart)
        let todayString = Self.dateFormatter.string(from: Date())
        return storage.completions.filter { c in
            c.dateString >= weekStartString && c.dateString <= todayString
        }.count
    }

    func dateStringsForLastDays(_ count: Int) -> [String] {
        let cal = Calendar.current
        return (0..<count).compactMap { offset in
            cal.date(byAdding: .day, value: -offset, to: Date()).map { Self.dateFormatter.string(from: $0) }
        }
    }

    /// Completions for this habit in the week containing the given date (Mon–Sun).
    func completionsThisWeek(for habit: Habit, inWeekContaining date: Date = Date()) -> Int {
        let cal = Calendar.current
        guard let weekStart = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)) else { return 0 }
        let weekEnd = cal.date(byAdding: .day, value: 6, to: weekStart)!
        let startStr = Self.dateFormatter.string(from: weekStart)
        let endStr = Self.dateFormatter.string(from: weekEnd)
        return storage.completions.filter { c in
            c.habitId == habit.id && c.dateString >= startStr && c.dateString <= endStr
        }.count
    }

    /// All date strings in the week (Mon–Sun) containing the given date.
    func dateStringsInWeek(containing date: Date) -> [String] {
        let cal = Calendar.current
        guard let weekStart = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)) else { return [] }
        return (0..<7).compactMap { offset in
            cal.date(byAdding: .day, value: offset, to: weekStart).map { Self.dateFormatter.string(from: $0) }
        }
    }

    /// First and last day of the month for the given date.
    func datesInMonth(containing date: Date) -> (first: Date, last: Date)? {
        let cal = Calendar.current
        guard let start = cal.date(from: DateComponents(calendar: cal, year: cal.component(.year, from: date), month: cal.component(.month, from: date), day: 1)),
              let range = cal.range(of: .day, in: .month, for: start),
              let last = cal.date(byAdding: .day, value: range.count - 1, to: start) else { return nil }
        return (start, last)
    }

    func date(from dateString: String) -> Date? {
        Self.dateFormatter.date(from: dateString)
    }

    private func streak(from date: Date, completions: [HabitCompletion]) -> Int {
        let cal = Calendar.current
        var count = 0
        var check = date
        while true {
            let ds = Self.dateFormatter.string(from: check)
            let hasAny = completions.contains { $0.dateString == ds }
            if !hasAny { break }
            count += 1
            guard let next = cal.date(byAdding: .day, value: -1, to: check) else { break }
            check = next
        }
        return count
    }

    func save() {
        persistence.save(storage)
    }

    func resetProgress() {
        persistence.reset()
        storage = persistence.load()
    }
}
