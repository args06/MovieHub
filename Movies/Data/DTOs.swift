//
//  DTOs.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct PagedDTO<T: Decodable & Sendable>: Decodable, Sendable {
    let page: Int
    let results: [T]
    let totalPages: Int
}
