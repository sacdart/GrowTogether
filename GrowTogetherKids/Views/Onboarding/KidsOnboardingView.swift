import SwiftUI

struct KidsOnboardingView: View {
    @Environment(KidsAppStore.self) private var store

    @State private var name = ""
    @State private var age = 6
    @State private var selectedAvatar: KidAvatar = .fox

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroCard
                    profileCard
                    createButton
                }
                .padding(20)
            }
            .background(KidsPlayroomBackground())
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Make your kid space")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Pick a name, an age, and one helper buddy.")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.94))

            Text("Then the child sees a simple home with short choices, clear endings, and stars.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.86))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background {
            ZStack {
                LinearGradient.kidsHero

                Circle()
                    .fill(Color.kidsCloud.opacity(0.18))
                    .frame(width: 120, height: 120)
                    .offset(x: -98, y: -44)

                KidsCloudPuff(tint: Color.kidsCloud.opacity(0.78))
                    .frame(width: 104, height: 50)
                    .offset(x: 118, y: 36)

                Image(systemName: "sparkles")
                    .font(.system(size: 28, weight: .black))
                    .foregroundStyle(Color.kidsCloud.opacity(0.84))
                    .offset(x: 118, y: -44)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(Color.kidsOutline, lineWidth: 3)
        }
    }

    private var profileCard: some View {
        KidsPanel(
            title: "Your kid space",
            subtitle: "Use easy, concrete details."
        ) {
            VStack(alignment: .leading, spacing: 16) {
                TextField("Kid name", text: $name)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Color.kidsCloud.opacity(0.86))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color.kidsOutline, lineWidth: 2)
                    )

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Age")
                            .font(.headline)

                        Spacer()

                        Text("\(age)")
                            .font(.headline)
                            .foregroundStyle(Color.kidsCoral)
                    }

                    Stepper("Adjust age", value: $age, in: 4...10)
                        .labelsHidden()
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color.kidsCloud.opacity(0.86))
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Color.kidsOutline, lineWidth: 2)
                        )
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Choose a buddy")
                        .font(.headline)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(KidAvatar.allCases) { avatar in
                            KidsSelectableCard(
                                title: avatar.title,
                                subtitle: avatar == .fox ? "Brave and bright" : avatar == .panda ? "Calm and kind" : avatar == .whale ? "Cool and steady" : "Bouncy and playful",
                                systemImage: avatar.systemImage,
                                tint: avatar.tint,
                                isSelected: selectedAvatar == avatar
                            ) {
                                selectedAvatar = avatar
                            }
                        }
                    }
                }
            }
        }
    }

    private var createButton: some View {
        Button {
            store.completeSetup(name: name, age: age, avatar: selectedAvatar)
        } label: {
            HStack {
                Image(systemName: "sparkles")
                Text("Start my kid space")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
        .buttonStyle(KidsStickerButtonStyle(tint: .kidsCoral))
    }
}
