//
//  TMDBAttributionView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct TMDBAttributionView: View {
    var body: some View {
        VStack(spacing: 8) {
            Link(destination: URL(string: "https://www.themoviedb.org")!) {
                VStack(spacing: 8) {
                    AsyncImage(url: URL(string: "https://thumb.wikimedia.org/wikipedia/commons/thumb/8/89/Tmdb.new.logo.svg/330px-Tmdb.new.logo.svg.png")) { phase in
                        if case .success(let image) = phase {
                            image.resizable().scaledToFit()
                                .frame(width: 82, height: 60)
                                .accessibilityHidden(true)
                        } else if case .empty = phase {
                            SkeletonBlock(width: 82, height: 60)
                                .shimmer()
                                .accessibilityHidden(true)
                        }
                    }
                    Text("The Movie Database (TMDB)")
                }
            }
            Text("This product uses the TMDB API but is not endorsed or certified by TMDB.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}
