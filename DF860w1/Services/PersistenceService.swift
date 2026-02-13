//
//  PersistenceService.swift
//  DF860w1
//

import Foundation

final class PersistenceService {
    static let shared = PersistenceService()

    private let defaults = UserDefaults.standard
    private let storageKey = "ascendrix_storage"

    private init() {}

    func load() -> AppStorage {
        guard let data = defaults.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(AppStorage.self, from: data) else {
            return .empty
        }
        return decoded
    }

    func save(_ storage: AppStorage) {
        guard let data = try? JSONEncoder().encode(storage) else { return }
        defaults.set(data, forKey: storageKey)
    }

    func reset() {
        defaults.removeObject(forKey: storageKey)
    }
}
