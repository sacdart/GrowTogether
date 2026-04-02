import SwiftUI

struct HomeView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showModeSheet = false

    var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default:      return "Good night"
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {

                    // Hero card
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(greeting)! 👋")
                            .font(.subheadline).foregroundColor(.white.opacity(0.85))
                        Text("Ready to watch with \(vm.childProfile.name)?")
                            .font(.title2.bold()).foregroundColor(.white)
                        Text("Age \(vm.childProfile.age) · \(vm.childProfile.homeLanguage)")
                            .font(.caption).foregroundColor(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(LinearGradient(colors: [.teal, .teal.opacity(0.65)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing))
                    .cornerRadius(20)
                    .padding(.horizontal)

                    // Stats
                    HStack(spacing: 12) {
                        StatCard(icon: "clock.fill",       value: "\(vm.weeklyMinutes)", label: "Min This Week", color: .orange)
                        StatCard(icon: "play.circle.fill", value: "\(vm.sessions.count)", label: "Sessions",     color: .teal)
                    }.padding(.horizontal)

                    // Start session CTA
                    Button { showModeSheet = true } label: {
                        HStack {
                            Image(systemName: "sparkles.tv.fill")
                                .font(.title2).foregroundColor(.teal)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Start a Session").font(.headline).foregroundColor(.primary)
                                Text("Choose how involved you'll be").font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.06), radius: 6, y: 3)
                        .padding(.horizontal)
                    }

                    // Today's picks
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Today's Picks for \(vm.childProfile.name)")
                            .font(.headline).padding(.horizontal)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(vm.filteredRecommendations.prefix(4)) { video in
                                    VideoCard(video: video)
                                }
                            }.padding(.horizontal)
                        }
                    }

                    // Developmental tip
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: "lightbulb.fill")
                            .font(.title2).foregroundColor(.orange)
                            .padding(10)
                            .background(Color.orange.opacity(0.12))
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Tip for Age \(vm.childProfile.age)")
                                .font(.subheadline.weight(.semibold))
                            Text(tipForAge(vm.childProfile.age))
                                .font(.caption).foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    .padding(.bottom, 16)
                }
                .padding(.top)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("GrowGuide")
        }
        .sheet(isPresented: $showModeSheet) {
            ParentModeSheet().environmentObject(vm)
                .presentationDetents([.medium])
        }
    }

    func tipForAge(_ age: Int) -> String {
        switch age {
        case 2...3: return "Short videos (3–5 min) work best. Use your voice or a simple icon to signal screen time is ending."
        case 4...5: return "Ask what their favourite part was after the video — this builds language and comprehension."
        default:    return "Encourage your child to predict what happens next. It builds narrative thinking and imagination."
        }
    }
}

struct StatCard: View {
    let icon: String; let value: String; let label: String; let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).foregroundColor(color).font(.title2)
            Text(value).font(.title.bold())
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

struct ParentModeSheet: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Text("How available are you?").font(.title2.bold()).padding(.top, 24)
            ForEach(ViewingSession.ParentMode.allCases, id: \.self) { mode in
                Button { vm.startSession(mode: mode); dismiss() } label: {
                    HStack(spacing: 14) {
                        Image(systemName: modeIcon(mode))
                            .font(.title2).foregroundColor(modeColor(mode))
                            .frame(width: 44, height: 44)
                            .background(modeColor(mode).opacity(0.12))
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(mode.rawValue).font(.headline).foregroundColor(.primary)
                            Text(modeDesc(mode)).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(14)
                    .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .background(Color(.systemGroupedBackground))
    }

    func modeIcon(_ m: ViewingSession.ParentMode) -> String {
        switch m { case .fullCoViewing: return "person.2.fill"; case .lightTouch: return "hand.point.right.fill"; case .guided: return "figure.stand" }
    }
    func modeColor(_ m: ViewingSession.ParentMode) -> Color {
        switch m { case .fullCoViewing: return .teal; case .lightTouch: return .orange; case .guided: return .purple }
    }
    func modeDesc(_ m: ViewingSession.ParentMode) -> String {
        switch m {
        case .fullCoViewing: return "Watch together with live prompts"
        case .lightTouch: return "Nearby but busy — one tip before & after"
        case .guided: return "Child watches safely with end warnings"
        }
    }
}
