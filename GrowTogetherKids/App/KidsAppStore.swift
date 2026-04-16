import Foundation
import Observation

@MainActor
@Observable
final class KidsAppStore {
    var activeTab: KidsTab = .home
    var profile: KidCompanionProfile?
    var selectedMood: KidMood = .excited
    var screenTimeStage: KidScreenTimeStage = .pickOne
    var earnedStars = 6
    var streakDays = 3
    var completedRoutineIDs: Set<String> = ["breathing"]
    var unlockedBadgeIDs: Set<String> = ["hello-helper"]
    var featuredAdventureID = "story-forest"
    var sparkleMessage = "Pick one tiny mission and make today shine."
    var adventureChoiceOffset = 0

    let adventures = KidsCatalog.adventures
    let routines = KidsCatalog.routines
    let badges = KidsCatalog.badges

    init() {
        if let savedState = KidsPersistence.load() {
            profile = savedState.profile
            selectedMood = savedState.selectedMood
            screenTimeStage = savedState.screenTimeStage ?? .pickOne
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

    var transitionRoutine: KidRoutineTask {
        routines.first(where: { $0.id == "breathing" }) ?? routines[0]
    }

    var curatedAdventureChoices: [KidAdventure] {
        let featured = featuredAdventure
        let alternates = adventures.filter { $0.id != featured.id }

        guard !alternates.isEmpty else { return [featured] }

        let offset = adventureChoiceOffset % alternates.count
        let rotated = Array(alternates[offset...]) + Array(alternates[..<offset])
        return [featured] + Array(rotated.prefix(2))
    }

    var primaryAdventureChoice: KidAdventure {
        curatedAdventureChoices.first ?? featuredAdventure
    }

    var playAdventureChoices: [KidAdventure] {
        Array(curatedAdventureChoices.prefix(2))
    }

    var alternateAdventureChoices: [KidAdventure] {
        Array(curatedAdventureChoices.dropFirst())
    }

    var isScreenTimeDone: Bool {
        screenTimeStage == .allDone
    }

    var isTransitionRoutineDone: Bool {
        completedRoutineIDs.contains(transitionRoutine.id)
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
        screenTimeStage = .pickOne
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
        advanceScreenTimeStageAfterAdventure()
        refreshUnlocks()
        persist()
    }

    func chooseAdventure(_ adventure: KidAdventure) {
        featuredAdventureID = adventure.id
        activeTab = .play
        persist()
    }

    func cycleAdventureChoices() {
        guard adventures.count > 2 else { return }
        adventureChoiceOffset = (adventureChoiceOffset + 1) % max(adventures.count - 1, 1)
        persist()
    }

    func advanceScreenTimeStage() {
        screenTimeStage = screenTimeStage.nextStage
        sparkleMessage = screenTimeStage == .allDone
            ? "Screen time is all done. Next: \(transitionRoutine.title)."
            : "You can see the next step now."
        persist()
    }

    func resetScreenTimePlan() {
        screenTimeStage = .pickOne
        sparkleMessage = "You have a fresh plan: one screen choice, then one last choice."
        persist()
    }

    func completeTransitionRoutine() {
        guard !isTransitionRoutineDone else { return }
        toggleRoutine(transitionRoutine)
        sparkleMessage = "Nice job. You moved from screen time to your next calm step."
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
        screenTimeStage = .pickOne
        earnedStars = 6
        streakDays = 3
        completedRoutineIDs = ["breathing"]
        unlockedBadgeIDs = ["hello-helper"]
        featuredAdventureID = "story-forest"
        sparkleMessage = "Pick one tiny mission and make today shine."
        adventureChoiceOffset = 0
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
                sparkleMessage: sparkleMessage,
                screenTimeStage: screenTimeStage
            )
        )
    }

    private func advanceScreenTimeStageAfterAdventure() {
        switch screenTimeStage {
        case .pickOne:
            screenTimeStage = .lastOne
            sparkleMessage = "Nice choice. Next you get one last screen turn."
        case .lastOne:
            screenTimeStage = .allDone
            sparkleMessage = "That was the last one. Next: \(transitionRoutine.title)."
        case .allDone:
            sparkleMessage = "Screen time is all done. Next: \(transitionRoutine.title)."
        }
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
