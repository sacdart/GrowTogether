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
    var lastVideoCueSettings = LastVideoCueSettings() {
        didSet {
            AppPersistence.saveLastVideoCueSettings(lastVideoCueSettings)
            syncCurrentSessionTransitionCue()
        }
    }
    var isRecordingLastVideoCue = false
    var lastVideoCueNotice: String?

    @ObservationIgnored private let catalog = SampleCatalog.videos
    @ObservationIgnored private let engine = RecommendationEngine()
    @ObservationIgnored private let aiService = AppleIntelligenceService()
    @ObservationIgnored private let lastVideoCueAudioService = LastVideoCueAudioService()
    @ObservationIgnored private var didBootstrap = false
    @ObservationIgnored private var countdownTask: Task<Void, Never>?

    init() {
        profile = AppPersistence.loadProfile()
        sessions = AppPersistence.loadSessions()
        aiAvailability = aiService.availability()
        lastVideoCueSettings = AppPersistence.loadLastVideoCueSettings()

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

    var hasParentRecordedCue: Bool {
        lastVideoCueAudioService.hasRecording(named: lastVideoCueSettings.parentRecordingFileName)
    }

    var lastVideoCuePreviewText: String {
        let fallback = currentSession?.selectedRecommendation?.support.transitionCue
            ?? recommendations.first?.support.transitionCue
            ?? defaultLastVideoCuePreview
        return resolvedLastVideoCue(from: fallback)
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
        lastVideoCueAudioService.stopPlayback()
        completionSummary = nil

        currentSession = ActiveSession(
            mode: mode,
            moment: selectedMoment,
            availableChoices: makeUniqueChoices(preferred: recommendation),
            selectedRecommendation: recommendation,
            countdownSeconds: nil,
            transitionMessage: recommendation.map { resolvedLastVideoCue(from: $0.support.transitionCue) } ?? ""
        )

        activeTab = .session
    }

    func pickRecommendation(_ recommendation: VideoRecommendationCard) {
        guard var currentSession else { return }
        currentSession.selectedRecommendation = recommendation
        currentSession.transitionMessage = resolvedLastVideoCue(from: recommendation.support.transitionCue)
        self.currentSession = currentSession
    }

    func beginEndingFlow() {
        guard var currentSession, let recommendation = currentSession.selectedRecommendation else { return }

        let transitionCue = resolvedLastVideoCue(from: recommendation.support.transitionCue)
        currentSession.transitionMessage = transitionCue
        currentSession.countdownSeconds = 8
        self.currentSession = currentSession
        playLastVideoCue(text: transitionCue)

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
        lastVideoCueAudioService.stopPlayback()
        currentSession = nil
    }

    func reopenChoices() {
        countdownTask?.cancel()
        lastVideoCueAudioService.stopPlayback()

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
        lastVideoCueAudioService.stopPlayback()
        lastVideoCueAudioService.deleteRecording(named: lastVideoCueSettings.parentRecordingFileName)
        profile = nil
        recommendations = []
        sessions = []
        currentSession = nil
        completionSummary = nil
        selectedAreaFilter = nil
        selectedMoment = .busyHome
        homeHeadline = "A calmer, guided way to watch"
        coachTip = "Short, clear parent language works best for ages 2 to 6."
        lastVideoCueSettings = LastVideoCueSettings()
        isRecordingLastVideoCue = false
        lastVideoCueNotice = nil
        AppPersistence.clearAll()
    }

    func previewLastVideoCue() {
        lastVideoCueNotice = nil
        playLastVideoCue(text: lastVideoCuePreviewText)
    }

    func updateLastVideoCuePrompt(_ prompt: String, for band: LastVideoCueAgeBand) {
        lastVideoCueSettings.setPrompt(prompt, for: band)
    }

    func startLastVideoCueRecording() async {
        lastVideoCueNotice = nil
        let hasPermission = await lastVideoCueAudioService.requestRecordPermission()

        guard hasPermission else {
            lastVideoCueNotice = "Microphone access is needed to record a parent cue."
            return
        }

        do {
            let fileName = try lastVideoCueAudioService.startRecording(existingFileName: lastVideoCueSettings.parentRecordingFileName)
            lastVideoCueSettings.parentRecordingFileName = fileName
            isRecordingLastVideoCue = true
            lastVideoCueNotice = "Recording started. Tap stop when your cue is done."
        } catch {
            lastVideoCueNotice = error.localizedDescription
        }
    }

    func stopLastVideoCueRecording() {
        guard isRecordingLastVideoCue else { return }

        if let fileName = lastVideoCueAudioService.stopRecording() {
            lastVideoCueSettings.parentRecordingFileName = fileName
            lastVideoCueNotice = "Parent recording saved."
        } else {
            lastVideoCueNotice = "The recording could not be saved."
        }

        isRecordingLastVideoCue = false
    }

    func deleteLastVideoCueRecording() {
        lastVideoCueAudioService.deleteRecording(named: lastVideoCueSettings.parentRecordingFileName)
        lastVideoCueSettings.parentRecordingFileName = nil
        lastVideoCueNotice = "Parent recording removed."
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
        lastVideoCueAudioService.stopPlayback()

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

    private var defaultLastVideoCuePreview: String {
        guard let profile else {
            return "This is the last video. After it ends, we move on to the next part of the routine together."
        }

        switch LastVideoCueAgeBand.forAge(profile.age) {
        case .ages2to3:
            return "Last video, then we do our next calm thing together."
        case .ages4to5:
            return "This is the last video. When it ends, we move to our next activity."
        case .age6:
            return "This is the last video. After it ends, we move on to the next part of the routine together."
        }
    }

    private func resolvedLastVideoCue(from fallback: String) -> String {
        guard let age = profile?.age else { return fallback }
        return lastVideoCueSettings.customPrompt(for: age) ?? fallback
    }

    private func playLastVideoCue(text: String) {
        lastVideoCueAudioService.playCue(
            text: text,
            settings: lastVideoCueSettings,
            homeLanguage: profile?.homeLanguage
        )
    }

    private func syncCurrentSessionTransitionCue() {
        guard var currentSession, let recommendation = currentSession.selectedRecommendation else { return }
        currentSession.transitionMessage = resolvedLastVideoCue(from: recommendation.support.transitionCue)
        self.currentSession = currentSession
    }
}
