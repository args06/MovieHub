//
//  Review.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct Review: Identifiable, Hashable, Sendable {
    let id: String
    let author: String
    let content: String
    let rating: Double?
    let createdAt: Date?
}
