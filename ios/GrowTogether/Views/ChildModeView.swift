import SwiftUI

// MARK: - Main Child Mode View

struct ChildModeView: View {
    @Environment(AppStore.self) private var store
    @Binding var isPresented: Bool

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.growPaper.ignoresSafeArea()

            Group {
                if let session = store.currentSession {
                    if let countdown = session.countdownSeconds {
                        ChildCountdownView(seconds: countdown, transitionMessage: session.transitionMessage)
                    } else if let recommendation = session.selectedRecommendation {
                        ChildWatchingView(recommendation: recommendation) {
                            store.beginEndingFlow()
                        }
                    } else {
                        ChildChoiceGridView(choices: session.availableChoices) { card in
                            store.pickRecommendation(card)
                        }
                    }
                } else {
                    ChildDoneView {
                        isPresented = false
                    }
                }
            }

            Button {
                isPresented = false
            } label: {
                Image(systemName: "lock.fill")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .padding()
        }
        .onChange(of: store.completionSummary) { _, newValue in
            if newValue != nil {
                isPresented = false
            }
        }
        .onChange(of: store.currentSession) { _, newSession in
            if newSession == nil && store.completionSummary == nil {
                isPresented = false
            }
        }
    }
}

// MARK: - Choice Grid

private struct ChildChoiceGridView: View {
    let choices: [VideoRecommendationCard]
    let onPick: (VideoRecommendationCard) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Text("What do you want to watch?")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.growInk)
                    .multilineTextAlignment(.center)
                    .padding(.top, 50)

                ForEach(choices) { card in
                    Button {
                        onPick(card)
                    } label: {
                        ChildVideoTile(card: card)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
}

// MARK: - Video Tile

private struct ChildVideoTile: View {
    let card: VideoRecommendationCard

    var body: some View {
        HStack(spacing: 18) {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(card.video.developmentalArea.tint.opacity(0.22))
                .frame(width: 90, height: 90)
                .overlay(
                    Image(systemName: iconName(for: card.video.developmentalArea))
                        .font(.system(size: 38, weight: .semibold))
                        .foregroundStyle(card.video.developmentalArea.tint)
                )

            VStack(alignment: .leading, spacing: 8) {
                Text(card.video.title)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.growInk)
                    .multilineTextAlignment(.leading)

                Label("\(card.video.durationMinutes) min", systemImage: "clock.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(card.video.developmentalArea.tint)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.title3.weight(.semibold))
                .foregroundStyle(card.video.developmentalArea.tint)
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: card.video.developmentalArea.tint.opacity(0.18), radius: 16, y: 8)
    }

    private func iconName(for area: DevelopmentalArea) -> String {
        switch area {
        case .language: "text.bubble.fill"
        case .emotion: "heart.text.square.fill"
        case .counting: "number.square.fill"
        case .calming: "moon.zzz.fill"
        case .creativity: "paintpalette.fill"
        case .movement: "figure.run.square.stack.fill"
        case .science: "testtube.2"
        }
    }
}

// MARK: - Watching View

private struct ChildWatchingView: View {
    let recommendation: VideoRecommendationCard
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [recommendation.video.developmentalArea.tint.opacity(0.8), .growSky],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .aspectRatio(16 / 9, contentMode: .fit)
                .overlay(
                    VStack(spacing: 14) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 72))
                            .foregroundStyle(.white.opacity(0.9))

                        Text(recommendation.video.title)
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        Text("\(recommendation.video.durationMinutes) minutes")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.88))
                    }
                )
                .padding(.horizontal, 20)

            Spacer()

            Button(action: onDone) {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                    Text("All done!")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
            }
            .buttonStyle(.borderedProminent)
            .tint(.growPrimary)
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
}

// MARK: - Countdown View

private struct ChildCountdownView: View {
    let seconds: Int
    let transitionMessage: String

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            Text("Almost time to stop!")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(Color.growInk)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            ZStack {
                Circle()
                    .stroke(Color.growPrimarySoft, lineWidth: 14)
                    .frame(width: 190, height: 190)

                Circle()
                    .trim(from: 0, to: CGFloat(seconds) / 8)
                    .stroke(Color.growPrimary, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .frame(width: 190, height: 190)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: seconds)

                Text("\(seconds)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.growPrimary)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.snappy, value: seconds)
            }

            Text(transitionMessage)
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()
        }
    }
}

// MARK: - Done View

private struct ChildDoneView: View {
    let onReturn: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "star.circle.fill")
                .font(.system(size: 90))
                .foregroundStyle(Color.growSun)
                .symbolEffect(.bounce)

            Text("Great watching!")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(Color.growInk)

            Text("Session complete.")
                .font(.title3)
                .foregroundStyle(.secondary)

            Spacer()

            Button(action: onReturn) {
                HStack(spacing: 10) {
                    Image(systemName: "arrow.left")
                    Text("Back to parent")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(.growPrimary)
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
}
