import SwiftUI

struct InsightsView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 12) {
                        MetricCard(
                            title: "Sessions",
                            value: "\(store.weeklyDigest.sessionCount)",
                            detail: "Completed this week.",
                            systemImage: "play.square.stack.fill",
                            tint: .growPrimary
                        )

                        MetricCard(
                            title: "AI-guided",
                            value: "\(store.weeklyDigest.aiGuidedSessions)",
                            detail: "Used Apple Intelligence personalization.",
                            systemImage: "sparkles",
                            tint: .indigo
                        )
                    }

                    areaBreakdownCard
                    recentSessionsCard
                    impactCard
                }
                .padding(20)
            }
            .background(Color.growPaper.ignoresSafeArea())
            .navigationTitle("Insights")
        }
    }

    private var areaBreakdownCard: some View {
        let maxCount = max(store.weeklyDigest.areaBreakdown.map(\.count).max() ?? 0, 1)

        return VStack(alignment: .leading, spacing: 16) {
            Text("Developmental coverage")
                .font(.title3.bold())

            ForEach(store.weeklyDigest.areaBreakdown) { item in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(item.area.title)
                            .font(.headline)

                        Spacer()

                        Text("\(item.count)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    ProgressView(value: Double(item.count), total: Double(maxCount))
                        .tint(item.area.tint)
                }
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var recentSessionsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Recent sessions")
                .font(.title3.bold())

            if store.sessions.isEmpty {
                Text("Finish a guided session to start building a weekly pattern.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(store.sessions.prefix(5)), id: \.id) { session in
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(session.videoTitle)
                                .font(.headline)

                            Text("\(session.mode.title) • \(session.moment.title)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Text(session.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(session.durationMinutes) min")
                                .font(.headline)
                                .foregroundStyle(Color.growInk)

                            Text(session.endedSmoothly ? "Smooth end" : "Quick end")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(session.endedSmoothly ? Color.growPrimary : Color.orange)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var impactCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Why this matters")
                .font(.title3.bold())

            Text("Individual: stronger fit between the video, the child's age, and the moment.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Family: clearer stopping points and less guesswork for parents.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Community: a healthier model of child-safe design than open recommendation feeds.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
