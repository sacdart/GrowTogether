import Foundation

struct RecommendationEngine {
    func makeRecommendations(
        profile: ChildProfile,
        moment: RoutineMoment,
        catalog: [VideoResource],
        sessions: [ViewingSession]
    ) -> [VideoRecommendationCard] {
        let weeklyDigest = weeklyDigest(from: sessions)
        let weeklyLookup = Dictionary(uniqueKeysWithValues: weeklyDigest.areaBreakdown.map { ($0.area, $0.count) })

        return catalog
            .filter { $0.ageRange.contains(profile.age) }
            .map { video in
                let score = recommendationScore(
                    for: video,
                    profile: profile,
                    moment: moment,
                    recentAreaCount: weeklyLookup[video.developmentalArea, default: 0]
                )

                return VideoRecommendationCard(
                    video: video,
                    score: score,
                    support: fallbackSupport(
                        for: video,
                        profile: profile,
                        moment: moment,
                        recentAreaCount: weeklyLookup[video.developmentalArea, default: 0]
                    ),
                    isAIGenerated: false
                )
            }
            .sorted {
                if $0.score == $1.score {
                    return $0.video.durationMinutes < $1.video.durationMinutes
                }
                return $0.score > $1.score
            }
    }

    func coachTip(profile: ChildProfile, moment: RoutineMoment) -> String {
        switch moment {
        case .busyHome:
            return "Use one short sentence before the video and one short check-in after it. That keeps the moment supportive without slowing your routine."
        case .bedtime:
            return "Keep your voice softer than the video and preview what happens next. Preschoolers settle faster when the ending is predictable."
        case .travel:
            return "Name the plan before tapping play: one video, then a simple off-screen job. Clear limits help make travel screen time feel calmer."
        case .calmDown:
            return profile.age <= 3
                ? "Mirror the calm pace you want. Slow words and simple gestures help younger children shift out of big feelings."
                : "Invite one breath, one observation, and one next step. A tiny routine helps older preschoolers regain control."
        }
    }

    func homeHeadline(for moment: RoutineMoment, cards: [VideoRecommendationCard]) -> String {
        guard let topCard = cards.first else {
            return "A calmer, guided way to watch"
        }

        switch moment {
        case .bedtime:
            return "Tonight's gentlest fit leads with \(topCard.video.title)"
        case .busyHome:
            return "Quick guided picks for a busy moment"
        case .travel:
            return "Focused choices for when you are on the move"
        case .calmDown:
            return "Lower-stimulation picks for a smoother reset"
        }
    }

    func weeklyDigest(from sessions: [ViewingSession]) -> WeeklyDigest {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let weeklySessions = sessions.filter { $0.date >= weekStart }
        let totalMinutes = weeklySessions.reduce(0) { $0 + $1.durationMinutes }
        let smoothEndings = weeklySessions.filter(\.endedSmoothly).count
        let aiGuidedSessions = weeklySessions.filter(\.usedAIGuidance).count

        let breakdown = DevelopmentalArea.allCases.map { area in
            AreaProgress(
                area: area,
                count: weeklySessions.filter { $0.developmentalArea == area }.count
            )
        }

        return WeeklyDigest(
            totalMinutes: totalMinutes,
            sessionCount: weeklySessions.count,
            smoothEndings: smoothEndings,
            aiGuidedSessions: aiGuidedSessions,
            areaBreakdown: breakdown
        )
    }

    private func recommendationScore(
        for video: VideoResource,
        profile: ChildProfile,
        moment: RoutineMoment,
        recentAreaCount: Int
    ) -> Int {
        var score = 40

        let matchingInterestCount = Set(video.focusTags).intersection(profile.interests).count
        score += matchingInterestCount * 12

        score += max(0, 8 - video.durationMinutes) * 2
        score -= recentAreaCount * 4

        if profile.screenHabit == .heavy {
            score += video.durationMinutes <= 5 ? 8 : -6
        }

        if profile.emotionalPatterns.contains(.frustration), video.complexity == .advanced {
            score -= 10
        }

        if profile.emotionalPatterns.contains(.highEnergy), moment == .bedtime {
            score += video.isCalming ? 10 : -10
        }

        switch moment {
        case .busyHome:
            score += video.supportsIndependentViewing ? 10 : -4
        case .bedtime:
            score += video.isCalming ? 18 : -12
            score += video.pace == .slow ? 8 : 0
            score -= video.pace == .lively ? 10 : 0
        case .travel:
            score += video.durationMinutes <= 5 ? 10 : 0
            score += video.supportsIndependentViewing ? 6 : 0
        case .calmDown:
            score += video.isCalming ? 16 : -6
            score += video.pace == .slow ? 8 : 0
        }

        return score
    }

    private func fallbackSupport(
        for video: VideoResource,
        profile: ChildProfile,
        moment: RoutineMoment,
        recentAreaCount: Int
    ) -> RecommendationSupport {
        var reasonParts: [String] = []

        if let firstInterest = video.focusTags.first(where: { profile.interests.contains($0) }) {
            reasonParts.append("It lines up with \(profile.name)'s interest in \(firstInterest.title.lowercased()).")
        }

        if video.durationMinutes <= 5 {
            reasonParts.append("It stays short enough to end without a long tug-of-war.")
        }

        switch moment {
        case .bedtime:
            if video.isCalming {
                reasonParts.append("Its gentler pace is a better fit for bedtime.")
            }
        case .busyHome:
            if video.supportsIndependentViewing {
                reasonParts.append("It works well when you are nearby but multitasking.")
            }
        case .travel:
            reasonParts.append("The structure is simple enough for a waiting or travel moment.")
        case .calmDown:
            if video.isCalming {
                reasonParts.append("The tone helps lower stimulation instead of ramping it up.")
            }
        }

        if recentAreaCount == 0 {
            reasonParts.append("It adds a developmental area your family has not used much this week.")
        }

        if reasonParts.isEmpty {
            reasonParts.append("It is a developmentally reasonable match for \(profile.age)-year-old children.")
        }

        let safetyNote: String?
        if moment == .bedtime, !video.isCalming {
            safetyNote = "Better earlier in the day unless you plan a slower wind-down after it."
        } else if video.pace == .lively {
            safetyNote = "This one is a bit busier, so it works best with quick parent check-ins."
        } else if !video.supportsIndependentViewing {
            safetyNote = "Best when an adult can stay close for one or two moments of support."
        } else {
            safetyNote = nil
        }

        return RecommendationSupport(
            reason: reasonParts.joined(separator: " "),
            coViewPrompt: video.defaultPrompt,
            followUpActivity: video.defaultFollowUp,
            transitionCue: transitionCue(for: video, age: profile.age, moment: moment),
            safetyNote: safetyNote
        )
    }

    private func transitionCue(for video: VideoResource, age: Int, moment: RoutineMoment) -> String {
        if age <= 3 {
            switch moment {
            case .bedtime:
                return "Last video, then snuggle time. \(video.defaultTransitionCue)"
            case .busyHome:
                return "Last one, then we help with the next home job."
            case .travel:
                return "Last one, then we look for something outside the screen."
            case .calmDown:
                return "Last one, then we take a slow breath together."
            }
        }

        switch moment {
        case .bedtime:
            return "This is the last video. After it ends, we move into the next bedtime step together."
        case .busyHome:
            return "This is the last video. When it ends, we switch to a short real-world task."
        case .travel:
            return "This is the last video. After it ends, we can play a simple noticing game."
        case .calmDown:
            return "This is the last video. Next we use one calm action away from the screen."
        }
    }
}
