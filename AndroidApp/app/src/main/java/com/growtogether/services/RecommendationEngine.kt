package com.growtogether.services

import com.growtogether.data.SampleCatalog
import com.growtogether.models.*
import java.util.Calendar

/**
 * Pure scoring / recommendation algorithm.
 * Mirrors RecommendationEngine.swift – no Android framework dependencies.
 */
class RecommendationEngine {

    companion object {
        private const val BASE_SCORE = 40
        private const val INTEREST_BONUS = 12
        private const val AREA_PENALTY = 4
        private const val DURATION_BONUS = 4
        private const val MOMENT_BONUS = 18
    }

    // -----------------------------------------------------------------------
    // Public API
    // -----------------------------------------------------------------------

    /**
     * Returns a scored, ranked list of recommendations for the given profile
     * and context.  Top 3 are shown to the child.
     */
    fun makeRecommendations(
        profile: ChildProfile,
        moment: RoutineMoment,
        recentSessions: List<ViewingSession>
    ): List<VideoRecommendationCard> {
        val recentAreas = recentSessions
            .takeLast(7)
            .groupBy { it.developmentalArea }
            .mapValues { it.value.size }

        return SampleCatalog.videos
            .filter { ageFilter(it, profile.age) }
            .map { video -> score(video, profile, moment, recentAreas) }
            .sortedByDescending { it.score }
    }

    /**
     * A contextual coaching tip for the parent – mirrors coachTip() in Swift.
     */
    fun coachTip(profile: ChildProfile, moment: RoutineMoment): String = when (moment) {
        RoutineMoment.BEDTIME ->
            "Dim the screen brightness and sit close. A calm voice helps ${profile.name} transition to sleep."
        RoutineMoment.BUSY_HOME ->
            "Give ${profile.name} one clear choice, then set a timer so they know when it ends."
        RoutineMoment.TRAVEL ->
            "Headphones can help ${profile.name} stay engaged without disturbing others nearby."
        RoutineMoment.CALM_DOWN ->
            "Sit beside ${profile.name} during the video and narrate what you notice together."
    }

    /**
     * Dynamic home headline – mirrors homeHeadline() in Swift.
     */
    fun homeHeadline(profile: ChildProfile, moment: RoutineMoment): String = when (moment) {
        RoutineMoment.BEDTIME -> "Wind down with ${profile.name} 🌙"
        RoutineMoment.BUSY_HOME -> "Quick picks for a busy moment 🏠"
        RoutineMoment.TRAVEL -> "On-the-go picks for ${profile.name} ✈️"
        RoutineMoment.CALM_DOWN -> "Help ${profile.name} find calm 🌈"
    }

    /**
     * Weekly analytics – mirrors weeklyDigest() in Swift.
     */
    fun weeklyDigest(sessions: List<ViewingSession>): WeeklyDigest {
        val cal = Calendar.getInstance()
        cal.add(Calendar.DAY_OF_YEAR, -7)
        val weekAgo = cal.timeInMillis

        val weekSessions = sessions.filter { it.date >= weekAgo }
        val areaBreakdown = DevelopmentalArea.values()
            .map { area ->
                AreaProgress(area, weekSessions.count { it.developmentalArea == area })
            }
            .filter { it.count > 0 }

        return WeeklyDigest(
            totalMinutes = weekSessions.sumOf { it.durationMinutes },
            sessionCount = weekSessions.size,
            smoothEndings = weekSessions.count { it.endedSmoothly },
            aiGuidedSessions = weekSessions.count { it.usedAIGuidance },
            areaBreakdown = areaBreakdown
        )
    }

    /**
     * Context-aware transition cue – mirrors transitionCue() in Swift.
     */
    fun transitionCue(age: Int, moment: RoutineMoment): String = when {
        moment == RoutineMoment.BEDTIME -> "The video is over – time to close your eyes and rest."
        moment == RoutineMoment.CALM_DOWN -> "All done! You handled that so well. Let's take three deep breaths."
        age <= 3 -> "All done! The screen is going night-night. What shall we do next?"
        else -> "Great choice! The video is finished. Screen off – what's next?"
    }

    // -----------------------------------------------------------------------
    // Private helpers
    // -----------------------------------------------------------------------

    private fun ageFilter(video: VideoResource, age: Int): Boolean =
        age in video.minAge..video.maxAge

    private fun score(
        video: VideoResource,
        profile: ChildProfile,
        moment: RoutineMoment,
        recentAreas: Map<DevelopmentalArea, Int>
    ): VideoRecommendationCard {
        var points = BASE_SCORE

        // Interest bonus
        val interestMatches = video.focusTags.count { it in profile.interests }
        points += interestMatches * INTEREST_BONUS

        // Duration bonus (shorter = higher for heavy users; general bonus for short content)
        points += when {
            video.durationMinutes <= 4 && profile.screenHabit == ScreenHabit.HEAVY -> DURATION_BONUS * 2
            video.durationMinutes <= 4 -> DURATION_BONUS
            video.durationMinutes >= 7 -> -DURATION_BONUS
            else -> 0
        }

        // Area balance penalty
        val recentUseCount = recentAreas[video.developmentalArea] ?: 0
        points -= recentUseCount * AREA_PENALTY

        // Moment-specific adjustments
        points += when (moment) {
            RoutineMoment.BEDTIME -> if (video.isCalming && video.pace == VideoPace.SLOW) MOMENT_BONUS else -MOMENT_BONUS / 2
            RoutineMoment.CALM_DOWN -> if (video.isCalming) MOMENT_BONUS else 0
            RoutineMoment.TRAVEL -> if (video.supportsIndependentViewing) MOMENT_BONUS / 2 else 0
            RoutineMoment.BUSY_HOME -> if (video.supportsIndependentViewing) MOMENT_BONUS / 2 else 0
        }

        // Emotional pattern adjustments
        if (EmotionalPattern.FRUSTRATION in profile.emotionalPatterns && video.complexity == VideoComplexity.ADVANCED) {
            points -= DURATION_BONUS * 2
        }
        if (EmotionalPattern.HIGH_ENERGY in profile.emotionalPatterns && video.pace == VideoPace.LIVELY) {
            points += DURATION_BONUS
        }

        val support = buildSupport(video, profile, moment)

        return VideoRecommendationCard(
            video = video,
            score = maxOf(0, points),
            support = support
        )
    }

    private fun buildSupport(
        video: VideoResource,
        profile: ChildProfile,
        moment: RoutineMoment
    ): RecommendationSupport {
        val reason = buildReason(video, profile)
        return RecommendationSupport(
            reason = reason,
            coViewPrompt = video.defaultPrompt,
            followUpActivity = video.defaultFollowUp,
            transitionCue = transitionCue(profile.age, moment),
            safetyNote = if (!video.supportsIndependentViewing) "Works best with a grown-up nearby." else null
        )
    }

    private fun buildReason(video: VideoResource, profile: ChildProfile): String {
        val matchedInterest = video.focusTags.firstOrNull { it in profile.interests }
        return if (matchedInterest != null) {
            "Matches ${profile.name}'s interest in ${matchedInterest.label.lowercase()} and supports ${video.developmentalArea.label.lowercase()} development."
        } else {
            "A great ${video.developmentalArea.label.lowercase()} pick for age ${profile.age}."
        }
    }
}
