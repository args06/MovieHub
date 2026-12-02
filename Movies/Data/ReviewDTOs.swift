//
//  ReviewDTOs.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct ReviewDTO: Decodable, Sendable {
    let id: String
    let author: String
    let content: String
    let createdAt: String?
    let authorDetails: AuthorDetailsDTO?
}

struct AuthorDetailsDTO: Decodable, Sendable { let rating: Double? }
