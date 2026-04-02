//
//  VideoCard.swift
//  GrowTogether
//
//  Created by Yuet shan Lo on 2/4/2026.
//


import SwiftUI

struct VideoCard: View {
    @EnvironmentObject var vm: AppViewModel
    let video: VideoRecommendation

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.teal.opacity(0.15))
                .frame(width: 160, height: 90)
                .overlay(
                    VStack(spacing: 4) {
                        Image(systemName: "play.fill")
                            .font(.title).foregroundColor(.teal)
                        if video.isCalm {
                            Image(systemName: "moon.stars.fill")
                                .font(.caption).foregroundColor(.indigo)
                        }
                    }
                )

            Text(video.title)
                .font(.caption.weight(.semibold))
                .lineLimit(2)
                .frame(width: 160, alignment: .leading)

            Text("\(video.durationMinutes) min")
                .font(.caption2).foregroundColor(.secondary)

            Button("Watch") {
                vm.selectVideo(video)
                vm.activeTab = .session
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 14).padding(.vertical, 6)
            .background(Color.teal)
            .foregroundColor(.white)
            .clipShape(Capsule())
        }
        .padding(12)
        .background(Color(uiColor: .systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 6, y: 3)
    }
}
