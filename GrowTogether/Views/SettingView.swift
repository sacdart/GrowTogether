import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var name: String = ""
    @State private var age: Int = 4
    @State private var editMode = false

    var body: some View {
        NavigationView {
            Form {
                Section("Child Profile") {
                    if editMode {
                        TextField("Name", text: $name)
                        Stepper("Age: \(age)", value: $age, in: 2...6)
                    } else {
                        LabeledContent("Name", value: vm.childProfile.name)
                        LabeledContent("Age", value: "\(vm.childProfile.age) years")
                        LabeledContent("Home Language", value: vm.childProfile.homeLanguage)
                        LabeledContent("Screen Habit", value: vm.childProfile.screenHabit.rawValue)
                    }
                    Button(editMode ? "Save Changes" : "Edit Profile") {
                        if editMode {
                            vm.childProfile.name = name
                            vm.childProfile.age = age
                        } else {
                            name = vm.childProfile.name
                            age = vm.childProfile.age
                        }
                        editMode.toggle()
                    }
                }

                Section("Interests") {
                    ForEach(vm.childProfile.interests, id: \.self) { i in
                        Text(i)
                    }
                }

                Section("About GrowGuide") {
                    LabeledContent("Version", value: "1.0.0")
                    LabeledContent("Based on", value: "Developmental Psychology")
                    Link("Privacy Policy", destination: URL(string: "https://example.com")!)
                }

                Section {
                    Button(role: .destructive) {
                        vm.isOnboarded = false
                    } label: {
                        Label("Reset & Re-onboard", systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
