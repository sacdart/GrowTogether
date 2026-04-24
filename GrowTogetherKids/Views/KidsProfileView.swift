import SwiftUI

struct KidsProfileView: View {
    @Environment(KidsAppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let profile = store.profile {
                        profileCard(profile)
                    }

                    KidsPanel(
                        title: "Demo pairing",
                        subtitle: "The child app is independent now, but the pairing path is already visible."
                    ) {
                        VStack(alignment: .leading, spacing: 12) {
                            if let profile = store.profile {
                                HStack {
                                    Text("Pair code")
                                        .font(.headline)

                                    Spacer()

                                    Text(profile.demoPairCode)
                                        .font(.title3.monospaced().weight(.bold))
                                        .foregroundStyle(Color.kidsCoral)
                                }

                                Text(profile.linkState.subtitle)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            Text("When a real parent-child link is added later, this code or account identity can be the bridge between both apps.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    KidsPanel(
                        title: "Actions",
                        subtitle: "Useful for resetting the demo."
                    ) {
                        Button(role: .destructive) {
                            store.resetDemo()
                        } label: {
                            Text("Reset child demo app")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(KidsOutlineButtonStyle(tint: .kidsCoral))
                    }
                }
                .padding(20)
            }
            .background(KidsPlayroomBackground())
            .navigationTitle("Profile")
        }
    }

    private func profileCard(_ profile: KidCompanionProfile) -> some View {
        KidsPanel(
            title: profile.name,
            subtitle: "Age \(profile.age)"
        ) {
            HStack(spacing: 16) {
                Image(systemName: profile.avatar.systemImage)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 72, height: 72)
                    .background(profile.avatar.tint)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.kidsOutline, lineWidth: 3)
                    )

                VStack(alignment: .leading, spacing: 6) {
                    Text("\(profile.avatar.title) buddy")
                        .font(.headline)
                        .foregroundStyle(Color.kidsInk)

                    Text(profile.linkState.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.kidsCoral)
                }
            }
        }
    }
}
