//
//  MediaCarousel.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MediaCarousel: View {
    let items: [MovieMedia]
    let trailer: TrailerPresenter?
    @State private var selectedIndex = 0

    var body: some View {
        VStack(spacing: 8) {
            if items.isEmpty {
                MediaImage(url: nil).frame(height: 250)
            } else {
                TabView(selection: $selectedIndex) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        Group {
                            if item.isTrailer, let trailer, selectedIndex == index {
                                TrailerPlayerView(presenter: trailer)
                            } else {
                                MediaImage(url: item.imageURL)
                            }
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 250)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                            Button {
                                selectedIndex = index
                            } label: {
                                MediaImage(url: item.thumbnailURL)
                                    .overlay {
                                        if item.isTrailer {
                                            Image(systemName: "play.circle.fill").foregroundStyle(.white)
                                        }
                                    }
                                    .frame(width: 60, height: 40)
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 6)
                                            .strokeBorder(selectedIndex == index ? Color.accentColor : .clear, lineWidth: 2)
                                    }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(item.isTrailer ? "Trailer" : "Image \(index + 1)")
                        }
                    }
                }
            }
        }
        .onChange(of: selectedIndex) { _, _ in trailer?.reset() }
        .onDisappear { trailer?.reset() }
    }
}
