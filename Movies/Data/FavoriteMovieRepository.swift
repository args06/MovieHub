//
//  FavoriteMovieRepository.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation
import SwiftData

@MainActor
protocol FavoriteMovieRepository: AnyObject {
    func movies() throws -> [Movie]
    func contains(id: Int) throws -> Bool
    func save(_ movie: Movie) throws
    func remove(id: Int) throws
}

@MainActor
final class SwiftDataFavoriteMovieRepository: FavoriteMovieRepository {
    private let container: Result<ModelContainer, Error>

    init(container: Result<ModelContainer, Error>) {
        self.container = container
    }

    private func context() throws -> ModelContext {
        try container.get().mainContext
    }

    private func record(id: Int, context: ModelContext) throws -> FavoriteMovieRecord? {
        var descriptor = FetchDescriptor<FavoriteMovieRecord>(
            predicate: #Predicate<FavoriteMovieRecord> { record in record.movieID == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func movies() throws -> [Movie] {
        let context = try context()
        let descriptor = FetchDescriptor<FavoriteMovieRecord>(
            sortBy: [SortDescriptor(\.savedAt, order: .reverse)])
        return try context.fetch(descriptor).map(\.movie)
    }

    func contains(id: Int) throws -> Bool {
        try record(id: id, context: context()) != nil
    }

    func save(_ movie: Movie) throws {
        let context = try context()
        guard try record(id: movie.id, context: context) == nil else { return }
        context.insert(FavoriteMovieRecord(movie: movie))
        try commit(context)
    }

    func remove(id: Int) throws {
        let context = try context()
        guard let record = try record(id: id, context: context) else { return }
        context.delete(record)
        try commit(context)
    }

    private func commit(_ context: ModelContext) throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
