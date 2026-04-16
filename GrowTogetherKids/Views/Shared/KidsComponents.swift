import SwiftUI

struct KidsPanel<Content: View>: View {
    let title: String
    var subtitle: String?
    @ViewBuilder let content: Content

    init(
        title: String,
        subtitle: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(Color.kidsInk)

                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            content
        }
        .padding(18)
        .background(Color.kidsShell)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 14, y: 10)
    }
}

struct KidsMetricBubble: View {
    let value: String
    let title: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: systemImage)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)

            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(Color.kidsInk)

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.kidsInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(tint.opacity(0.14))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct KidsSelectableCard: View {
    let title: String
    var subtitle: String?
    let systemImage: String
    let tint: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: systemImage)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(isSelected ? .white : tint)
                    .frame(width: 42, height: 42)
                    .background((isSelected ? Color.white.opacity(0.22) : tint.opacity(0.14)))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(isSelected ? .white : Color.kidsInk)

                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(isSelected ? .white.opacity(0.88) : .secondary)
                    }
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? .white : tint)
            }
            .padding(14)
            .background(isSelected ? tint : Color.kidsShell)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(tint.opacity(isSelected ? 0 : 0.25), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct KidsPrimaryChoiceCard: View {
    let title: String
    let subtitle: String
    let detail: String
    let systemImage: String
    let tint: Color
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(tint.opacity(0.16))
                .frame(height: 132)
                .overlay(
                    VStack(spacing: 12) {
                        Image(systemName: systemImage)
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(tint)

                        Text(title)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.kidsInk)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 12)
                )

            Text(subtitle)
                .font(.headline)
                .foregroundStyle(Color.kidsInk)
                .lineLimit(2)

            Text(detail)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            Button(action: action) {
                Text(actionTitle)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(tint)
        }
        .padding(18)
        .background(Color.kidsShell)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 14, y: 10)
    }
}

struct KidsScreenTimeStoryCard: View {
    let stage: KidScreenTimeStage
    let nowText: String
    let nextText: String
    let laterText: String
    let helperButtonTitle: String?
    let helperButtonTint: Color
    let helperDone: Bool
    let advanceAction: () -> Void
    let helperAction: (() -> Void)?

    private var tint: Color {
        stage.theme.tint
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Image(systemName: stage.systemImage)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(tint)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(stage.headline)
                        .font(.title3.bold())
                        .foregroundStyle(Color.kidsInk)

                    Text(stage.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 10) {
                ForEach(Array(KidScreenTimeStage.allCases.enumerated()), id: \.offset) { index, _ in
                    RoundedRectangle(cornerRadius: 999, style: .continuous)
                        .fill(index <= stageIndex ? tint : Color.secondary.opacity(0.15))
                        .frame(height: 10)
                }
            }

            VStack(spacing: 12) {
                KidsStoryStepRow(label: "Now", text: nowText, tint: tint)
                KidsStoryStepRow(label: "Next", text: nextText, tint: tint.opacity(0.8))
                KidsStoryStepRow(label: "Later", text: laterText, tint: tint.opacity(0.6))
            }

            Button(action: advanceAction) {
                Text(stage.actionTitle)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(tint)

            if let helperAction, let helperButtonTitle {
                Button(action: helperAction) {
                    HStack {
                        Image(systemName: helperDone ? "checkmark.circle.fill" : "sparkles")
                        Text(helperDone ? "Helper job done" : helperButtonTitle)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(helperButtonTint)
                .disabled(helperDone)
            }
        }
        .padding(18)
        .background(Color.kidsShell)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 14, y: 10)
    }

    private var stageIndex: Int {
        KidScreenTimeStage.allCases.firstIndex(of: stage) ?? 0
    }
}

private struct KidsStoryStepRow: View {
    let label: String
    let text: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(label)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(tint)
                .frame(width: 52, alignment: .leading)

            Text(text)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.kidsInk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(tint.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

struct KidsProgressStrip: View {
    let progress: Double
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.secondary.opacity(0.12))

                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(tint)
                    .frame(width: proxy.size.width * progress)
            }
        }
        .frame(height: 12)
    }
}
