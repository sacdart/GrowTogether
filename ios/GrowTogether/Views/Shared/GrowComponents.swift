import SwiftUI

struct ChoicePill: View {
    let title: String
    var systemImage: String?
    let isSelected: Bool
    var tint: Color = .growPrimary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }

                Text(title)
                    .lineLimit(1)
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(isSelected ? tint : .white)
            .foregroundStyle(isSelected ? .white : .growInk)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? tint : Color.growPrimarySoft, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let detail: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: systemImage)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)

            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(Color.growInk)

            Text(title)
                .font(.headline)
                .foregroundStyle(Color.growInk)

            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 12, y: 8)
    }
}

struct RecommendationTile: View {
    let card: VideoRecommendationCard
    let actionTitle: String
    let action: () -> Void
    var secondaryActionTitle: String?
    var secondaryAction: (() -> Void)?
    var showFollowUp: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(card.video.developmentalArea.tint.opacity(0.18))
                    .frame(width: 72, height: 72)
                    .overlay(
                        Image(systemName: iconName(for: card.video.developmentalArea))
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundStyle(card.video.developmentalArea.tint)
                    )

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(card.video.title)
                            .font(.headline)
                            .foregroundStyle(Color.growInk)

                        if card.isAIGenerated {
                            Label("AI", systemImage: "sparkles")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.growPrimarySoft)
                                .clipShape(Capsule())
                        }
                    }

                    Text(card.video.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)

                    HStack(spacing: 8) {
                        badge(text: card.video.developmentalArea.title, tint: card.video.developmentalArea.tint)
                        badge(text: "\(card.video.durationMinutes) min", tint: .growSun)
                        if card.video.isCalming {
                            badge(text: "Calmer", tint: .indigo)
                        }
                    }
                }
            }

            Text(card.support.reason)
                .font(.subheadline)
                .foregroundStyle(Color.growInk)

            SupportLine(icon: "bubble.left.and.bubble.right.fill", title: "Co-view", text: card.support.coViewPrompt, tint: .growPrimary)

            if showFollowUp {
                SupportLine(icon: "figure.play", title: "After screen", text: card.support.followUpActivity, tint: .orange)
            }

            if let safetyNote = card.support.safetyNote {
                SupportLine(icon: "shield.lefthalf.filled", title: "Heads up", text: safetyNote, tint: .indigo)
            }

            HStack(spacing: 12) {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .tint(.growPrimary)

                if let secondaryActionTitle, let secondaryAction {
                    Button(secondaryActionTitle, action: secondaryAction)
                        .buttonStyle(.bordered)
                }
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 14, y: 10)
    }

    private func badge(text: String, tint: Color) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(tint.opacity(0.14))
            .foregroundStyle(tint)
            .clipShape(Capsule())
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

private struct SupportLine: View {
    let icon: String
    let title: String
    let text: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)

                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(Color.growInk)
            }
        }
    }
}
