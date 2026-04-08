# GrowTogether – Android App

This folder contains the Android port of the **GrowTogether** iOS app, translated from Swift/SwiftUI into Kotlin/Jetpack Compose.

---

## Overview

GrowTogether is a **parent-first media guidance app** for children aged 2–6. It provides age-appropriate, developmentally-guided video recommendations with built-in transition cues and no autoplay.

### Key principles
- Small, curated choices (no endless feeds)
- No autoplay
- Clear stopping points for every session
- Parent support guidance at every step

---

## Architecture

| Layer | iOS (Swift) | Android (Kotlin) |
|-------|-------------|------------------|
| State management | `AppStore` (`@Observable`) | `AppViewModel` (`StateFlow`) |
| Persistence | `UserDefaults` + JSON | `DataStore<Preferences>` + `kotlinx.serialization` |
| Recommendation scoring | `RecommendationEngine.swift` | `RecommendationEngine.kt` |
| Navigation | `TabView` + `NavigationStack` | `BottomNavigationBar` (Compose) |
| UI | SwiftUI Views | Jetpack Compose Composables |
| Async | `async`/`await` | Kotlin Coroutines |

---

## Project Structure

```
AndroidApp/
├── app/
│   ├── build.gradle.kts
│   └── src/main/
│       ├── AndroidManifest.xml
│       ├── java/com/growtogether/
│       │   ├── GrowTogetherApp.kt          # Application class
│       │   ├── MainActivity.kt             # Single activity host
│       │   ├── models/
│       │   │   └── Models.kt               # All data classes & enums
│       │   ├── data/
│       │   │   └── SampleCatalog.kt        # 10-video catalog
│       │   ├── services/
│       │   │   ├── RecommendationEngine.kt # Scoring algorithm
│       │   │   └── AppPersistence.kt       # DataStore persistence
│       │   ├── viewmodel/
│       │   │   └── AppViewModel.kt         # Central state (mirrors AppStore)
│       │   └── ui/
│       │       ├── theme/
│       │       │   └── GrowTheme.kt        # Material 3 + brand colors
│       │       ├── components/
│       │       │   └── GrowComponents.kt   # Reusable composables
│       │       ├── navigation/
│       │       │   └── AppNavigation.kt    # NavHost + BottomNav shell
│       │       └── screens/
│       │           ├── OnboardingScreen.kt
│       │           ├── HomeScreen.kt
│       │           ├── LibraryScreen.kt
│       │           ├── SessionScreen.kt
│       │           ├── InsightsScreen.kt
│       │           └── SettingsScreen.kt
│       └── res/
│           └── values/
│               ├── colors.xml
│               ├── strings.xml
│               └── themes.xml
├── build.gradle.kts
├── settings.gradle.kts
└── gradle/
    └── libs.versions.toml
```

---

## Screens

| Screen | iOS equivalent | Description |
|--------|----------------|-------------|
| `OnboardingScreen` | `OnboardingView` | Collect child profile (name, age, interests, habits) |
| `HomeScreen` | `HomeView` | Top-3 recommendations, moment & mode selector, coach tip |
| `LibraryScreen` | `LibraryView` | Full catalog with area filters |
| `SessionScreen` | `SessionView` | 5-state session flow (empty → choices → playing → countdown → complete) |
| `InsightsScreen` | `InsightsView` | Weekly digest, developmental coverage, session history |
| `SettingsScreen` | `SettingsView` | Profile summary, safety principles, data reset |

---

## Insights Design

The Insights screen (`InsightsScreen.kt`) provides a weekly digest of guided viewing activity. It mirrors the iOS `InsightsView` and is composed of four sections:

1. **Metric cards** — Three side-by-side cards at the top: *Sessions* (total guided sessions completed this week), *AI-guided* (sessions that used on-device ML personalization), and *Smooth ends* (sessions that closed with the planned transition cue). Each card shows an emoji icon, a large numeric value, and a short label. (On iOS, *Smooth endings* appears on the Home tab instead, so the iOS Insights screen shows only two metric cards.)

2. **Developmental coverage** — A labeled `LinearProgressIndicator` for each `DevelopmentalArea` (Language, Emotion, Counting, Calming, Creativity, Movement, Science). Each bar is scaled relative to the most-active area that week. The bar color and area icon come from `GrowColors.areaColor()` and `DevelopmentalArea.icon` respectively.

3. **Recent sessions** — An itemized list of the last five completed `ViewingSession` records. Each row shows the area icon, video title, parent support mode, routine moment, duration, ending quality (smooth or quick), and the session date.

4. **Why this matters** — A brief impact card that surfaces the research rationale: co-viewed media with clear stopping points and follow-up activities leads to better developmental outcomes than passive screen time.

All data is derived from the locally stored `sessions` `StateFlow` via `AppViewModel.weeklyDigest()`. No network requests are made on this screen.

---

## Session Flow

```
Start session (choose mode)
       ↓
3-choice picker (child sees only 3 options)
       ↓
Playing state (guidance prompts shown)
       ↓
"End after this video" → 8-second countdown
       ↓
Session complete (follow-up activity + cue shown)
```

---

## Getting Started

1. Open `AndroidApp/` in **Android Studio Hedgehog** or later.
2. Sync Gradle dependencies.
3. Run on an emulator or device with **API 26+** (Android 8.0).

### Requirements
- Android Studio Hedgehog (2023.1.1) or newer
- Kotlin 2.0
- Compose BOM 2024.06.00
- Min SDK: 26 (Android 8.0)
- Target SDK: 35

---

## Feature Parity

| Feature | iOS | Android |
|---------|-----|---------|
| Onboarding | ✅ | ✅ |
| Recommendation engine | ✅ | ✅ |
| Session management | ✅ | ✅ |
| 8-second countdown | ✅ | ✅ |
| Parent guidance prompts | ✅ | ✅ |
| Weekly analytics | ✅ | ✅ |
| Local persistence | ✅ | ✅ |
| Data reset | ✅ | ✅ |
| Apple/AI Intelligence | ✅ (iOS 26+) | 🔜 (on-device ML) |
