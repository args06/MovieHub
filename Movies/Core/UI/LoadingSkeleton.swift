//
//  LoadingSkeleton.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

enum SkeletonKind {
    case movies, genres, reviews, cast, detail
}

struct LoadingSkeleton: View {
    let kind: SkeletonKind

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if kind == .detail {
                    detail
                } else {
                    ForEach(0..<6, id: \.self) { _ in
                        SkeletonRow(kind: kind)
                    }
                }
            }
            .padding()
            .shimmer()
        }
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading content")
    }

    private var detail: some View {
        VStack(alignment: .leading, spacing: 16) {
            SkeletonBlock(height: 250, cornerRadius: 12)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<5, id: \.self) { _ in
                        SkeletonBlock(width: 60, height: 40)
                    }
                }
            }
            HStack {
                SkeletonBlock(height: 26)
                SkeletonBlock(width: 58, height: 20)
            }
            SkeletonBlock(width: 170)
            SkeletonBlock(width: 130)
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { _ in
                    SkeletonBlock(width: 72, height: 28, cornerRadius: 14)
                }
            }
            SkeletonBlock(width: 75, height: 19)
            ForEach(0..<4, id: \.self) { _ in SkeletonBlock() }
        }
    }
}
