//
//  MoviesApp.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

@main @MainActor
struct MoviesApp: App {
    @Inject private var imageLoader: ImageLoader

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.imageLoader, imageLoader)
        }
    }
}
