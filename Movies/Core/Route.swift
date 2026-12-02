//
//  Route.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

enum Route<Screen> {
    case back
    case backToRoot
    case screen(Screen)
}

extension Route: Equatable where Screen: Equatable {}
extension Route: Sendable where Screen: Sendable {}
