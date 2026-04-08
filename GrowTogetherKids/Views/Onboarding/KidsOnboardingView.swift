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
            Text("Grow Together Kids")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("A playful child-side app that works on its own today and can pair with a parent account later.")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.94))

            Text("For this demo build, your child can jump straight in with a local profile, stars, routines, and rewards.")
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
            title: "Parent connection",
            subtitle: "Optional for the demo"
        ) {
            VStack(alignment: .leading, spacing: 12) {
                Label("A pair code will be created after setup.", systemImage: "link.badge.plus")
                Label("The parent app can display the same demo concept later.", systemImage: "person.2.fill")
                Label("Real account syncing is intentionally skipped in this build.", systemImage: "sparkles.rectangle.stack")
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Color.kidsInk)
        }
    }

    private var profileCard: some View {
        KidsPanel(
            title: "Make your kid space",
            subtitle: "Pick a name, age, and helper buddy."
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
                Text("Start My Demo App")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
        .buttonStyle(.borderedProminent)
        .tint(.kidsCoral)
    }
}
