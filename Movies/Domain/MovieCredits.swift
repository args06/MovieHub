//
//  MovieCredits.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct MoviePerson: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let profilePath: String?
}

struct MovieCastMember: Identifiable, Hashable, Sendable {
    let person: MoviePerson
    let character: String
    let order: Int

    var id: Int { person.id }
}

struct MovieCredits: Sendable {
    let directors: [MoviePerson]
    let cast: [MovieCastMember]

    var isEmpty: Bool { directors.isEmpty && cast.isEmpty }
}
