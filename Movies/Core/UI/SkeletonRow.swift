//
//  SkeletonRow.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct SkeletonRow: View {
    let kind: SkeletonKind

    var body: some View {
        Group {
            switch kind {
            case .movies, .cast:
                HStack(spacing: 16) {
                    SkeletonBlock(width: kind == .cast ? 64 : 80, height: kind == .cast ? 85 : 80, cornerRadius: 8)
                    VStack(alignment: .leading, spacing: 8) {
                        SkeletonBlock(height: 18)
                        SkeletonBlock(width: 125)
                        if kind == .movies { SkeletonBlock(width: 55, height: 12) }
                    }
                    Spacer(minLength: 12)
                }
            case .genres:
                HStack {
                    SkeletonBlock(width: 140, height: 18)
                    Spacer()
                    SkeletonBlock(width: 12)
                }
            case .reviews:
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        SkeletonBlock(width: 118, height: 18)
                        Spacer()
                        SkeletonBlock(width: 48)
                    }
                    SkeletonBlock(width: 85, height: 12)
                    ForEach(0..<3, id: \.self) { _ in SkeletonBlock() }
                    SkeletonBlock(width: 160)
                }
            case .detail:
                EmptyView()
            }
        }
        .padding()
        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}
