//
//  MediaDTOs.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct MovieImagesDTO: Decodable, Sendable { let backdrops: [MovieImageDTO] }
struct MovieImageDTO: Decodable, Sendable { let filePath: String }

struct VideosDTO: Decodable, Sendable { let results: [VideoDTO] }
struct VideoDTO: Decodable, Sendable {
    let id: String
    let key: String
    let site: String
    let type: String
    let official: Bool?
}
