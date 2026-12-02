//
//  CreditsDTOs.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct MovieCreditsDTO: Decodable, Sendable {
    let cast: [CastCreditDTO]
    let crew: [CrewCreditDTO]
}

struct CastCreditDTO: Decodable, Sendable {
    let id: Int
    let name: String
    let profilePath: String?
    let character: String?
    let order: Int?
}

struct CrewCreditDTO: Decodable, Sendable {
    let id: Int
    let name: String
    let profilePath: String?
    let job: String
}
