//
//  MediaImage.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI
import UIKit

struct MediaImage: View {
    let url: URL?
    var placeholderSymbol = "film"
    @Environment(\.imageLoader) private var loader
    @State private var image: UIImage?
    @State private var completedURL: URL?

    var body: some View {
        GeometryReader { geometry in
            Group {
                if let image, completedURL == url {
                    Image(uiImage: image).resizable().scaledToFill()
                } else if let url, completedURL != url {
                    SkeletonBlock(height: geometry.size.height, cornerRadius: 0).shimmer()
                } else {
                    Rectangle().fill(.quaternary)
                        .overlay { Image(systemName: placeholderSymbol).foregroundStyle(.secondary) }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .task(id: url) {
            guard let url else {
                image = nil
                completedURL = nil
                return
            }
            guard completedURL != url || image == nil else { return }
            image = nil
            completedURL = nil
            do {
                let loaded = try await loader.image(for: url)
                try Task.checkCancellation()
                image = loaded
                completedURL = url
            } catch {
                guard !Task.isCancelled else { return }
                completedURL = url
            }
        }
    }
}
