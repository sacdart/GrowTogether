import SwiftUI

struct SessionView: View {
    @EnvironmentObject var vm: AppViewModel

    var body: some View {
        NavigationView {
            Group {
                if vm.sessionEnded {
                    SessionCompleteView()
                } else if let video = vm.currentVideo {
                    ActiveSessionView(video: video)
                } else if vm.currentSession != nil {
                    VideoPickerView()
                } else {
                    NoSessionView()
                }
            }
            .navigationTitle("Watch")
        }
    }
}

struct NoSessionView: View {
    @EnvironmentObject var vm: AppViewModel
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles.tv")
                .font(.system(size: 64)).foregroundColor(.teal.opacity(0.6))
            Text("No session yet").font(.title2.bold())
            Text("Go to Home to start a session.").foregroundColor(.secondary)
            Button("Go to Home") { vm.activeTab = .home }
                .buttonStyle(.borderedProminent).tint(.teal)
        }
    }
}

struct VideoPickerView: View {
    @EnvironmentObject var vm: AppViewModel
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Choose a video for \(vm.childProfile.name)")
                    .font(.headline).padding(.horizontal)

                // Parent mode badge
                HStack {
                    Image(systemName: "info.circle")
                    Text("Mode: \(vm.parentMode.rawValue)")
                }
                .font(.caption).foregroundColor(.secondary)
                .padding(.horizontal)

                ForEach(vm.filteredRecommendations) { video in
                    Button { vm.selectVideo(video) } label: {
                        HStack(spacing: 14) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.teal.opacity(0.15))
                                .frame(width: 56, height: 56)
                                .overlay(Image(systemName: "play.fill").foregroundColor(.teal))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(video.title).font(.headline).foregroundColor(.primary)
                                Text(video.developmentalArea.rawValue)
                                    .font(.caption).foregroundColor(.secondary)
                                Text("\(video.durationMinutes) min · Age \(video.minAge)–\(video.maxAge)")
                                    .font(.caption2).foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(14)
                        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                        .padding(.horizontal)
                    }
                }
            }.padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
    }
}

struct ActiveSessionView: View {
    @EnvironmentObject var vm: AppViewModel
    let video: VideoRecommendation

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                // Video placeholder player
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.black)
                        .aspectRatio(16/9, contentMode: .fit)
                    VStack(spacing: 8) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 56)).foregroundColor(.white.opacity(0.8))
                        Text(video.title)
                            .font(.caption).foregroundColor(.white.opacity(0.6))
                    }
                }
                .padding(.horizontal)

                // Co-view prompt (shown based on mode)
                if vm.parentMode != .guided {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .foregroundColor(.teal).font(.title3)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("💬 Co-View Prompt")
                                .font(.subheadline.weight(.semibold))
                            Text(video.coViewPrompt)
                                .font(.body).foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color.teal.opacity(0.08))
                    .cornerRadius(14)
                    .padding(.horizontal)
                }

                // End warning
                if vm.showingEndWarning {
                    EndWarningView(video: video)
                }

                // Countdown
                if vm.isCountingDown {
                    CountdownView(seconds: vm.countdownSeconds)
                }

                // Controls
                if !vm.isCountingDown && !vm.showingEndWarning {
                    VStack(spacing: 12) {
                        Button {
                            vm.triggerEndWarning()
                        } label: {
                            Label("End After This Video", systemImage: "moon.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange)
                                .foregroundColor(.white)
                                .cornerRadius(14)
                        }

                        Button {
                            vm.endSession()
                        } label: {
                            Label("End Session Now", systemImage: "xmark.circle")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.systemGray5))
                                .foregroundColor(.primary)
                                .cornerRadius(14)
                        }
                    }.padding(.horizontal)
                }
            }.padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
    }
}

struct EndWarningView: View {
    @EnvironmentObject var vm: AppViewModel
    let video: VideoRecommendation

    var ageBasedMessage: String {
        if vm.childProfile.age <= 3 {
            return "🌙 Last one, then bath time!"
        } else {
            return "This is your last video. After this, let's choose a game or a book! 📚"
        }
    }

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "moon.zzz.fill")
                .font(.system(size: 44)).foregroundColor(.indigo)
            Text("Almost done!")
                .font(.title3.bold())
            Text(ageBasedMessage)
                .font(.body).foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("Start Countdown (\(vm.countdownSeconds)s)") {
                vm.beginCountdown()
            }
            .buttonStyle(.borderedProminent).tint(.indigo)
        }
        .padding(20)
        .background(Color.indigo.opacity(0.08))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct CountdownView: View {
    let seconds: Int
    var body: some View {
        VStack(spacing: 12) {
            Text("\(seconds)")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .foregroundColor(.teal)
                .contentTransition(.numericText())
            Text("Screen time ending…").foregroundColor(.secondary)
            ProgressView(value: Double(10 - seconds), total: 10)
                .tint(.teal)
                .padding(.horizontal, 40)
        }
        .padding(24)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 8)
        .padding(.horizontal)
    }
}

struct SessionCompleteView: View {
    @EnvironmentObject var vm: AppViewModel

    var lastVideo: VideoRecommendation? {
        guard let id = vm.sessions.last?.videosWatched.last else { return nil }
        return vm.recommendations.first { $0.id == id }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "star.fill")
                    .font(.system(size: 64)).foregroundColor(.yellow)
                    .padding(20).background(Color.yellow.opacity(0.12)).clipShape(Circle())

                Text("Great session! 🎉")
                    .font(.title.bold())

                if let video = lastVideo {
                    VStack(spacing: 14) {
                        Text("Follow-Up Activity")
                            .font(.headline)
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "figure.play").foregroundColor(.orange).font(.title3)
                            Text(video.followUpActivity)
                                .font(.body).foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color.orange.opacity(0.08))
                        .cornerRadius(12)
                    }.padding(.horizontal)
                }

                Button("Start New Session") {
                    vm.sessionEnded = false
                    vm.activeTab = .home
                }
                .buttonStyle(.borderedProminent).tint(.teal)
            }.padding(.vertical, 40)
        }
    }
}
