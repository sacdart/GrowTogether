import Foundation

enum AppPersistence {
    private static let profileKey = "growtogether.profile.v1"
    private static let sessionsKey = "growtogether.sessions.v1"
    private static let lastVideoCueSettingsKey = "growtogether.lastVideoCueSettings.v1"

    static func loadProfile() -> ChildProfile? {
        decode(ChildProfile.self, forKey: profileKey)
    }

    static func saveProfile(_ profile: ChildProfile?) {
        encode(profile, forKey: profileKey)
    }

    static func loadSessions() -> [ViewingSession] {
        decode([ViewingSession].self, forKey: sessionsKey) ?? []
    }

    static func saveSessions(_ sessions: [ViewingSession]) {
        encode(sessions, forKey: sessionsKey)
    }

    static func loadLastVideoCueSettings() -> LastVideoCueSettings {
        decode(LastVideoCueSettings.self, forKey: lastVideoCueSettingsKey) ?? LastVideoCueSettings()
    }

    static func saveLastVideoCueSettings(_ settings: LastVideoCueSettings) {
        encode(settings, forKey: lastVideoCueSettingsKey)
    }

    static func clearAll() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: profileKey)
        defaults.removeObject(forKey: sessionsKey)
        defaults.removeObject(forKey: lastVideoCueSettingsKey)
    }

    private static func encode<T: Encodable>(_ value: T?, forKey key: String) {
        let defaults = UserDefaults.standard

        guard let value else {
            defaults.removeObject(forKey: key)
            return
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        if let data = try? encoder.encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private static func decode<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        let defaults = UserDefaults.standard
        guard let data = defaults.data(forKey: key) else { return nil }

        return try? JSONDecoder().decode(type, from: data)
    }
}
