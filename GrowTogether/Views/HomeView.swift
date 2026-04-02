import SwiftUI

struct HomeView: View {
    @Environment(AppStore.self) private var store
    @State private var selectedMode: ParentSupportMode = .lightTouch

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroCard

                    HStack(spacing: 12) {
                        MetricCard(
                            title: "Minutes this week",
                            value: "\(store.weeklyDigest.totalMinutes)",
                            detail: "Guided use, not passive autoplay.",
                            systemImage: "clock.fill",
                            tint: .growSun
                        )

                        MetricCard(
                            title: "Smooth endings",
                            value: "\(store.weeklyDigest.smoothEndings)",
                            detail: "Sessions that ended with a clear transition.",
                            systemImage: "checkmark.circle.fill",
                            tint: .growPrimary
                        )
                    }

                    momentSection
                    intelligenceCard
                    modeSection
                    recommendationsSection
                    coachCard
                }
                .padding(20)
            }
            .background(Color.growPaper.ignoresSafeArea())
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task {
                            await store.refreshRecommendations()
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .refreshable {
                await store.refreshRecommendations()
            }
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(greeting)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.88))

            Text(store.homeHeadline)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            if let profile = store.profile {
                Text("\(profile.name), age \(profile.age) • \(store.selectedMoment.title)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.92))

                Text("Small guided choices, no autoplay, and a planned transition out of every session.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.84))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(LinearGradient.growHero)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var momentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's context")
                .font(.title3.bold())

            Text(store.selectedMoment.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                ForEach(store.displayedMoments) { moment in
                    ChoicePill(
                        title: moment.title,
                        systemImage: moment.systemImage,
                        isSelected: store.selectedMoment == moment,
                        tint: moment.tint
                    ) {
                        store.selectMoment(moment)
                    }
                }
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var intelligenceCard: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: store.aiAvailability.isAvailable ? "sparkles.rectangle.stack.fill" : "shield.lefthalf.filled")
                .font(.title2)
                .foregroundStyle(store.aiAvailability.isAvailable ? Color.growPrimary : Color.indigo)

            VStack(alignment: .leading, spacing: 6) {
                Text(store.aiAvailability.isAvailable ? "Apple Intelligence is active" : "Built-in guidance fallback")
                    .font(.headline)
                    .foregroundStyle(Color.growInk)

                Text(store.aiAvailability.message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var modeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How available are you right now?")
                .font(.title3.bold())

            ForEach(ParentSupportMode.allCases) { mode in
                Button {
                    selectedMode = mode
                } label: {
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: mode.systemImage)
                            .font(.title3)
                            .foregroundStyle(mode.tint)
                            .frame(width: 42, height: 42)
                            .background(mode.tint.opacity(0.14))
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 4) {
                            Text(mode.title)
                                .font(.headline)
                                .foregroundStyle(Color.growInk)

                            Text(mode.shortDescription)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Image(systemName: selectedMode == mode ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(selectedMode == mode ? mode.tint : .secondary)
                            .font(.title3)
                    }
                    .padding(16)
                    .background(selectedMode == mode ? mode.tint.opacity(0.12) : Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Guided picks")
                    .font(.title3.bold())

                if store.isRefreshingRecommendations {
                    ProgressView()
                        .controlSize(.small)
                }
            }

            if store.topRecommendations.isEmpty {
                Text("We are preparing the first set of child-safe recommendations.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(store.topRecommendations) { card in
                    RecommendationTile(
                        card: card,
                        actionTitle: "Start with this pick",
                        action: {
                            store.startSession(mode: selectedMode, recommendation: card)
                        },
                        secondaryActionTitle: "Browse library",
                        secondaryAction: {
                            store.activeTab = .library
                        }
                    )
                }
            }
        }
    }

    private var coachCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Parent coaching tip")
                .font(.headline)

            Text(store.coachTip)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let lastUpdatedAt = store.lastUpdatedAt {
                Text("Updated \(lastUpdatedAt.formatted(date: .omitted, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: "Good morning"
        case 12..<17: "Good afternoon"
        case 17..<22: "Good evening"
        default: "Good night"
        }
    }
}
