package com.growtogether.data

import com.growtogether.models.*

/**
 * Hard-coded video catalog.
 * Mirrors SampleCatalog.swift – 10 videos covering all developmental areas.
 */
object SampleCatalog {

    val videos: List<VideoResource> = listOf(

        VideoResource(
            id = "vid-001",
            title = "Animal Sounds Safari",
            summary = "Join a friendly guide on a safari where animals teach their sounds and names.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 5,
            minAge = 2, maxAge = 5,
            developmentalArea = DevelopmentalArea.LANGUAGE,
            focusTags = listOf(InterestTag.ANIMALS, InterestTag.NATURE, InterestTag.STORIES),
            pace = VideoPace.STEADY,
            complexity = VideoComplexity.SIMPLE,
            isCalming = false,
            supportsIndependentViewing = true,
            defaultPrompt = "Can you make the sound that animal makes?",
            defaultFollowUp = "Find a toy animal and practice sounds together.",
            defaultTransitionCue = "The animals are going to sleep now – let's say goodnight!"
        ),

        VideoResource(
            id = "vid-002",
            title = "Counting with Fireflies",
            summary = "Fireflies light up one by one, making counting magical and soothing.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 4,
            minAge = 2, maxAge = 6,
            developmentalArea = DevelopmentalArea.COUNTING,
            focusTags = listOf(InterestTag.NUMBERS, InterestTag.NATURE),
            pace = VideoPace.SLOW,
            complexity = VideoComplexity.SIMPLE,
            isCalming = true,
            supportsIndependentViewing = true,
            defaultPrompt = "How many fireflies did you count?",
            defaultFollowUp = "Count objects around the room together.",
            defaultTransitionCue = "The fireflies are flying home – time to rest."
        ),

        VideoResource(
            id = "vid-003",
            title = "Bedtime Breathing Cloud",
            summary = "A slow-paced cloud guides deep breathing to help little ones wind down.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 6,
            minAge = 2, maxAge = 6,
            developmentalArea = DevelopmentalArea.CALMING,
            focusTags = listOf(InterestTag.STORIES, InterestTag.FEELINGS),
            pace = VideoPace.SLOW,
            complexity = VideoComplexity.SIMPLE,
            isCalming = true,
            supportsIndependentViewing = true,
            defaultPrompt = "Can you breathe with the cloud? Breathe in… and out…",
            defaultFollowUp = "Practice belly breathing together before lights out.",
            defaultTransitionCue = "The cloud is drifting to sleep – you can too."
        ),

        VideoResource(
            id = "vid-004",
            title = "Feelings Mirror Game",
            summary = "Characters show and name different emotions, inviting children to mirror them.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 5,
            minAge = 2, maxAge = 5,
            developmentalArea = DevelopmentalArea.EMOTION,
            focusTags = listOf(InterestTag.FEELINGS, InterestTag.STORIES),
            pace = VideoPace.STEADY,
            complexity = VideoComplexity.MODERATE,
            isCalming = false,
            supportsIndependentViewing = false,
            defaultPrompt = "What face are they making? Can you copy it?",
            defaultFollowUp = "Draw a feelings chart together.",
            defaultTransitionCue = "We showed all our feelings – great job! Let's take a break."
        ),

        VideoResource(
            id = "vid-005",
            title = "Paint and Pattern Parade",
            summary = "Colorful characters create patterns and art, inspiring hands-on creativity.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 6,
            minAge = 3, maxAge = 6,
            developmentalArea = DevelopmentalArea.CREATIVITY,
            focusTags = listOf(InterestTag.ART, InterestTag.MUSIC),
            pace = VideoPace.LIVELY,
            complexity = VideoComplexity.MODERATE,
            isCalming = false,
            supportsIndependentViewing = true,
            defaultPrompt = "What pattern do you see? What would you draw?",
            defaultFollowUp = "Get out crayons and make your own pattern parade.",
            defaultTransitionCue = "The parade is finished – now it's your turn to create!"
        ),

        VideoResource(
            id = "vid-006",
            title = "Move Like Forest Friends",
            summary = "Animals in the forest invite kids to stretch, jump, and move along.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 5,
            minAge = 2, maxAge = 6,
            developmentalArea = DevelopmentalArea.MOVEMENT,
            focusTags = listOf(InterestTag.MOVEMENT, InterestTag.ANIMALS, InterestTag.NATURE),
            pace = VideoPace.LIVELY,
            complexity = VideoComplexity.SIMPLE,
            isCalming = false,
            supportsIndependentViewing = true,
            defaultPrompt = "Can you move like that animal?",
            defaultFollowUp = "Go outside and pretend to be forest animals.",
            defaultTransitionCue = "The forest friends are resting – let's rest too!"
        ),

        VideoResource(
            id = "vid-007",
            title = "Tiny Science Rainbows",
            summary = "Simple experiments show how rainbows form, sparking curiosity and wonder.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 7,
            minAge = 3, maxAge = 6,
            developmentalArea = DevelopmentalArea.SCIENCE,
            focusTags = listOf(InterestTag.SCIENCE, InterestTag.NATURE),
            pace = VideoPace.STEADY,
            complexity = VideoComplexity.MODERATE,
            isCalming = false,
            supportsIndependentViewing = false,
            defaultPrompt = "Why do you think the colors appeared?",
            defaultFollowUp = "Use a glass of water near a sunny window to make rainbows.",
            defaultTransitionCue = "The rainbow experiment is done – great science work today!"
        ),

        VideoResource(
            id = "vid-008",
            title = "Story Train to the Park",
            summary = "A cozy story about a train ride builds vocabulary and listening skills.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 5,
            minAge = 2, maxAge = 5,
            developmentalArea = DevelopmentalArea.LANGUAGE,
            focusTags = listOf(InterestTag.STORIES, InterestTag.MOVEMENT),
            pace = VideoPace.STEADY,
            complexity = VideoComplexity.SIMPLE,
            isCalming = false,
            supportsIndependentViewing = true,
            defaultPrompt = "Where do you think the train is going next?",
            defaultFollowUp = "Build a pretend train track with blocks or pillows.",
            defaultTransitionCue = "The train has reached its stop – all aboard for rest time!"
        ),

        VideoResource(
            id = "vid-009",
            title = "Music for Cleanup Time",
            summary = "An upbeat song makes tidying up feel like a fun, shared routine.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 3,
            minAge = 2, maxAge = 6,
            developmentalArea = DevelopmentalArea.CALMING,
            focusTags = listOf(InterestTag.MUSIC, InterestTag.MOVEMENT),
            pace = VideoPace.LIVELY,
            complexity = VideoComplexity.SIMPLE,
            isCalming = true,
            supportsIndependentViewing = true,
            defaultPrompt = "Can you sing along and pick up toys at the same time?",
            defaultFollowUp = "Make up your own cleanup song together.",
            defaultTransitionCue = "Everything's tidy – amazing team work! Screen off now."
        ),

        VideoResource(
            id = "vid-010",
            title = "Little Helper Garden Math",
            summary = "Planting seeds introduces counting, sorting, and early math in nature.",
            sourceLabel = "GrowTogether Originals",
            durationMinutes = 6,
            minAge = 3, maxAge = 6,
            developmentalArea = DevelopmentalArea.COUNTING,
            focusTags = listOf(InterestTag.NUMBERS, InterestTag.NATURE, InterestTag.SCIENCE),
            pace = VideoPace.STEADY,
            complexity = VideoComplexity.MODERATE,
            isCalming = false,
            supportsIndependentViewing = false,
            defaultPrompt = "How many seeds did they plant? Can you count with your fingers?",
            defaultFollowUp = "Plant bean seeds in a cup and count them together.",
            defaultTransitionCue = "The garden is planted – now we wait and watch it grow!"
        )
    )
}
