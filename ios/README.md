# GrowTogether

A parent-first iOS app for safer, calmer, and more meaningful video time for children ages 2 to 6.

## Overview

GrowTogether helps parents plan guided screen-time sessions before they start. Instead of letting a child scroll and autoplay, the app recommends a small set of age-matched videos based on the child's interests, developmental goals, and the family's routine moment. Every session ends with a planned transition cue so stopping is predictable and calm.

## Requirements

| Requirement | Version |
|---|---|
| iOS (iPhone / iPad) | 26.4 or later |
| macOS (Designed for iPad) | 26.3 or later |
| visionOS | 26.4 or later |
| Xcode | 26 or later |
| Swift | 6 or later |

### iOS 26 Features

Features that require iOS 26 are grouped under `GrowTogether/Services/iOS26/`:

| File | Feature | Requirement |
|---|---|---|
| `AppleIntelligenceService.swift` | On-device AI-powered session guidance via `FoundationModels` | iOS 26.0+ |

When Apple Intelligence is unavailable (device not eligible, not enabled, or model not ready), the app falls back automatically to its built-in rule-based recommendation engine. No features are gated — only the quality of the AI-generated copy changes.

## Project Structure

```
GrowTogether/
├── App/
│   └── AppStore.swift          # Observable app state and business logic
├── Data/
│   └── SampleCatalog.swift     # Curated local video catalog
├── Models/
│   └── GrowTogetherModels.swift # Domain types and value objects
├── Services/
│   ├── AppPersistence.swift    # UserDefaults-backed profile and session storage
│   ├── RecommendationEngine.swift # Rule-based video scoring and ranking
│   └── iOS26/
│       └── AppleIntelligenceService.swift  # Apple Intelligence (iOS 26+)
├── Style/
│   └── GrowTheme.swift         # Colors, gradients, and design tokens
├── Views/
│   ├── Shared/
│   │   └── GrowComponents.swift # Reusable UI components
│   ├── Onboarding/
│   │   └── OnboardingView.swift # Child profile setup
│   ├── Insights/
│   │   └── InsightsView.swift  # Weekly session digest
│   ├── Library/
│   │   └── LibraryView.swift   # Browsable video catalog
│   ├── ChildModeView.swift     # Child-facing demo launched from an active session
│   ├── ContentView.swift       # Root tab container
│   ├── HomeView.swift          # Main dashboard and guided picks
│   ├── SessionView.swift       # Active session and countdown
│   └── SettingsView.swift      # Profile, AI status, and safety info
├── Assets.xcassets/
└── GrowTogetherApp.swift       # App entry point
```

## Key Features

- **Child profile** — Name, age (2–6), home language, interests, emotional patterns, and typical routine moments.
- **Guided picks** — Up to three age-matched video recommendations per session, scored by the built-in engine and optionally personalized by Apple Intelligence.
- **Session modes** — Three parent availability levels: full co-viewing, light-touch support, and guided independent.
- **Routine moments** — Four contexts (busy at home, before bedtime, travel, need to calm down) each with tailored pacing and video selection rules.
- **Transition cues** — Every recommendation includes a calm, explicit stopping-point message so sessions end predictably.
- **Weekly insights** — Total guided minutes, smooth ending count, AI-guided session count, and a developmental area breakdown.
- **Privacy by design** — All data stays on device. No ads, no third-party analytics, no autoplay, no engagement-first design.

## Safety Principles

- Collect as little child data as possible.
- Avoid ads, third-party tracking, and engagement-first design.
- Explain recommendations in plain parent language — no diagnostic labels.
- Keep transitions explicit so every session has a clear stopping point.
- Never encourage more screen time.

## Getting Started

1. Open `GrowTogether.xcodeproj` in Xcode 26 or later.
2. Select an iOS 26 simulator or a connected device running iOS 26.4+.
3. Build and run (`⌘R`).
4. Complete the onboarding flow to create a child profile.
5. Choose a routine moment and parent support mode on the Home tab to receive guided picks.
