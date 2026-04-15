import SwiftUI

struct SettingsView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let profile = store.profile {
                        profileCard(profile)
                    }

                    lastVideoCueCard
                    companionCard
                    aiCard
                    safetyCard
                    actionsCard
                }
                .padding(20)
            }
            .background(Color.growPaper.ignoresSafeArea())
            .navigationTitle("Settings")
        }
    }

    private func profileCard(_ profile: ChildProfile) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Child profile")
                .font(.title3.bold())

            Text("\(profile.name), age \(profile.age)")
                .font(.headline)
                .foregroundStyle(Color.growInk)

            Text("Home language: \(profile.homeLanguage)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Interests: \(profile.interests.map(\.title).joined(separator: ", "))")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Common moments: \(profile.commonMoments.map(\.title).joined(separator: ", "))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var lastVideoCueCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Last video cue")
                .font(.title3.bold())

            Text("Show a clear ending cue on the final video. You can keep the built-in age-aware copy, write your own cue by age band, and choose how it sounds.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                if let profile = store.profile {
                    Text("Preview for \(profile.name), age \(profile.age)")
                        .font(.headline)
                        .foregroundStyle(Color.growInk)

                    Text("Current age band: \(LastVideoCueAgeBand.forAge(profile.age).title)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Cue preview")
                        .font(.headline)
                        .foregroundStyle(Color.growInk)
                }

                Text(store.lastVideoCuePreviewText)
                    .font(.body)
                    .foregroundStyle(Color.growInk)
            }
            .padding(16)
            .background(Color.growPaper)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text("Playback")
                    .font(.headline)

                Picker("Playback", selection: playbackModeBinding) {
                    ForEach(LastVideoCueAudioMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.menu)

                Text(store.lastVideoCueSettings.audioMode.summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if store.lastVideoCueSettings.audioMode != .textOnly {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Voice style")
                        .font(.headline)

                    Picker("Voice style", selection: voiceStyleBinding) {
                        ForEach(LastVideoCueVoiceStyle.allCases) { style in
                            Text(style.title).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(store.lastVideoCueSettings.voiceStyle.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            if store.lastVideoCueSettings.audioMode == .parentRecording || store.hasParentRecordedCue || store.isRecordingLastVideoCue {
                parentRecordingControls
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Age-based cue text")
                    .font(.headline)

                Text("Leave a field blank to keep the app's default cue for that age band.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                ForEach(LastVideoCueAgeBand.allCases) { band in
                    LastVideoCuePromptEditor(
                        band: band,
                        text: promptBinding(for: band)
                    )
                }
            }

            if let notice = store.lastVideoCueNotice {
                Text(notice)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if store.lastVideoCueSettings.audioMode != .textOnly, !store.isRecordingLastVideoCue {
                Button("Play cue preview") {
                    store.previewLastVideoCue()
                }
                .buttonStyle(.borderedProminent)
                .tint(.growPrimary)
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var aiCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Machine learning")
                .font(.title3.bold())

            Text(store.aiAvailability.message)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("The current build uses a curated local catalog plus Apple's Foundation Models framework for recommendation explanation and session guidance when the system model is available.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var companionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Child companion app")
                .font(.title3.bold())

            Text("The demo now includes a separate child-side app experience. It can run on its own today and later pair with the parent app through an account or code-based flow.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let profile = store.profile {
                Text("Suggested demo pair code: \(demoPairCode(for: profile))")
                    .font(.headline)
                    .foregroundStyle(Color.growPrimary)

                Text("This build does not enforce syncing yet, so both apps still work independently.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var safetyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Safety principles")
                .font(.title3.bold())

            ForEach([
                "Collect as little child data as possible.",
                "Avoid ads, third-party tracking, and engagement-first design.",
                "Explain recommendations in simple parent language.",
                "Do not label children in diagnostic ways.",
                "Keep transitions explicit so every session has a clear stopping point."
            ], id: \.self) { item in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundStyle(Color.growPrimary)

                    Text(item)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var actionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Actions")
                .font(.title3.bold())

            Button("Refresh guided picks") {
                Task {
                    await store.refreshRecommendations()
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.growPrimary)

            Button(role: .destructive) {
                store.resetAllData()
            } label: {
                Text("Reset profile and start over")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var parentRecordingControls: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Parent recording")
                .font(.headline)

            if store.hasParentRecordedCue {
                Text("A saved parent cue is ready to play during the countdown.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("Record your own spoken cue or gentle sound for the last video flow.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if store.lastVideoCueSettings.audioMode == .parentRecording, !store.hasParentRecordedCue {
                Text("If no recording is saved yet, the app will fall back to the spoken cue.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                if store.isRecordingLastVideoCue {
                    Button("Stop recording") {
                        store.stopLastVideoCueRecording()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                } else {
                    Button(store.hasParentRecordedCue ? "Replace recording" : "Record cue") {
                        Task {
                            await store.startLastVideoCueRecording()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.growPrimary)
                }

                if store.hasParentRecordedCue, !store.isRecordingLastVideoCue {
                    Button("Delete recording", role: .destructive) {
                        store.deleteLastVideoCueRecording()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(16)
        .background(Color.growPaper)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var playbackModeBinding: Binding<LastVideoCueAudioMode> {
        Binding(
            get: { store.lastVideoCueSettings.audioMode },
            set: { store.lastVideoCueSettings.audioMode = $0 }
        )
    }

    private var voiceStyleBinding: Binding<LastVideoCueVoiceStyle> {
        Binding(
            get: { store.lastVideoCueSettings.voiceStyle },
            set: { store.lastVideoCueSettings.voiceStyle = $0 }
        )
    }

    private func promptBinding(for band: LastVideoCueAgeBand) -> Binding<String> {
        Binding(
            get: { store.lastVideoCueSettings.storedPrompt(for: band) },
            set: { store.updateLastVideoCuePrompt($0, for: band) }
        )
    }

    private func demoPairCode(for profile: ChildProfile) -> String {
        let letters = profile.name.uppercased().filter(\.isLetter)
        let prefix = String(letters.prefix(4)).padding(toLength: 4, withPad: "STAR", startingAt: 0)
        let suffix = String(format: "%02d", max(3, min(profile.name.count * 7, 88)))
        return "\(prefix)-\(suffix)"
    }
}

private struct LastVideoCuePromptEditor: View {
    let band: LastVideoCueAgeBand
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(band.title)
                .font(.headline)

            Text(band.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            TextField("Leave blank to use the built-in cue.", text: $text, axis: .vertical)
                .lineLimit(2...5)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.growPaper)
                )

            Text("Example: \(band.examplePrompt)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
