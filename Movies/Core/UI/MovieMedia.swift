//
//  MovieMedia.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

enum MovieMedia: Hashable {
    case trailer(String)
    case backdrop(String)
    case poster(String)
}

extension MovieMedia {
    var imageURL: URL? {
        switch self {
        case .trailer(let key):
            return URL(string: "https://i.ytimg.com/vi/\(key)/hqdefault.jpg")
        case .backdrop(let path): return ImageURL.backdrop(path)
        case .poster(let path): return ImageURL.poster(path)
        }
    }

    var thumbnailURL: URL? {
        switch self {
        case .backdrop(let path): return ImageURL.backdrop(path, size: "w300")
        case .poster(let path): return ImageURL.poster(path, size: "w185")
        case .trailer: return imageURL
        }
    }

    var isTrailer: Bool {
        if case .trailer = self { return true }
        return false
    }
}
