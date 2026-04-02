import SwiftUI

struct ProgressView: View {
    @EnvironmentObject var vm: AppViewModel

    var body: some View {
        NavigationView {
            List {
                Section("This Week") {
                    LabeledContent("Total Screen Time", value: "\(vm.weeklyMinutes) min")
                    LabeledContent("Sessions Completed", value: "\(vm.sessions.count)")
                }

                Section("Developmental Areas Covered") {
                    ForEach(VideoRecommendation.DevelopmentalArea.allCases, id: \.self) { area in
                        let count = vm.sessions.compactMap { s in
                            s.videosWatched.compactMap { id in
                                vm.recommendations.first(where: { $0.id == id })
                            }.filter { $0.developmentalArea == area }.count
                        }.reduce(0, +)
                        HStack {
                            Text(area.rawValue)
                            Spacer()
                            Text("\(count) video\(count == 1 ? "" : "s")")
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Section("Recent Sessions") {
                    if vm.sessions.isEmpty {
                        Text("No sessions yet — start watching to see progress!")
                            .foregroundColor(.secondary).font(.caption)
                    } else {
                        ForEach(vm.sessions.reversed()) { session in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(session.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.subheadline.weight(.medium))
                                Text("\(session.parentMode.rawValue) · \(session.durationMinutes) min")
                                    .font(.caption).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Progress")
        }
    }
}

