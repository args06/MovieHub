//
//  AppRouter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Observation


enum MovieScreen: Hashable, Sendable {
    case genres
    case favorites
    case profile
    case movies(genre: Genre)
    case detail(movieID: Int)
    case reviews(movieID: Int)
    case cast(movieID: Int)
    case trailer(videoKey: String)
}

typealias MovieRoute = Route<MovieScreen>

@MainActor
protocol Routing: AnyObject {
    func navigate(_ route: MovieRoute)
}

@MainActor @Observable
final class AppRouter: Routing {
    var path: [MovieScreen] = []

    func navigate(_ route: MovieRoute) {
        switch route {
        case .back:
            if !path.isEmpty { path.removeLast() }
        case .backToRoot:
            path.removeAll()
        case .screen(let screen):
            guard path.last != screen else { return }
            path.append(screen)
        }
    }
}
