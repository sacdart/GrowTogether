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
                    pairingCard
                    profileCard
                    createButton
                }
                .padding(20)
            }
            .background(Color.kidsPaper.ignoresSafeArea())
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
        .background(LinearGradient.kidsHero)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
    }

    private var pairingCard: some View {
        KidsPanel(
            title: "Grown-up helper",
            subtitle: "Optional"
        ) {
            VStack(alignment: .leading, spacing: 12) {
                Label("A pair code can be shown later.", systemImage: "link.badge.plus")
                Label("The child app works on its own right away.", systemImage: "figure.child")
                Label("A grown-up can help with setup and check-ins.", systemImage: "person.2.fill")
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Color.kidsInk)
        }
    }

    private var profileCard: some View {
        KidsPanel(
            title: "Your kid space",
            subtitle: "Use easy, concrete details."
        ) {
            VStack(alignment: .leading, spacing: 16) {
                TextField("Kid name", text: $name)
                    .textFieldStyle(.roundedBorder)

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
        .buttonStyle(.borderedProminent)
        .tint(.kidsCoral)
    }
}
