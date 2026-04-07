import Foundation

#if canImport(FoundationModels)
import FoundationModels

@available(iOS 26.0, *)
@Generable
private struct GeneratedRecommendationSupport {
    @Guide(description: "A warm parent-facing explanation in one or two short sentences that says why the video fits the child and moment. Avoid diagnostic language.")
    let reason: String

    @Guide(description: "One brief question or co-view prompt for the parent to use during the video. Keep it under 18 words.")
    let coViewPrompt: String

    @Guide(description: "One simple off-screen follow-up activity for a busy family. Keep it concrete and realistic.")
    let followUpActivity: String

    @Guide(description: "A calm transition cue that makes it clear the current video is the last one.")
    let transitionCue: String
}
#endif

enum AppleIntelligenceAvailability: Equatable, Sendable {
    case available
    case notEnabled
    case notReady
    case unsupported
    case unavailable(String)

    var isAvailable: Bool {
        if case .available = self {
            return true
        }
        return false
    }

    var message: String {
        switch self {
        case .available:
            return "Apple Intelligence is tailoring today's guidance on device."
        case .notEnabled:
            return "Apple Intelligence is turned off, so the app is using its built-in guidance rules."
        case .notReady:
            return "Apple Intelligence is not ready yet, so the app is temporarily using its built-in guidance rules."
        case .unsupported:
            return "This device cannot use Apple Intelligence, so the app is using its built-in guidance rules."
        case .unavailable(let detail):
            return "Apple Intelligence is unavailable right now (\(detail)), so the app is using its built-in guidance rules."
        }
    }
}

struct AppleIntelligenceService {
    func availability() -> AppleIntelligenceAvailability {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            switch SystemLanguageModel.default.availability {
            case .available:
                return .available
            case .unavailable(.appleIntelligenceNotEnabled):
                return .notEnabled
            case .unavailable(.modelNotReady):
                return .notReady
            case .unavailable(.deviceNotEligible):
                return .unsupported
            case .unavailable(let other):
                return .unavailable(String(describing: other))
            }
        }
        #endif

        return .unsupported
    }

    func personalize(
        fallback: RecommendationSupport,
        for video: VideoResource,
        profile: ChildProfile,
        moment: RoutineMoment,
        mode: ParentSupportMode,
        recentSessions: [ViewingSession]
    ) async -> RecommendationSupport? {
        #if canImport(FoundationModels)
        guard #available(iOS 26.0, *), availability().isAvailable else {
            return nil
        }

        let recentSummary = recentSessions
            .prefix(3)
            .map { "\($0.videoTitle) for \($0.developmentalArea.title.lowercased())" }
            .joined(separator: ", ")

        let instructions = Instructions {
            "You are Grow Together, a child-safe family guidance assistant for parents of children age 2 to 6."
            "Write short, warm, practical guidance."
            "Do not make medical, legal, or diagnostic claims."
            "Never encourage more screen time."
            "Keep the transition cue calm and clear that the current video is the last one."
            "Adapt the language to the child's age and the parent's availability."
        }

        let session = LanguageModelSession(instructions: instructions)
        let prompt = Prompt {
            "Personalize support for a recommended video in a preschool media-guidance app."
            "Child name: \(profile.name). Age: \(profile.age). Home language: \(profile.homeLanguage)."
            "Interests: \(profile.interests.map(\.title).joined(separator: ", "))."
            "Screen habit: \(profile.screenHabit.title)."
            "Emotional patterns: \(profile.emotionalPatterns.map(\.title).joined(separator: ", "))."
            "Routine moment: \(moment.title). Parent support mode: \(mode.title)."
            "Video title: \(video.title)."
            "Video summary: \(video.summary)"
            "Developmental area: \(video.developmentalArea.title)."
            "Video pace: \(video.pace.rawValue). Complexity: \(video.complexity.rawValue). Duration: \(video.durationMinutes) minutes."
            "Recent sessions, if any: \(recentSummary.isEmpty ? "None yet." : recentSummary)"
            "Fallback reason: \(fallback.reason)"
            "Fallback prompt: \(fallback.coViewPrompt)"
            "Fallback follow-up: \(fallback.followUpActivity)"
            "Fallback transition: \(fallback.transitionCue)"
            "Return stronger but still realistic support copy."
        }

        do {
            let response = try await session.respond(to: prompt, generating: GeneratedRecommendationSupport.self)

            return RecommendationSupport(
                reason: response.content.reason,
                coViewPrompt: response.content.coViewPrompt,
                followUpActivity: response.content.followUpActivity,
                transitionCue: response.content.transitionCue,
                safetyNote: fallback.safetyNote
            )
        } catch {
            return nil
        }
        #else
        return nil
        #endif
    }
}
