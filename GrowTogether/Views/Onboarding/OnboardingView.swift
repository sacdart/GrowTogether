import SwiftUI

struct OnboardingView: View {
    @Environment(AppStore.self) private var store

    @State private var name = ""
    @State private var age = 4
    @State private var homeLanguage = "English"
    @State private var selectedInterests: Set<InterestTag> = [.animals, .stories]
    @State private var selectedPatterns: Set<EmotionalPattern> = [.calm]
    @State private var selectedMoments: Set<RoutineMoment> = [.busyHome, .bedtime]
    @State private var screenHabit: ScreenHabit = .moderate

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroCard
                    profileCard
                    interestCard
                    momentsCard
                    habitCard
                    createButton
                }
                .padding(20)
            }
            .background(Color.growPaper.ignoresSafeArea())
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Grow Together")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("A parent-first iOS experience for safer, calmer, more meaningful video time for ages 2 to 6.")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.92))

            Text("We use your child's age, interests, family routines, and emotional patterns to build a guided plan before any session starts.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(LinearGradient.growHero)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Profile")
                .font(.title3.bold())

            TextField("Child's name", text: $name)
                .textFieldStyle(.roundedBorder)

            TextField("Home language", text: $homeLanguage)
                .textFieldStyle(.roundedBorder)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Age")
                        .font(.headline)

                    Spacer()

                    Text("\(age)")
                        .font(.headline)
                        .foregroundStyle(Color.growPrimary)
                }

                Stepper("Adjust age", value: $age, in: 2...6)
                    .labelsHidden()
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var interestCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What does your child love right now?")
                .font(.title3.bold())

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(InterestTag.allCases) { interest in
                    ChoicePill(
                        title: interest.title,
                        isSelected: selectedInterests.contains(interest)
                    ) {
                        toggle(interest, in: &selectedInterests)
                    }
                }
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var momentsCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("When do screens usually happen?")
                .font(.title3.bold())

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(RoutineMoment.allCases) { moment in
                    ChoicePill(
                        title: moment.title,
                        systemImage: moment.systemImage,
                        isSelected: selectedMoments.contains(moment),
                        tint: moment.tint
                    ) {
                        toggle(moment, in: &selectedMoments)
                    }
                }
            }

            Text("Emotional patterns")
                .font(.headline)

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(EmotionalPattern.allCases) { pattern in
                    ChoicePill(
                        title: pattern.title,
                        isSelected: selectedPatterns.contains(pattern),
                        tint: .growBerry
                    ) {
                        toggle(pattern, in: &selectedPatterns)
                    }
                }
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var habitCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Typical screen habit")
                .font(.title3.bold())

            ForEach(ScreenHabit.allCases) { habit in
                let isSelected = screenHabit == habit

                Button {
                    screenHabit = habit
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(habit.title)
                                .font(.headline)
                                .foregroundStyle(Color.growInk)

                            Text(habit == .light ? "Best for quick top-ups." : habit == .moderate ? "Balanced routine with room for guided support." : "Helpful to keep transitions extra predictable.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isSelected ? Color.growPrimary : Color.secondary)
                            .font(.title3)
                    }
                    .padding(16)
                    .background(isSelected ? Color.growPrimarySoft : Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var createButton: some View {
        Button {
            store.completeOnboarding(
                name: name,
                age: age,
                homeLanguage: homeLanguage,
                interests: selectedInterests,
                emotionalPatterns: selectedPatterns,
                screenHabit: screenHabit,
                commonMoments: selectedMoments
            )
        } label: {
            HStack {
                Image(systemName: "sparkles")
                Text("Create Guided Plan")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
        .buttonStyle(.borderedProminent)
        .tint(.growPrimary)
    }

    private func toggle<T: Hashable>(_ value: T, in set: inout Set<T>) {
        if set.contains(value) {
            set.remove(value)
        } else {
            set.insert(value)
        }
    }
}
