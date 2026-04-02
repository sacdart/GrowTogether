import SwiftUI

struct DiscoverView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var selectedArea: VideoRecommendation.DevelopmentalArea? = nil

    var filtered: [VideoRecommendation] {
        vm.recommendations.filter { v in
            let ageOk = v.ageRange.contains(vm.childProfile.age)
            if let area = selectedArea { return ageOk && v.developmentalArea == area }
            return ageOk
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        FilterChip(label: "All", isSelected: selectedArea == nil) {
                            selectedArea = nil
                        }
                        ForEach(VideoRecommendation.DevelopmentalArea.allCases, id: \.self) { area in
                            FilterChip(label: area.rawValue, isSelected: selectedArea == area) {
                                selectedArea = selectedArea == area ? nil : area
                            }
                        }
                    }.padding(.horizontal).padding(.vertical, 12)
                }
                .background(Color(.systemBackground))

                // Video List
                List(filtered) { video in
                    VideoListRow(video: video)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color(.systemGroupedBackground))
                }
                .listStyle(.plain)
                .background(Color(.systemGroupedBackground))
            }
            .navigationTitle("Discover")
        }
    }
}

struct FilterChip: View {
    let label: String; let isSelected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 14).padding(.vertical, 7)
                .background(isSelected ? Color.teal : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

struct VideoListRow: View {
    @EnvironmentObject var vm: AppViewModel
    let video: VideoRecommendation

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(areaColor(video.developmentalArea).opacity(0.18))
                    .frame(width: 60, height: 60)
                    .overlay(Image(systemName: areaIcon(video.developmentalArea))
                        .font(.title2).foregroundColor(areaColor(video.developmentalArea)))

                VStack(alignment: .leading, spacing: 4) {
                    Text(video.title).font(.headline)
                    Text(video.developmentalArea.rawValue)
                        .font(.caption).foregroundColor(.secondary)
                    HStack(spacing: 10) {
                        Label("\(video.durationMinutes) min", systemImage: "clock")
                        Label("Age \(video.minAge)–\(video.maxAge)", systemImage: "person.fill")
                    }
                    .font(.caption2).foregroundColor(.secondary)
                }
                Spacer()
                if video.isCalm {
                    Image(systemName: "moon.stars.fill")
                        .foregroundColor(.indigo).font(.caption)
                }
            }

            // Co-view prompt
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "bubble.left.fill").foregroundColor(.teal).font(.caption)
                Text(video.coViewPrompt).font(.caption).foregroundColor(.secondary)
            }
            .padding(10)
            .background(Color.teal.opacity(0.07))
            .cornerRadius(8)

            Button {
                vm.selectVideo(video)
                vm.activeTab = .session
            } label: {
                Text("Watch Now")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.teal)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    func areaIcon(_ a: VideoRecommendation.DevelopmentalArea) -> String {
        switch a {
        case .language:   return "text.bubble.fill"
        case .emotion:    return "heart.fill"
        case .counting:   return "number.circle.fill"
        case .calming:    return "moon.stars.fill"
        case .creativity: return "paintpalette.fill"
        }
    }
    func areaColor(_ a: VideoRecommendation.DevelopmentalArea) -> Color {
        switch a {
        case .language:   return .blue
        case .emotion:    return .pink
        case .counting:   return .orange
        case .calming:    return .indigo
        case .creativity: return .purple
        }
    }
}
