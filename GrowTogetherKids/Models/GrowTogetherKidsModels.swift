import Foundation

enum KidsTab: Hashable {
    case home
    case play
    case routines
    case rewards
    case profile
}

enum ParentLinkState: String, Codable, Sendable {
    case readyToPair
    case paired

    var title: String {
        switch self {
        case .readyToPair: "Ready to pair"
        case .paired: "Connected"
        }
    }

    var subtitle: String {
        switch self {
        case .readyToPair: "This demo keeps the child app independent until pairing is implemented."
        case .paired: "Parent insights and child progress are shared."
        }
    }
}

enum KidScreenTimeStage: String, Codable, CaseIterable, Identifiable, Sendable {
    case pickOne
    case lastOne
    case allDone

    var id: String { rawValue }

    var headline: String {
        switch self {
        case .pickOne: "Pick one screen thing"
        case .lastOne: "This is the last one"
        case .allDone: "Screen time is all done"
        }
    }

    var summary: String {
        switch self {
        case .pickOne: "Now you choose one. After that, you get one last screen turn."
        case .lastOne: "When this one ends, the screen says bye-bye."
        case .allDone: "Nice job stopping. Now it is time for your next real-world thing."
        }
    }

    var systemImage: String {
        switch self {
        case .pickOne: "1.circle.fill"
        case .lastOne: "hand.wave.fill"
        case .allDone: "checkmark.circle.fill"
        }
    }

    var nowText: String {
        switch self {
        case .pickOne: "Choose one short adventure."
        case .lastOne: "Enjoy this last screen choice."
        case .allDone: "Put the screen away."
        }
    }

    var nextText: String {
        switch self {
        case .pickOne: "After it ends, you get one last pick."
        case .lastOne: "After it ends, wave bye-bye to the screen."
        case .allDone: "Do one calm helper job."
        }
    }

    var laterText: String {
        switch self {
        case .pickOne: "Then it is time for a helper job."
        case .lastOne: "Then it is time for a helper job."
        case .allDone: "Later you can come back for a new plan."
        }
    }

    var actionTitle: String {
        switch self {
        case .pickOne: "Show next step"
        case .lastOne: "Show all-done card"
        case .allDone: "Start a new screen plan"
        }
    }

    var nextStage: KidScreenTimeStage {
        switch self {
        case .pickOne: .lastOne
        case .lastOne: .allDone
        case .allDone: .pickOne
        }
    }

    var theme: KidAdventureTheme {
        switch self {
        case .pickOne: .ocean
        case .lastOne: .coral
        case .allDone: .mint
        }
    }
}

enum KidAvatar: String, CaseIterable, Codable, Identifiable, Sendable {
    case fox
    case panda
    case whale
    case bunny

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fox: "Fox"
        case .panda: "Panda"
        case .whale: "Whale"
        case .bunny: "Bunny"
        }
    }

    var systemImage: String {
        switch self {
        case .fox: "flame.fill"
        case .panda: "leaf.fill"
        case .whale: "drop.fill"
        case .bunny: "sparkles"
        }
    }
}

enum KidMood: String, CaseIterable, Codable, Identifiable, Sendable {
    case excited
    case focused
    case calm
    case sleepy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .excited: "Excited"
        case .focused: "Focused"
        case .calm: "Calm"
        case .sleepy: "Sleepy"
        }
    }

    var cheerMessage: String {
        switch self {
        case .excited: "Let your energy lead a playful mission."
        case .focused: "Perfect moment for a thinking game."
        case .calm: "A gentle adventure fits your mood."
        case .sleepy: "Pick a slower routine and wind down."
        }
    }

    var systemImage: String {
        switch self {
        case .excited: "sun.max.fill"
        case .focused: "scope"
        case .calm: "cloud.fill"
        case .sleepy: "moon.stars.fill"
        }
    }
}

enum KidAdventureTheme: String, Codable, Sendable {
    case coral
    case ocean
    case mint
    case plum
}

struct KidCompanionProfile: Codable, Equatable, Sendable {
    var name: String
    var age: Int
    var avatar: KidAvatar
    var demoPairCode: String
    var linkState: ParentLinkState
}

struct KidAdventure: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let durationMinutes: Int
    let starReward: Int
    let goal: String
    let systemImage: String
    let theme: KidAdventureTheme
}

struct KidRoutineTask: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let bestTime: String
    let systemImage: String
    let starReward: Int
}

struct KidBadge: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let systemImage: String
    let starsRequired: Int
}

enum KidsCatalog {
    static let adventures: [KidAdventure] = [
        KidAdventure(
            id: "story-forest",
            title: "Story Forest",
            summary: "Follow a glowing trail and finish one tiny story quest together or solo.",
            durationMinutes: 8,
            starReward: 2,
            goal: "Build calm attention through a short guided story.",
            systemImage: "book.pages.fill",
            theme: .coral
        ),
        KidAdventure(
            id: "counting-rocket",
            title: "Counting Rocket",
            summary: "Count boosts, tap stars, and help the rocket glide home.",
            durationMinutes: 6,
            starReward: 3,
            goal: "Practice early number confidence without pressure.",
            systemImage: "rocket.fill",
            theme: .ocean
        ),
        KidAdventure(
            id: "kindness-garden",
            title: "Kindness Garden",
            summary: "Plant a flower each time you choose a caring action.",
            durationMinutes: 5,
            starReward: 2,
            goal: "Support emotional language and gentle reflection.",
            systemImage: "heart.fill",
            theme: .mint
        ),
        KidAdventure(
            id: "stretch-parade",
            title: "Stretch Parade",
            summary: "Copy silly movements and march through a one-song parade.",
            durationMinutes: 7,
            starReward: 2,
            goal: "Turn extra energy into a short movement break.",
            systemImage: "figure.dance",
            theme: .plum
        )
    ]

    static let routines: [KidRoutineTask] = [
        KidRoutineTask(
            id: "breathing",
            title: "Balloon Breaths",
            summary: "Take three big breaths and imagine a balloon getting bigger.",
            bestTime: "Any calm-down moment",
            systemImage: "wind",
            starReward: 1
        ),
        KidRoutineTask(
            id: "tidy-up",
            title: "Two-Minute Tidy",
            summary: "Put away a few toys before the next activity starts.",
            bestTime: "After playtime",
            systemImage: "sparkles.rectangle.stack.fill",
            starReward: 2
        ),
        KidRoutineTask(
            id: "kind-words",
            title: "Kind Words",
            summary: "Say one kind thing to a parent, sibling, or friend.",
            bestTime: "Anytime today",
            systemImage: "bubble.left.and.text.bubble.right.fill",
            starReward: 2
        )
    ]

    static let badges: [KidBadge] = [
        KidBadge(
            id: "hello-helper",
            title: "Hello Helper",
            summary: "You started your first kid mission.",
            systemImage: "hand.thumbsup.fill",
            starsRequired: 1
        ),
        KidBadge(
            id: "steady-star",
            title: "Steady Star",
            summary: "You earned enough stars to show great consistency.",
            systemImage: "star.fill",
            starsRequired: 8
        ),
        KidBadge(
            id: "super-friend",
            title: "Super Friend",
            summary: "You practiced routines that help your family day feel smoother.",
            systemImage: "person.2.fill",
            starsRequired: 12
        )
    ]
}
