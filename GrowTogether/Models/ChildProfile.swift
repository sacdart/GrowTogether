import Foundation

struct ChildProfile: Identifiable, Codable {
    var id = UUID()
    var name: String
    var age: Int
    var interests: [String]
    var homeLanguage: String
    var screenHabit: ScreenHabit
    var emotionalPatterns: [EmotionalPattern]

    enum ScreenHabit: String, Codable, CaseIterable {
        case light    = "Light (< 1 hr/day)"
        case moderate = "Moderate (1–2 hrs/day)"
        case heavy    = "Heavy (> 2 hrs/day)"
    }

    enum EmotionalPattern: String, Codable, CaseIterable, Identifiable {
        var id: String { rawValue }
        case boredom     = "Gets Bored Easily"
        case excitement  = "Gets Overexcited"
        case frustration = "Easily Frustrated"
        case calm        = "Generally Calm"
    }

    static var sample: ChildProfile {
        ChildProfile(name: "Mia", age: 4,
                     interests: ["Animals", "Music", "Stories"],
                     homeLanguage: "English",
                     screenHabit: .moderate,
                     emotionalPatterns: [.excitement])
    }
}

struct VideoRecommendation: Identifiable, Codable {
    var id = UUID()
    var title: String
    var durationMinutes: Int
    var minAge: Int
    var maxAge: Int
    var developmentalArea: DevelopmentalArea
    var coViewPrompt: String
    var followUpActivity: String
    var isCalm: Bool

    enum DevelopmentalArea: String, Codable, CaseIterable {
        case language   = "Language & Communication"
        case emotion    = "Emotional Understanding"
        case counting   = "Numbers & Counting"
        case calming    = "Calming & Relaxation"
        case creativity = "Creativity & Imagination"
    }

    var ageRange: ClosedRange<Int> { minAge...maxAge }

    static var samples: [VideoRecommendation] {[
        VideoRecommendation(
            title: "Animal Sounds Adventure",
            durationMinutes: 5, minAge: 2, maxAge: 6,
            developmentalArea: .language,
            coViewPrompt: "Ask your child: What animal did you hear first?",
            followUpActivity: "Make animal sounds together and guess each one!",
            isCalm: false),
        VideoRecommendation(
            title: "Counting with Dino",
            durationMinutes: 4, minAge: 3, maxAge: 6,
            developmentalArea: .counting,
            coViewPrompt: "Count along using your fingers!",
            followUpActivity: "Find 5 objects and count them together.",
            isCalm: false),
        VideoRecommendation(
            title: "Goodnight, Little Star",
            durationMinutes: 6, minAge: 2, maxAge: 5,
            developmentalArea: .calming,
            coViewPrompt: "Snuggle close and ask: How does the star feel?",
            followUpActivity: "Take 3 deep breaths together before sleep.",
            isCalm: true),
        VideoRecommendation(
            title: "Feelings Faces",
            durationMinutes: 5, minAge: 2, maxAge: 6,
            developmentalArea: .emotion,
            coViewPrompt: "Can you make a happy face? A surprised face?",
            followUpActivity: "Draw how you felt today together.",
            isCalm: false),
        VideoRecommendation(
            title: "The Little Cloud",
            durationMinutes: 7, minAge: 3, maxAge: 6,
            developmentalArea: .creativity,
            coViewPrompt: "What do you think will happen next?",
            followUpActivity: "Draw your own cloud and give it a name!",
            isCalm: true)
    ]}
}

struct ViewingSession: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var childProfileId: UUID
    var videosWatched: [UUID]
    var durationMinutes: Int
    var parentMode: ParentMode

    enum ParentMode: String, Codable, CaseIterable {
        case fullCoViewing = "Full Co-Viewing"
        case lightTouch    = "Light-Touch"
        case guided        = "Guided Independent"
    }
}
