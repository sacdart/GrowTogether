import Foundation

enum AppTab: Hashable {
    case home
    case library
    case session
    case insights
    case settings
}

enum InterestTag: String, CaseIterable, Codable, Identifiable, Sendable {
    case animals
    case music
    case stories
    case numbers
    case art
    case science
    case movement
    case feelings
    case nature

    var id: String { rawValue }

    var title: String {
        switch self {
        case .animals: "Animals"
        case .music: "Music"
        case .stories: "Stories"
        case .numbers: "Numbers"
        case .art: "Art"
        case .science: "Science"
        case .movement: "Movement"
        case .feelings: "Feelings"
        case .nature: "Nature"
        }
    }
}

enum ScreenHabit: String, CaseIterable, Codable, Identifiable, Sendable {
    case light
    case moderate
    case heavy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .light: "Light, under 1 hour"
        case .moderate: "Moderate, 1 to 2 hours"
        case .heavy: "Heavy, over 2 hours"
        }
    }
}

enum EmotionalPattern: String, CaseIterable, Codable, Identifiable, Sendable {
    case boredom
    case highEnergy
    case frustration
    case calm

    var id: String { rawValue }

    var title: String {
        switch self {
        case .boredom: "Gets bored easily"
        case .highEnergy: "Gets overexcited"
        case .frustration: "Easily frustrated"
        case .calm: "Usually calm"
        }
    }
}

enum RoutineMoment: String, CaseIterable, Codable, Identifiable, Sendable {
    case busyHome
    case bedtime
    case travel
    case calmDown

    var id: String { rawValue }

    var title: String {
        switch self {
        case .busyHome: "Busy at home"
        case .bedtime: "Before bedtime"
        case .travel: "Travel or waiting"
        case .calmDown: "Need to calm down"
        }
    }

    var summary: String {
        switch self {
        case .busyHome: "Short, easy-to-exit picks for moments like cooking or chores."
        case .bedtime: "Gentle pacing, lighter stimulation, and calmer endings."
        case .travel: "Portable picks that stay focused and brief."
        case .calmDown: "Steady choices that support regulation and smoother transitions."
        }
    }

    var systemImage: String {
        switch self {
        case .busyHome: "frying.pan.fill"
        case .bedtime: "moon.stars.fill"
        case .travel: "car.fill"
        case .calmDown: "leaf.fill"
        }
    }
}

enum ParentSupportMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case fullCoViewing
    case lightTouch
    case guidedIndependent

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fullCoViewing: "Full co-viewing"
        case .lightTouch: "Light-touch support"
        case .guidedIndependent: "Guided independent"
        }
    }

    var shortDescription: String {
        switch self {
        case .fullCoViewing: "You have time to watch and talk together."
        case .lightTouch: "You are nearby, but you need a quick plan."
        case .guidedIndependent: "You need safe structure and a clear stopping point."
        }
    }

    var systemImage: String {
        switch self {
        case .fullCoViewing: "person.2.fill"
        case .lightTouch: "hand.raised.fill"
        case .guidedIndependent: "sparkles.tv.fill"
        }
    }
}

enum DevelopmentalArea: String, CaseIterable, Codable, Identifiable, Sendable {
    case language
    case emotion
    case counting
    case calming
    case creativity
    case movement
    case science

    var id: String { rawValue }

    var title: String {
        switch self {
        case .language: "Language"
        case .emotion: "Emotion"
        case .counting: "Counting"
        case .calming: "Calming"
        case .creativity: "Creativity"
        case .movement: "Movement"
        case .science: "Science"
        }
    }
}

enum LastVideoCueAgeBand: String, CaseIterable, Codable, Identifiable, Sendable {
    case ages2to3
    case ages4to5
    case age6

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ages2to3: "Ages 2 to 3"
        case .ages4to5: "Ages 4 to 5"
        case .age6: "Age 6"
        }
    }

    var summary: String {
        switch self {
        case .ages2to3: "Short, concrete language with a calm next step."
        case .ages4to5: "Clear language that names the ending and what happens next."
        case .age6: "Slightly fuller language that still keeps the limit predictable."
        }
    }

    var examplePrompt: String {
        switch self {
        case .ages2to3: "Last video, then we do our next calm thing together."
        case .ages4to5: "This is the last video. When it ends, we move to our next activity."
        case .age6: "This is the last video. After it ends, we move on to the next part of the routine."
        }
    }

    static func forAge(_ age: Int) -> LastVideoCueAgeBand {
        switch age {
        case ..<4:
            return .ages2to3
        case 4...5:
            return .ages4to5
        default:
            return .age6
        }
    }
}

enum LastVideoCueAudioMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case textOnly
    case spokenCue
    case parentRecording

    var id: String { rawValue }

    var title: String {
        switch self {
        case .textOnly: "Text only"
        case .spokenCue: "Spoken cue"
        case .parentRecording: "Parent recording"
        }
    }

    var summary: String {
        switch self {
        case .textOnly: "Show the cue on screen without sound."
        case .spokenCue: "Read the cue aloud with the system voice."
        case .parentRecording: "Play a parent-recorded cue or sound."
        }
    }
}

enum LastVideoCueVoiceStyle: String, CaseIterable, Codable, Identifiable, Sendable {
    case gentle
    case warm
    case playful

    var id: String { rawValue }

    var title: String {
        switch self {
        case .gentle: "Gentle"
        case .warm: "Warm"
        case .playful: "Playful"
        }
    }

    var summary: String {
        switch self {
        case .gentle: "Softer and slower."
        case .warm: "Balanced and steady."
        case .playful: "A little brighter and more upbeat."
        }
    }
}

enum VideoPace: String, Codable, Sendable {
    case slow
    case steady
    case lively
}

enum VideoComplexity: String, Codable, Sendable {
    case simple
    case moderate
    case advanced
}

struct ChildProfile: Codable, Equatable, Sendable {
    var name: String
    var age: Int
    var interests: [InterestTag]
    var homeLanguage: String
    var screenHabit: ScreenHabit
    var emotionalPatterns: [EmotionalPattern]
    var commonMoments: [RoutineMoment]
}

struct LastVideoCueSettings: Codable, Equatable, Sendable {
    var audioMode: LastVideoCueAudioMode = .spokenCue
    var voiceStyle: LastVideoCueVoiceStyle = .gentle
    var ages2to3Prompt: String = ""
    var ages4to5Prompt: String = ""
    var age6Prompt: String = ""
    var parentRecordingFileName: String?

    func storedPrompt(for band: LastVideoCueAgeBand) -> String {
        switch band {
        case .ages2to3:
            return ages2to3Prompt
        case .ages4to5:
            return ages4to5Prompt
        case .age6:
            return age6Prompt
        }
    }

    func customPrompt(for age: Int) -> String? {
        trimmedPrompt(for: .forAge(age))
    }

    mutating func setPrompt(_ prompt: String, for band: LastVideoCueAgeBand) {
        switch band {
        case .ages2to3:
            ages2to3Prompt = prompt
        case .ages4to5:
            ages4to5Prompt = prompt
        case .age6:
            age6Prompt = prompt
        }
    }

    private func trimmedPrompt(for band: LastVideoCueAgeBand) -> String? {
        let trimmed = storedPrompt(for: band).trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

struct VideoResource: Identifiable, Codable, Hashable, Sendable {
    var id = UUID()
    let title: String
    let summary: String
    let sourceLabel: String
    let durationMinutes: Int
    let minAge: Int
    let maxAge: Int
    let developmentalArea: DevelopmentalArea
    let focusTags: [InterestTag]
    let pace: VideoPace
    let complexity: VideoComplexity
    let isCalming: Bool
    let supportsIndependentViewing: Bool
    let defaultPrompt: String
    let defaultFollowUp: String
    let defaultTransitionCue: String

    var ageRange: ClosedRange<Int> {
        minAge...maxAge
    }
}

struct RecommendationSupport: Codable, Hashable, Sendable {
    var reason: String
    var coViewPrompt: String
    var followUpActivity: String
    var transitionCue: String
    var safetyNote: String?
}

struct VideoRecommendationCard: Identifiable, Hashable, Sendable {
    let video: VideoResource
    let score: Int
    var support: RecommendationSupport
    var isAIGenerated: Bool

    var id: UUID { video.id }
}

struct ActiveSession: Identifiable, Hashable, Sendable {
    var id = UUID()
    var mode: ParentSupportMode
    var moment: RoutineMoment
    var availableChoices: [VideoRecommendationCard]
    var selectedRecommendation: VideoRecommendationCard?
    var countdownSeconds: Int?
    var transitionMessage: String
    var startedAt = Date()
}

struct ViewingSession: Identifiable, Codable, Hashable, Sendable {
    var id = UUID()
    let date: Date
    let childName: String
    let videoTitle: String
    let developmentalArea: DevelopmentalArea
    let durationMinutes: Int
    let mode: ParentSupportMode
    let moment: RoutineMoment
    let endedSmoothly: Bool
    let followUpActivity: String
    let usedAIGuidance: Bool
}

struct CompletedSessionSummary: Hashable, Sendable {
    let title: String
    let followUpActivity: String
    let coViewPrompt: String
    let endedSmoothly: Bool
    let usedAIGuidance: Bool
    let finishedAt: Date
}

struct AreaProgress: Identifiable, Hashable, Sendable {
    let area: DevelopmentalArea
    let count: Int

    var id: String { area.id }
}

struct WeeklyDigest: Hashable, Sendable {
    let totalMinutes: Int
    let sessionCount: Int
    let smoothEndings: Int
    let aiGuidedSessions: Int
    let areaBreakdown: [AreaProgress]
}
