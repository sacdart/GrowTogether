import SwiftUI
import Combine

enum AppTab: Int { case home, discover, session, progress, settings }

class AppViewModel: ObservableObject {
    @Published var childProfile: ChildProfile = .sample
    @Published var recommendations: [VideoRecommendation] = VideoRecommendation.samples
    @Published var sessions: [ViewingSession] = []
    @Published var activeTab: AppTab = .home
    @Published var isOnboarded: Bool = false

    // Session state
    @Published var currentSession: ViewingSession?
    @Published var currentVideo: VideoRecommendation?
    @Published var showingEndWarning: Bool = false
    @Published var sessionEnded: Bool = false
    @Published var countdownSeconds: Int = 10
    @Published var isCountingDown: Bool = false
    @Published var parentMode: ViewingSession.ParentMode = .lightTouch

    private var countdownTimer: Timer?

    var filteredRecommendations: [VideoRecommendation] {
        let hour = Calendar.current.component(.hour, from: Date())
        let isBedtime = hour >= 19 || hour < 7
        return recommendations.filter { v in
            let ageOk = v.ageRange.contains(childProfile.age)
            return isBedtime ? (ageOk && v.isCalm) : ageOk
        }
    }

    var weeklyMinutes: Int {
        let start = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        return sessions.filter { $0.date >= start }.reduce(0) { $0 + $1.durationMinutes }
    }

    func startSession(mode: ViewingSession.ParentMode) {
        parentMode = mode
        currentSession = ViewingSession(date: Date(),
                                        childProfileId: childProfile.id,
                                        videosWatched: [],
                                        durationMinutes: 0,
                                        parentMode: mode)
        sessionEnded = false
        activeTab = .session
    }

    func selectVideo(_ video: VideoRecommendation) {
        currentVideo = video
        showingEndWarning = false
    }

    func triggerEndWarning() { showingEndWarning = true }

    func beginCountdown() {
        isCountingDown = true
        countdownSeconds = 10
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] t in
            guard let self else { return }
            if self.countdownSeconds > 0 { self.countdownSeconds -= 1 }
            else { t.invalidate(); self.endSession() }
        }
    }

    func endSession() {
        countdownTimer?.invalidate()
        isCountingDown = false
        sessionEnded = true
        if var s = currentSession {
            if let v = currentVideo { s.videosWatched.append(v.id) }
            s.durationMinutes = s.videosWatched.count * 5
            sessions.append(s)
        }
        currentSession = nil
        currentVideo = nil
        showingEndWarning = false
    }

    func completeOnboarding() { isOnboarded = true }
}

