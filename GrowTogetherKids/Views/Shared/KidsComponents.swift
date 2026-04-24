import SwiftUI

struct KidsPlayroomBackground: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient.kidsBackdrop

                Circle()
                    .fill(Color.kidsCloud.opacity(0.74))
                    .frame(width: proxy.size.width * 0.58, height: proxy.size.width * 0.58)
                    .offset(x: -proxy.size.width * 0.28, y: -proxy.size.height * 0.30)

                Circle()
                    .fill(Color.kidsSun.opacity(0.22))
                    .frame(width: 180, height: 180)
                    .offset(x: proxy.size.width * 0.34, y: -proxy.size.height * 0.24)

                RoundedRectangle(cornerRadius: 80, style: .continuous)
                    .fill(Color.kidsMint.opacity(0.18))
                    .frame(width: proxy.size.width * 0.72, height: 132)
                    .rotationEffect(.degrees(-10))
                    .offset(x: proxy.size.width * 0.22, y: proxy.size.height * 0.34)

                RoundedRectangle(cornerRadius: 80, style: .continuous)
                    .fill(Color.kidsPlum.opacity(0.14))
                    .frame(width: proxy.size.width * 0.64, height: 110)
                    .rotationEffect(.degrees(12))
                    .offset(x: -proxy.size.width * 0.24, y: proxy.size.height * 0.39)

                KidsCloudPuff(tint: Color.kidsCloud.opacity(0.78))
                    .frame(width: 142, height: 74)
                    .offset(x: proxy.size.width * 0.28, y: -proxy.size.height * 0.29)

                KidsCloudPuff(tint: Color.kidsCloud.opacity(0.72))
                    .frame(width: 118, height: 62)
                    .offset(x: -proxy.size.width * 0.18, y: -proxy.size.height * 0.18)

                Image(systemName: "sparkles")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(Color.kidsSun.opacity(0.8))
                    .offset(x: proxy.size.width * 0.18, y: -proxy.size.height * 0.10)

                Image(systemName: "star.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.kidsCoral.opacity(0.42))
                    .offset(x: -proxy.size.width * 0.30, y: proxy.size.height * 0.06)
            }
        }
        .ignoresSafeArea()
    }
}

struct KidsCloudPuff: View {
    let tint: Color

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 40, style: .continuous)
                .fill(tint)
                .frame(height: 26)
                .offset(y: 10)

            HStack(spacing: -18) {
                Circle()
                    .fill(tint)
                    .frame(width: 38, height: 38)

                Circle()
                    .fill(tint)
                    .frame(width: 54, height: 54)

                Circle()
                    .fill(tint)
                    .frame(width: 40, height: 40)
            }
        }
    }
}

struct KidsStickerButtonStyle: ButtonStyle {
    let tint: Color
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .black, design: .rounded))
            .foregroundStyle(foreground)
            .padding(.vertical, 12)
            .padding(.horizontal, 18)
            .background {
                ZStack {
                    Capsule()
                        .fill(Color.kidsOutline.opacity(0.24))
                        .offset(y: configuration.isPressed ? 2 : 6)

                    Capsule()
                        .fill(tint)
                }
            }
            .overlay {
                Capsule()
                    .stroke(Color.kidsOutline, lineWidth: 3)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .offset(y: configuration.isPressed ? 2 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

struct KidsOutlineButtonStyle: ButtonStyle {
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .bold, design: .rounded))
            .foregroundStyle(tint)
            .padding(.vertical, 11)
            .padding(.horizontal, 18)
            .background {
                ZStack {
                    Capsule()
                        .fill(tint.opacity(0.18))
                        .offset(y: configuration.isPressed ? 2 : 6)

                    Capsule()
                        .fill(Color.kidsShell)
                }
            }
            .overlay {
                Capsule()
                    .stroke(Color.kidsOutline, lineWidth: 3)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .offset(y: configuration.isPressed ? 2 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

private struct KidsStickerCardModifier: ViewModifier {
    let fill: Color
    let accent: Color

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: 30, style: .continuous)

        content
            .padding(18)
            .background {
                ZStack {
                    shape
                        .fill(accent.opacity(0.24))
                        .offset(y: 8)

                    shape
                        .fill(fill)
                }
            }
            .overlay {
                shape
                    .stroke(Color.kidsOutline, lineWidth: 3)
            }
            .overlay(alignment: .topTrailing) {
                KidsCornerSparkles(accent: accent)
                    .padding(12)
            }
    }
}

private struct KidsCornerSparkles: View {
    let accent: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "sparkles")
                .font(.system(size: 15, weight: .bold))

            Circle()
                .fill(accent)
                .frame(width: 8, height: 8)
        }
        .foregroundStyle(accent)
    }
}

private extension View {
    func kidsStickerCard(fill: Color = .kidsShell, accent: Color = .kidsSun) -> some View {
        modifier(KidsStickerCardModifier(fill: fill, accent: accent))
    }
}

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
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(Color.kidsInk)

                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.kidsInk.opacity(0.72))
                }
            }

            content
        }
        .kidsStickerCard(fill: Color.kidsShell, accent: .kidsSun)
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
                .font(.title2.weight(.black))
                .foregroundStyle(tint)
                .frame(width: 48, height: 48)
                .background(Color.kidsCloud.opacity(0.92))
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.kidsOutline, lineWidth: 2))

            Text(value)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(Color.kidsInk)

            Text(title)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Color.kidsInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .kidsStickerCard(fill: tint.opacity(0.20), accent: tint)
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
        let shape = RoundedRectangle(cornerRadius: 26, style: .continuous)

        Button(action: action) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: systemImage)
                    .font(.title3.weight(.black))
                    .foregroundStyle(isSelected ? .white : tint)
                    .frame(width: 46, height: 46)
                    .background(isSelected ? Color.white.opacity(0.22) : Color.kidsCloud.opacity(0.92))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.kidsOutline, lineWidth: 2))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(isSelected ? .white : Color.kidsInk)

                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(isSelected ? .white.opacity(0.88) : Color.kidsInk.opacity(0.68))
                    }
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(isSelected ? .white : tint)
            }
            .padding(14)
            .background {
                ZStack {
                    shape
                        .fill((isSelected ? tint.opacity(0.34) : tint.opacity(0.20)))
                        .offset(y: 7)

                    shape
                        .fill(isSelected ? tint : Color.kidsShell)
                }
            }
            .overlay {
                shape
                    .stroke(Color.kidsOutline, lineWidth: 3)
            }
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
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [tint.opacity(0.88), tint.opacity(0.34), .white],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 138)
                .overlay(alignment: .topTrailing) {
                    Circle()
                        .fill(Color.kidsCloud.opacity(0.34))
                        .frame(width: 74, height: 74)
                        .offset(x: 14, y: -18)
                }
                .overlay(alignment: .bottomLeading) {
                    KidsCloudPuff(tint: Color.kidsCloud.opacity(0.76))
                        .frame(width: 92, height: 44)
                        .offset(x: 8, y: 10)
                }
                .overlay(
                    VStack(spacing: 10) {
                        Image(systemName: systemImage)
                            .font(.system(size: 38, weight: .black))
                            .foregroundStyle(Color.kidsInk)

                        Text(title)
                            .font(.system(size: 25, weight: .black, design: .rounded))
                            .foregroundStyle(Color.kidsInk)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 16)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.kidsOutline, lineWidth: 3)
                }

            Text(subtitle)
                .font(.system(size: 19, weight: .black, design: .rounded))
                .foregroundStyle(Color.kidsInk)
                .lineLimit(2)

            Text(detail)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(Color.kidsInk.opacity(0.70))

            Button(action: action) {
                Text(actionTitle)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(KidsStickerButtonStyle(tint: tint))
        }
        .kidsStickerCard(fill: Color.kidsShell, accent: tint)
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
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(.white)
                    .frame(width: 58, height: 58)
                    .background(tint)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.kidsOutline, lineWidth: 3))

                VStack(alignment: .leading, spacing: 4) {
                    Text(stage.headline)
                        .font(.system(size: 23, weight: .black, design: .rounded))
                        .foregroundStyle(Color.kidsInk)

                    Text(stage.summary)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.kidsInk.opacity(0.72))
                }
            }

            HStack(spacing: 10) {
                ForEach(Array(KidScreenTimeStage.allCases.enumerated()), id: \.offset) { index, _ in
                    Capsule()
                        .fill(index <= stageIndex ? tint : Color.kidsCloud.opacity(0.70))
                        .overlay {
                            Capsule()
                                .stroke(Color.kidsOutline, lineWidth: 2)
                        }
                        .frame(height: 12)
                }
            }

            VStack(spacing: 12) {
                KidsStoryStepRow(label: "Now", text: nowText, tint: tint)
                KidsStoryStepRow(label: "Next", text: nextText, tint: tint.opacity(0.82))
                KidsStoryStepRow(label: "Later", text: laterText, tint: tint.opacity(0.64))
            }

            Button(action: advanceAction) {
                Text(stage.actionTitle)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(KidsStickerButtonStyle(tint: tint))

            if let helperAction, let helperButtonTitle {
                Button(action: helperAction) {
                    HStack {
                        Image(systemName: helperDone ? "checkmark.circle.fill" : "sparkles")
                        Text(helperDone ? "Helper job done" : helperButtonTitle)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(KidsOutlineButtonStyle(tint: helperButtonTint))
                .disabled(helperDone)
            }
        }
        .kidsStickerCard(fill: Color.kidsShell, accent: tint)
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
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 58, height: 30)
                .background(tint)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.kidsOutline, lineWidth: 2))

            Text(text)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Color.kidsInk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.kidsCloud.opacity(0.84))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.kidsOutline, lineWidth: 2)
                )
        }
    }
}

struct KidsProgressStrip: View {
    let progress: Double
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.kidsCloud.opacity(0.84))
                    .overlay(Capsule().stroke(Color.kidsOutline, lineWidth: 2))

                Capsule()
                    .fill(tint)
                    .overlay(Capsule().stroke(Color.kidsOutline, lineWidth: 2))
                    .frame(width: proxy.size.width * progress)
            }
        }
        .frame(height: 16)
    }
}
