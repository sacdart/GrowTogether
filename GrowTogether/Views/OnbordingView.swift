import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var page = 0
    @State private var name = ""
    @State private var age = 4
    @State private var interests: Set<String> = []
    @State private var language = "English"
    @State private var habit: ChildProfile.ScreenHabit = .moderate

    let allInterests = ["Animals","Music","Stories","Sports","Art","Science","Dance","Cooking"]

    var body: some View {
        ZStack {
            Color(.sRGB, white: 0.95, opacity: 1).ignoresSafeArea()
            VStack {
                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<4) { i in
                        Capsule()
                            .fill(i == page ? Color.teal : Color.gray.opacity(0.3))
                            .frame(width: i == page ? 28 : 8, height: 8)
                            .animation(.spring(), value: page)
                    }
                }
                .padding(.top, 56)

                Group {
                    switch page {
                    case 0:
                        VStack(spacing: 24) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 72))
                                .foregroundColor(.teal)
                                .padding(28)
                                .background(Color.teal.opacity(0.12))
                                .clipShape(Circle())
                            Text("Welcome to\nGrowGuide")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .multilineTextAlignment(.center)
                            Text("Turn screen time into\nmeaningful learning moments.")
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    case 1:
                        VStack(alignment: .leading, spacing: 20) {
                            Text("About your child")
                                .font(.title2.bold())
                            TextField("Child's name", text: $name)
                                .textFieldStyle(.roundedBorder)
                            Text("Age: \(age)")
                                .foregroundColor(.secondary)
                            Slider(value: Binding(get: { Double(age) }, set: { age = Int($0) }),
                                   in: 2...6, step: 1)
                                .tint(.teal)
                        }
                        .padding(.horizontal, 28)
                    case 2:
                        VStack(alignment: .leading, spacing: 16) {
                            Text("What does\nyour child love?")
                                .font(.title2.bold())
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(allInterests, id: \.self) { i in
                                    Button(i) {
                                        if interests.contains(i) { interests.remove(i) }
                                        else { interests.insert(i) }
                                    }
                                    .font(.subheadline)
                                    .padding(.vertical, 10)
                                    .frame(maxWidth: .infinity)
                                    .background(interests.contains(i) ? Color.teal : Color.white)
                                    .foregroundColor(interests.contains(i) ? .white : .primary)
                                    .cornerRadius(10)
                                    .overlay(RoundedRectangle(cornerRadius: 10)
                                        .stroke(interests.contains(i) ? Color.teal : Color.gray.opacity(0.3)))
                                }
                            }
                        }
                        .padding(.horizontal, 28)
                    default:
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Home & Habits")
                                .font(.title2.bold())
                            TextField("Home language", text: $language)
                                .textFieldStyle(.roundedBorder)
                            Text("Typical screen use:")
                                .foregroundColor(.secondary)
                            ForEach(ChildProfile.ScreenHabit.allCases, id: \.self) { h in
                                Button {
                                    habit = h
                                } label: {
                                    HStack {
                                        Image(systemName: habit == h ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(habit == h ? .teal : .gray)
                                        Text(h.rawValue).foregroundColor(.primary)
                                        Spacer()
                                    }
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(10)
                                }
                            }
                        }
                        .padding(.horizontal, 28)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                Spacer()

                HStack(spacing: 12) {
                    if page > 0 {
                        Button("Back") { withAnimation { page -= 1 } }
                            .buttonStyle(.bordered)
                    }
                    Button(page < 3 ? "Continue" : "Get Started 🎉") {
                        if page < 3 { withAnimation { page += 1 } }
                        else { finish() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.teal)
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }

    private func finish() {
        vm.childProfile = ChildProfile(
            name: name.isEmpty ? "My Child" : name,
            age: age,
            interests: Array(interests),
            homeLanguage: language,
            screenHabit: habit,
            emotionalPatterns: []
        )
        vm.completeOnboarding()
    }
}
