import SwiftUI

struct SessionView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let summary = store.completionSummary {
                        SessionCompletionCard(summary: summary)
                    } else if let session = store.currentSession {
                        ActiveSessionCard(session: session)
                    } else {
                        EmptySessionCard()
                    }
                }
                .padding(20)
            }
            .background(Color.growPaper.ignoresSafeArea())
            .navigationTitle("Session")
        }
    }
}

private struct EmptySessionCard: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(LinearGradient.growHero)
                .frame(height: 220)
                .overlay(
                    VStack(spacing: 14) {
                        Image(systemName: "play.rectangle.on.rectangle.fill")
                            .font(.system(size: 52, weight: .semibold))
                            .foregroundStyle(.white)

                        Text("Start a guided session")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        Text("Choose how available you are. The child will only see a small set of guided options, never an endless feed.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                )

            ForEach(ParentSupportMode.allCases) { mode in
                Button {
                    store.startSession(mode: mode)
                } label: {
                    HStack(spacing: 14) {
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

                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .background(Color.growCard)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct ActiveSessionCard: View {
    let session: ActiveSession
    @Environment(AppStore.self) private var store
    @State private var showChildMode = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 10) {
                Label(session.mode.title, systemImage: session.mode.systemImage)
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(session.mode.tint.opacity(0.14))
                    .foregroundStyle(session.mode.tint)
                    .clipShape(Capsule())

                Label(session.moment.title, systemImage: session.moment.systemImage)
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(session.moment.tint.opacity(0.16))
                    .foregroundStyle(Color.growInk)
                    .clipShape(Capsule())
            }

            if let recommendation = session.selectedRecommendation {
                playerCard(for: recommendation)
            } else {
                choiceCard
            }

            Button {
                showChildMode = true
            } label: {
                Label("Hand to child", systemImage: "figure.and.child.holdinghands")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.growPrimary)
        }
        .fullScreenCover(isPresented: $showChildMode) {
            ChildModeView(isPresented: $showChildMode)
        }
    }

    private var choiceCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pick one of three child-safe choices")
                .font(.title3.bold())

            Text("This keeps the interface simple and aligned with the blueprint: limited options, no autoplay, and a clear end point.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ForEach(session.availableChoices) { card in
                Button {
                    store.pickRecommendation(card)
                } label: {
                    HStack(spacing: 14) {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(card.video.developmentalArea.tint.opacity(0.16))
                            .frame(width: 68, height: 68)
                            .overlay(
                                Image(systemName: "play.fill")
                                    .font(.title2)
                                    .foregroundStyle(card.video.developmentalArea.tint)
                            )

                        VStack(alignment: .leading, spacing: 6) {
                            Text(card.video.title)
                                .font(.headline)
                                .foregroundStyle(Color.growInk)

                            Text(card.support.reason)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .background(Color.growCard)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .shadow(color: .black.opacity(0.05), radius: 12, y: 8)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func playerCard(for recommendation: VideoRecommendationCard) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [recommendation.video.developmentalArea.tint.opacity(0.9), .growSky],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .aspectRatio(16 / 9, contentMode: .fit)
                .overlay(
                    VStack(spacing: 12) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.white.opacity(0.92))

                        Text(recommendation.video.title)
                            .font(.title3.bold())
                            .foregroundStyle(.white)

                        Text("\(recommendation.video.sourceLabel) • \(recommendation.video.durationMinutes) min")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .padding()
                )

            Text(recommendation.support.reason)
                .font(.title3.bold())
                .foregroundStyle(Color.growInk)

            VStack(alignment: .leading, spacing: 10) {
                SupportBlock(title: "During the video", text: recommendation.support.coViewPrompt, icon: "bubble.left.and.bubble.right.fill", tint: .growPrimary)
                SupportBlock(title: "After the video", text: recommendation.support.followUpActivity, icon: "figure.play", tint: .orange)
            }

            if let countdownSeconds = session.countdownSeconds {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Last video")
                        .font(.headline)

                    Text(session.transitionMessage)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text("\(countdownSeconds)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.growPrimary)

                    ProgressView(value: Double(8 - countdownSeconds), total: 8)
                        .tint(.growPrimary)
                }
                .padding(18)
                .background(Color.growCard)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            } else {
                HStack(spacing: 12) {
                    Button("End after this video") {
                        store.beginEndingFlow()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.growPrimary)

                    Button("End now") {
                        store.finishSessionImmediately()
                    }
                    .buttonStyle(.bordered)
                }

                Button("Choose a different pick") {
                    store.reopenChoices()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

private struct SupportBlock: View {
    let title: String
    let text: String
    let icon: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.growInk)

                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(tint.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct SessionCompletionCard: View {
    let summary: CompletedSessionSummary
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(LinearGradient.growHero)
                .frame(height: 200)
                .overlay(
                    VStack(spacing: 10) {
                        Image(systemName: "star.circle.fill")
                            .font(.system(size: 54))
                            .foregroundStyle(.white)

                        Text("Session complete")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        Text(summary.title)
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.92))
                    }
                )

            SupportBlock(title: "Next real-world step", text: summary.followUpActivity, icon: "figure.and.child.holdinghands", tint: .orange)
            SupportBlock(title: "Conversation cue", text: summary.coViewPrompt, icon: "bubble.left.fill", tint: .growPrimary)

            if summary.usedAIGuidance {
                Label("Apple Intelligence personalized this support on device.", systemImage: "sparkles")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.growPrimary)
            }

            Text(summary.endedSmoothly ? "You ended with a planned transition cue." : "This session ended quickly. The next one can use the countdown flow for a softer landing.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Button("Back to Home") {
                    store.returnHomeAfterCompletion()
                }
                .buttonStyle(.borderedProminent)
                .tint(.growPrimary)

                Button("Start another session") {
                    store.startSession(mode: .lightTouch)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}
