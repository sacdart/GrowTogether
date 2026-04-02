import Foundation
import Observation

@MainActor
@Observable
final class AppStore {
    var activeTab: AppTab = .home
    var profile: ChildProfile?
    var selectedMoment: RoutineMoment = .busyHome
    var selectedAreaFilter: DevelopmentalArea?
    var recommendations: [VideoRecommendationCard] = []
    var sessions: [ViewingSession] = []
    var currentSession: ActiveSession?
    var completionSummary: CompletedSessionSummary?
    var coachTip: String = "Short, clear parent language works best for ages 2 to 6."
    var homeHeadline: String = "A calmer, guided way to watch"
    var aiAvailability: AppleIntelligenceAvailability = .unsupported
    var isRefreshingRecommendations = false
    var lastUpdatedAt: Date?

    @ObservationIgnored private let catalog = SampleCatalog.videos
    @ObservationIgnored private let engine = RecommendationEngine()
    @ObservationIgnored private let aiService = AppleIntelligenceService()
    @ObservationIgnored private var didBootstrap = false
    @ObservationIgnored private var countdownTask: Task<Void, Never>?

    init() {
        profile = AppPersistence.loadProfile()
        sessions = AppPersistence.loadSessions()
        aiAvailability = aiService.availability()

        if let profile, let firstMoment = profile.commonMoments.first {
            selectedMoment = firstMoment
        }
    }

    deinit {
        countdownTask?.cancel()
    }

    var displayedMoments: [RoutineMoment] {
        guard let profile, !profile.commonMoments.isEmpty else {
            return RoutineMoment.allCases
        }

        return profile.commonMoments
    }

    var topRecommendations: [VideoRecommendationCard] {
        Array(recommendations.prefix(3))
    }

    var libraryCards: [VideoRecommendationCard] {
        guard let selectedAreaFilter else { return recommendations }
        return recommendations.filter { $0.video.developmentalArea == selectedAreaFilter }
    }

    var weeklyDigest: WeeklyDigest {
        engine.weeklyDigest(from: sessions)
    }

    func bootstrap() async {
        guard !didBootstrap else { return }
        didBootstrap = true

        if profile != nil {
            await refreshRecommendations()
        }
    }

    func completeOnboarding(
        name: String,
        age: Int,
        homeLanguage: String,
        interests: Set<InterestTag>,
        emotionalPatterns: Set<EmotionalPattern>,
        screenHabit: ScreenHabit,
        commonMoments: Set<RoutineMoment>
    ) {
        let orderedInterests = InterestTag.allCases.filter { interests.contains($0) }
        let orderedPatterns = EmotionalPattern.allCases.filter { emotionalPatterns.contains($0) }
        let orderedMoments = RoutineMoment.allCases.filter { commonMoments.contains($0) }

        let newProfile = ChildProfile(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "My Child" : name.trimmingCharacters(in: .whitespacesAndNewlines),
            age: age,
            interests: orderedInterests.isEmpty ? [.animals, .stories] : orderedInterests,
            homeLanguage: homeLanguage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "English" : homeLanguage.trimmingCharacters(in: .whitespacesAndNewlines),
            screenHabit: screenHabit,
            emotionalPatterns: orderedPatterns.isEmpty ? [.calm] : orderedPatterns,
            commonMoments: orderedMoments.isEmpty ? [.busyHome, .bedtime] : orderedMoments
        )

        profile = newProfile
        selectedMoment = newProfile.commonMoments.first ?? .busyHome
        activeTab = .home
        completionSummary = nil
        currentSession = nil
        AppPersistence.saveProfile(newProfile)

        Task {
            await refreshRecommendations()
        }
    }

    func refreshRecommendations() async {
        guard let profile else {
            recommendations = []
            return
        }

        isRefreshingRecommendations = true
        aiAvailability = aiService.availability()

        var cards = engine.makeRecommendations(
            profile: profile,
            moment: selectedMoment,
            catalog: catalog,
            sessions: sessions
        )

        coachTip = engine.coachTip(profile: profile, moment: selectedMoment)
        homeHeadline = engine.homeHeadline(for: selectedMoment, cards: cards)

        if aiAvailability.isAvailable {
            for index in cards.indices.prefix(3) {
                let selectedMode = currentSession?.mode ?? .lightTouch

                if let personalizedSupport = await aiService.personalize(
                    fallback: cards[index].support,
                    for: cards[index].video,
                    profile: profile,
                    moment: selectedMoment,
                    mode: selectedMode,
                    recentSessions: sessions
                ) {
                    cards[index].support = personalizedSupport
                    cards[index].isAIGenerated = true
                }
            }
        }

        recommendations = cards
        if var currentSession {
            currentSession.availableChoices = makeUniqueChoices(preferred: currentSession.selectedRecommendation)
            self.currentSession = currentSession
        }

        lastUpdatedAt = Date()
        isRefreshingRecommendations = false
    }

    func selectMoment(_ moment: RoutineMoment) {
        guard selectedMoment != moment else { return }
        selectedMoment = moment

        Task {
            await refreshRecommendations()
        }
    }

    func selectAreaFilter(_ area: DevelopmentalArea?) {
        selectedAreaFilter = area
    }

    func startSession(mode: ParentSupportMode, recommendation: VideoRecommendationCard? = nil) {
        countdownTask?.cancel()
        completionSummary = nil

        currentSession = ActiveSession(
            mode: mode,
            moment: selectedMoment,
            availableChoices: makeUniqueChoices(preferred: recommendation),
            selectedRecommendation: recommendation,
            countdownSeconds: nil,
            transitionMessage: recommendation?.support.transitionCue ?? ""
        )

        activeTab = .session
    }

    func pickRecommendation(_ recommendation: VideoRecommendationCard) {
        guard var currentSession else { return }
        currentSession.selectedRecommendation = recommendation
        currentSession.transitionMessage = recommendation.support.transitionCue
        self.currentSession = currentSession
    }

    func beginEndingFlow() {
        guard var currentSession, let recommendation = currentSession.selectedRecommendation else { return }

        currentSession.transitionMessage = recommendation.support.transitionCue
        currentSession.countdownSeconds = 8
        self.currentSession = currentSession

        countdownTask?.cancel()
        countdownTask = Task { [weak self] in
            while let self, let remaining = self.currentSession?.countdownSeconds, remaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }

                if var session = self.currentSession, let updatedRemaining = session.countdownSeconds {
                    session.countdownSeconds = max(updatedRemaining - 1, 0)
                    self.currentSession = session

                    if session.countdownSeconds == 0 {
                        self.finishSession(endedSmoothly: true)
                        return
                    }
                } else {
                    return
                }
            }
        }
    }

    func finishSessionImmediately() {
        finishSession(endedSmoothly: false)
    }

    func cancelSession() {
        countdownTask?.cancel()
        currentSession = nil
    }

    func reopenChoices() {
        countdownTask?.cancel()

        guard var currentSession else { return }
        currentSession.selectedRecommendation = nil
        currentSession.countdownSeconds = nil
        currentSession.transitionMessage = ""
        self.currentSession = currentSession
    }

    func returnHomeAfterCompletion() {
        activeTab = .home
    }

    func resetAllData() {
        countdownTask?.cancel()
        profile = nil
        recommendations = []
        sessions = []
        currentSession = nil
        completionSummary = nil
        selectedAreaFilter = nil
        selectedMoment = .busyHome
        homeHeadline = "A calmer, guided way to watch"
        AppPersistence.clearAll()
    }

    private func finishSession(endedSmoothly: Bool) {
        guard
            let profile,
            let currentSession,
            let recommendation = currentSession.selectedRecommendation
        else {
            return
        }

        countdownTask?.cancel()

        let record = ViewingSession(
            date: Date(),
            childName: profile.name,
            videoTitle: recommendation.video.title,
            developmentalArea: recommendation.video.developmentalArea,
            durationMinutes: recommendation.video.durationMinutes,
            mode: currentSession.mode,
            moment: currentSession.moment,
            endedSmoothly: endedSmoothly,
            followUpActivity: recommendation.support.followUpActivity,
            usedAIGuidance: recommendation.isAIGenerated
        )

        sessions.insert(record, at: 0)
        AppPersistence.saveSessions(sessions)

        completionSummary = CompletedSessionSummary(
            title: recommendation.video.title,
            followUpActivity: recommendation.support.followUpActivity,
            coViewPrompt: recommendation.support.coViewPrompt,
            endedSmoothly: endedSmoothly,
            usedAIGuidance: recommendation.isAIGenerated,
            finishedAt: Date()
        )

        self.currentSession = nil

        Task {
            await refreshRecommendations()
        }
    }

    private func makeUniqueChoices(preferred: VideoRecommendationCard?) -> [VideoRecommendationCard] {
        var choices: [VideoRecommendationCard] = []

        for card in [preferred].compactMap({ $0 }) + topRecommendations {
            if choices.contains(where: { $0.id == card.id }) == false {
                choices.append(card)
            }
        }

        if choices.isEmpty {
            choices = Array(recommendations.prefix(3))
        }

        return Array(choices.prefix(3))
    }
}
