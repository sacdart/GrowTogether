package com.growtogether.models

import kotlinx.serialization.Serializable
import java.util.UUID

// ---------------------------------------------------------------------------
// Enumerations
// ---------------------------------------------------------------------------

/** Tab destinations – mirrors AppTab in Swift */
enum class AppTab { HOME, LIBRARY, SESSION, INSIGHTS, SETTINGS }

/** Child interest tags – mirrors InterestTag */
enum class InterestTag(val label: String, val icon: String) {
    ANIMALS("Animals", "🐾"),
    MUSIC("Music", "🎵"),
    STORIES("Stories", "📖"),
    NUMBERS("Numbers", "🔢"),
    ART("Art", "🎨"),
    SCIENCE("Science", "🔬"),
    MOVEMENT("Movement", "🏃"),
    FEELINGS("Feelings", "❤️"),
    NATURE("Nature", "🌿")
}

/** Screen usage habit – mirrors ScreenHabit */
enum class ScreenHabit(val label: String, val detail: String) {
    LIGHT("Under 1 hour a day", "Light usage"),
    MODERATE("1–2 hours a day", "Moderate usage"),
    HEAVY("Over 2 hours a day", "Heavy usage")
}

/** Emotional / behavioral pattern – mirrors EmotionalPattern */
enum class EmotionalPattern(val label: String) {
    BOREDOM("Gets bored quickly"),
    HIGH_ENERGY("High energy"),
    FRUSTRATION("Gets frustrated easily"),
    CALM("Generally calm")
}

/** Contextual routine moment – mirrors RoutineMoment */
enum class RoutineMoment(
    val title: String,
    val summary: String,
    val icon: String
) {
    BUSY_HOME("Busy home", "You need safe, engaging content while things are hectic", "🏠"),
    BEDTIME("Bedtime wind-down", "Calm content to help transition to sleep", "🌙"),
    TRAVEL("On the go", "Content for car rides or waiting rooms", "✈️"),
    CALM_DOWN("Calm-down time", "Help regulate emotions after big feelings", "🌈")
}

/** Parent availability level – mirrors ParentSupportMode */
enum class ParentSupportMode(val title: String, val description: String, val icon: String) {
    FULL_CO_VIEWING(
        "Co-viewing",
        "You have time to watch and talk together",
        "👨‍👧"
    ),
    LIGHT_TOUCH(
        "Light-touch",
        "You are nearby, but need a quick plan",
        "👀"
    ),
    GUIDED_INDEPENDENT(
        "Guided independent",
        "You need safe structure and a clear stopping point",
        "🛡️"
    )
}

/** Developmental learning domain – mirrors DevelopmentalArea */
enum class DevelopmentalArea(val label: String, val icon: String) {
    LANGUAGE("Language", "💬"),
    EMOTION("Emotion", "❤️"),
    COUNTING("Counting", "🔢"),
    CALMING("Calming", "😌"),
    CREATIVITY("Creativity", "🎨"),
    MOVEMENT("Movement", "🏃"),
    SCIENCE("Science", "🔬")
}

/** Pacing of video content – mirrors VideoPace */
enum class VideoPace(val label: String) { SLOW("Slow"), STEADY("Steady"), LIVELY("Lively") }

/** Cognitive complexity of video – mirrors VideoComplexity */
enum class VideoComplexity(val label: String) { SIMPLE("Simple"), MODERATE("Moderate"), ADVANCED("Advanced") }

// ---------------------------------------------------------------------------
// Core data models
// ---------------------------------------------------------------------------

/**
 * Child profile collected during onboarding.
 * Mirrors ChildProfile in Swift (Codable → @Serializable).
 */
@Serializable
data class ChildProfile(
    val name: String,
    val age: Int,
    val interests: List<InterestTag>,
    val homeLanguage: String,
    val screenHabit: ScreenHabit,
    val emotionalPatterns: List<EmotionalPattern>,
    val commonMoments: List<RoutineMoment>
)

/**
 * A single video in the catalog.
 * Mirrors VideoResource in Swift.
 */
@Serializable
data class VideoResource(
    val id: String = UUID.randomUUID().toString(),
    val title: String,
    val summary: String,
    val sourceLabel: String,
    val durationMinutes: Int,
    val minAge: Int,
    val maxAge: Int,
    val developmentalArea: DevelopmentalArea,
    val focusTags: List<InterestTag>,
    val pace: VideoPace,
    val complexity: VideoComplexity,
    val isCalming: Boolean,
    val supportsIndependentViewing: Boolean,
    val defaultPrompt: String,
    val defaultFollowUp: String,
    val defaultTransitionCue: String
)

/**
 * Guidance attached to a recommendation.
 * Mirrors RecommendationSupport in Swift.
 */
data class RecommendationSupport(
    val reason: String,
    val coViewPrompt: String,
    val followUpActivity: String,
    val transitionCue: String,
    val safetyNote: String? = null
)

/**
 * A video recommendation with its scoring metadata and guidance.
 * Mirrors VideoRecommendationCard in Swift.
 */
data class VideoRecommendationCard(
    val video: VideoResource,
    val score: Int,
    val support: RecommendationSupport,
    val isAIGenerated: Boolean = false
)

/**
 * State of an in-progress viewing session.
 * Mirrors ActiveSession in Swift.
 */
data class ActiveSession(
    val id: String = UUID.randomUUID().toString(),
    val mode: ParentSupportMode,
    val moment: RoutineMoment,
    val availableChoices: List<VideoRecommendationCard>,
    val selectedRecommendation: VideoRecommendationCard? = null,
    val countdownSeconds: Int? = null,
    val transitionMessage: String = "",
    val startedAt: Long = System.currentTimeMillis()
)

/**
 * Historical record of a completed session.
 * Mirrors ViewingSession in Swift (Codable → @Serializable).
 */
@Serializable
data class ViewingSession(
    val id: String = UUID.randomUUID().toString(),
    val date: Long = System.currentTimeMillis(),
    val childName: String,
    val videoTitle: String,
    val developmentalArea: DevelopmentalArea,
    val durationMinutes: Int,
    val mode: ParentSupportMode,
    val moment: RoutineMoment,
    val endedSmoothly: Boolean,
    val followUpActivity: String,
    val usedAIGuidance: Boolean
)

/**
 * Data shown on the session-complete screen.
 * Mirrors CompletedSessionSummary in Swift.
 */
data class CompletedSessionSummary(
    val title: String,
    val followUpActivity: String,
    val coViewPrompt: String,
    val endedSmoothly: Boolean,
    val usedAIGuidance: Boolean,
    val finishedAt: Long = System.currentTimeMillis()
)

/**
 * Weekly analytics digest.
 * Mirrors WeeklyDigest in Swift.
 */
data class WeeklyDigest(
    val totalMinutes: Int,
    val sessionCount: Int,
    val smoothEndings: Int,
    val aiGuidedSessions: Int,
    val areaBreakdown: List<AreaProgress>
)

/**
 * Per-area session count for the weekly digest.
 * Mirrors AreaProgress in Swift.
 */
data class AreaProgress(
    val area: DevelopmentalArea,
    val count: Int
)
