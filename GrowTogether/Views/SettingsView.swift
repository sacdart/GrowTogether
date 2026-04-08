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

    private func demoPairCode(for profile: ChildProfile) -> String {
        let letters = profile.name.uppercased().filter(\.isLetter)
        let prefix = String(letters.prefix(4)).padding(toLength: 4, withPad: "STAR", startingAt: 0)
        let suffix = String(format: "%02d", max(3, min(profile.name.count * 7, 88)))
        return "\(prefix)-\(suffix)"
    }
}
