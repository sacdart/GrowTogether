//
//  GrowTogetherTests.swift
//  GrowTogetherTests
//
//  Created by Yuet shan Lo on 2/4/2026.
//

import Foundation
import Testing

@testable import GrowTogether

struct GrowTogetherTests {
    @Test func bedtimePrefersCalmerContent() async throws {
        let engine = RecommendationEngine()
        let profile = ChildProfile(
            name: "Mia",
            age: 4,
            interests: [.stories, .animals],
            homeLanguage: "English",
            screenHabit: .moderate,
            emotionalPatterns: [.highEnergy],
            commonMoments: [.bedtime]
        )

        let cards = engine.makeRecommendations(
            profile: profile,
            moment: .bedtime,
            catalog: SampleCatalog.videos,
            sessions: []
        )

        #expect(cards.first?.video.isCalming == true)
    }

    @Test func libraryRespectsAgeRange() async throws {
        let engine = RecommendationEngine()
        let profile = ChildProfile(
            name: "Noah",
            age: 2,
            interests: [.music],
            homeLanguage: "English",
            screenHabit: .light,
            emotionalPatterns: [.calm],
            commonMoments: [.busyHome]
        )

        let cards = engine.makeRecommendations(
            profile: profile,
            moment: .busyHome,
            catalog: SampleCatalog.videos,
            sessions: []
        )

        #expect(cards.allSatisfy { $0.video.ageRange.contains(2) })
    }
}
