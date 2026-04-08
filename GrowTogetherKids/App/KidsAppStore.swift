import Foundation
import Observation

@MainActor
@Observable
final class KidsAppStore {
    var activeTab: KidsTab = .home
    var profile: KidCompanionProfile?
    var selectedMood: KidMood = .excited
    var earnedStars = 6
    var streakDays = 3
    var completedRoutineIDs: Set<String> = ["breathing"]
    var unlockedBadgeIDs: Set<String> = ["hello-helper"]
    var featuredAdventureID = "story-forest"
    var sparkleMessage = "Pick one tiny mission and make today shine."

    let adventures = KidsCatalog.adventures
    let routines = KidsCatalog.routines
    let badges = KidsCatalog.badges

    init() {
        if let savedState = KidsPersistence.load() {
            profile = savedState.profile
            selectedMood = savedState.selectedMood
            earnedStars = savedState.earnedStars
            streakDays = savedState.streakDays
            completedRoutineIDs = savedState.completedRoutineIDs
            unlockedBadgeIDs = savedState.unlockedBadgeIDs
            featuredAdventureID = savedState.featuredAdventureID
            sparkleMessage = savedState.sparkleMessage
        }

        refreshUnlocks()
    }

    var featuredAdventure: KidAdventure {
        adventures.first(where: { $0.id == featuredAdventureID }) ?? adventures[0]
    }

    var completedRoutineCount: Int {
        completedRoutineIDs.count
    }

    var nextBadge: KidBadge? {
        badges
            .filter { !unlockedBadgeIDs.contains($0.id) }
            .sorted { $0.starsRequired < $1.starsRequired }
            .first
    }

    var progressToNextBadge: Double {
        guard let nextBadge else { return 1 }
        let progress = Double(earnedStars) / Double(nextBadge.starsRequired)
        return min(max(progress, 0), 1)
    }

    var readyToPairSummary: String {
        guard let profile else {
            return "Create a kid account first. Pairing can stay optional in this demo."
        }

        return "Share code \(profile.demoPairCode) with the parent app when you are ready. This build keeps everything on-device for demo simplicity."
    }

    func completeSetup(name: String, age: Int, avatar: KidAvatar) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmedName.isEmpty ? "Star Kid" : trimmedName

        profile = KidCompanionProfile(
            name: finalName,
            age: age,
            avatar: avatar,
            demoPairCode: Self.makePairCode(from: finalName),
            linkState: .readyToPair
        )

        activeTab = .home
        sparkleMessage = "Hi, \(finalName)! Your demo world is ready."
        persist()
    }

    func selectMood(_ mood: KidMood) {
        selectedMood = mood
        sparkleMessage = mood.cheerMessage
        persist()
    }

    func launchAdventure(_ adventure: KidAdventure) {
        featuredAdventureID = adventure.id
        earnedStars += adventure.starReward
        sparkleMessage = "Adventure time: \(adventure.title) is ready."
        refreshUnlocks()
        persist()
    }

    func toggleRoutine(_ routine: KidRoutineTask) {
        if completedRoutineIDs.contains(routine.id) {
            completedRoutineIDs.remove(routine.id)
            earnedStars = max(0, earnedStars - routine.starReward)
        } else {
            completedRoutineIDs.insert(routine.id)
            earnedStars += routine.starReward
        }

        if completedRoutineIDs.count == routines.count {
            streakDays = max(streakDays, 4)
            sparkleMessage = "Amazing work. You finished every routine mission."
        } else {
            sparkleMessage = "Nice job. Tiny wins build a big streak."
        }

        refreshUnlocks()
        persist()
    }

    func resetDemo() {
        profile = nil
        activeTab = .home
        selectedMood = .excited
        earnedStars = 6
        streakDays = 3
        completedRoutineIDs = ["breathing"]
        unlockedBadgeIDs = ["hello-helper"]
        featuredAdventureID = "story-forest"
        sparkleMessage = "Pick one tiny mission and make today shine."
        KidsPersistence.clear()
    }

    func isUnlocked(_ badge: KidBadge) -> Bool {
        unlockedBadgeIDs.contains(badge.id)
    }

    private func refreshUnlocks() {
        for badge in badges where earnedStars >= badge.starsRequired {
            unlockedBadgeIDs.insert(badge.id)
        }
    }

    private func persist() {
        KidsPersistence.save(
            KidsSavedState(
                profile: profile,
                selectedMood: selectedMood,
                earnedStars: earnedStars,
                streakDays: streakDays,
                completedRoutineIDs: completedRoutineIDs,
                unlockedBadgeIDs: unlockedBadgeIDs,
                featuredAdventureID: featuredAdventureID,
                sparkleMessage: sparkleMessage
            )
        )
    }

    private static func makePairCode(from name: String) -> String {
        let letters = name
            .uppercased()
            .filter(\.isLetter)

        let prefix = String(letters.prefix(4)).padding(toLength: 4, withPad: "STAR", startingAt: 0)
        let suffix = String(format: "%02d", max(3, min(name.count * 7, 88)))
        return "\(prefix)-\(suffix)"
    }
}
