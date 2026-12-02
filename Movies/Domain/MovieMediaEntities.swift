//
//  MovieMediaEntities.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct Video: Identifiable, Hashable, Sendable {
    let id: String
    let key: String
    let site: String
    let type: String
    let official: Bool
}

struct MovieImage: Identifiable, Hashable, Sendable {
    let path: String
    var id: String { path }
}
