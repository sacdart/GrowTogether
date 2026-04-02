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
