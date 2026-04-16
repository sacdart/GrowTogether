import Foundation

struct KidsSavedState: Codable {
    var profile: KidCompanionProfile?
    var selectedMood: KidMood
    var earnedStars: Int
    var streakDays: Int
    var completedRoutineIDs: Set<String>
    var unlockedBadgeIDs: Set<String>
    var featuredAdventureID: String
    var sparkleMessage: String
    var screenTimeStage: KidScreenTimeStage?
}

enum KidsPersistence {
    private static let storageKey = "GrowTogetherKids.savedState"

    static func load() -> KidsSavedState? {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let savedState = try? JSONDecoder().decode(KidsSavedState.self, from: data)
        else {
            return nil
        }

        return savedState
    }

    static func save(_ state: KidsSavedState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}
