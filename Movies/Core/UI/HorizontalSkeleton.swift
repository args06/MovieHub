//
//  HorizontalSkeleton.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct HorizontalSkeleton: View {
    let width: CGFloat
    let height: CGFloat
    var count = 4

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(0..<count, id: \.self) { _ in
                    VStack(alignment: .leading, spacing: 6) {
                        SkeletonBlock(width: width, height: height, cornerRadius: 10)
                        SkeletonBlock(width: width * 0.85, height: 12)
                        SkeletonBlock(width: width * 0.6, height: 10)
                    }
                }
            }
            .shimmer()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
