//
//  Habit.swift
//  DF860w1
//

import Foundation

struct Habit: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var emoji: String?
    var category: String?
    var isArchived: Bool
    /// nil = daily (every day). 1...7 = target times per week.
    var targetTimesPerWeek: Int?
    var createdAt: Date
    var order: Int

    init(id: UUID = UUID(), name: String, emoji: String? = nil, category: String? = nil, isArchived: Bool = false, targetTimesPerWeek: Int? = nil, createdAt: Date = Date(), order: Int = 0) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.category = category
        self.isArchived = isArchived
        self.targetTimesPerWeek = targetTimesPerWeek
        self.createdAt = createdAt
        self.order = order
    }

    var displayTitle: String {
        if let emoji = emoji, !emoji.isEmpty {
            return "\(emoji) \(name)"
        }
        return name
    }

    /// Daily goal (default) vs weekly target.
    var isDaily: Bool {
        targetTimesPerWeek == nil || targetTimesPerWeek == 7
    }

    enum CodingKeys: String, CodingKey {
        case id, name, emoji, category, isArchived, targetTimesPerWeek, createdAt, order
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        emoji = try c.decodeIfPresent(String.self, forKey: .emoji)
        category = try c.decodeIfPresent(String.self, forKey: .category)
        isArchived = try c.decodeIfPresent(Bool.self, forKey: .isArchived) ?? false
        targetTimesPerWeek = try c.decodeIfPresent(Int.self, forKey: .targetTimesPerWeek)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        order = try c.decode(Int.self, forKey: .order)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encodeIfPresent(emoji, forKey: .emoji)
        try c.encodeIfPresent(category, forKey: .category)
        try c.encode(isArchived, forKey: .isArchived)
        try c.encodeIfPresent(targetTimesPerWeek, forKey: .targetTimesPerWeek)
        try c.encode(createdAt, forKey: .createdAt)
        try c.encode(order, forKey: .order)
    }
}

struct HabitCompletion: Codable, Equatable {
    var habitId: UUID
    var dateString: String

    init(habitId: UUID, date: Date = Date()) {
        self.habitId = habitId
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current
        self.dateString = formatter.string(from: date)
    }
}
