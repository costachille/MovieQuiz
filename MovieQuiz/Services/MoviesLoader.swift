//
//  MoviesLoader.swift
//  MovieQuiz
//
//  Created by Konstantin Popov on 17.12.2026.
//

import Foundation

protocol MoviesLoading {
    func loadMovies(handler: @escaping (Result<MostPopularMovies, Error>) -> Void)
}

struct MoviesLoader: MoviesLoading {
    
    // MARK: - NetworkClient
    
    private let networkClient = NetworkClient()
    
    // MARK: - URL
    
    private var top250MoviesUrl: URL {
        guard let url = URL(string: "https://tv-api.com/api/top-250-movies?apikey=juv0ohccyeycmvbwn4du") else {
            preconditionFailure("Unable to construct top250MoviesUrl")
        }
        
        return url
    }
    
    private var mostPopularMoviesUrl: URL {
        guard let url = URL(string: "https://tv-api.com/api/Most-Popular-Movies?apikey=juv0ohccyeycmvbwn4du") else {
            preconditionFailure("Unable to construct mostPopularMoviesUrl")
        }
        
        return url
    }
    
    // MARK: - Methods
    
    func loadMovies(handler: @escaping (Result<MostPopularMovies, Error>) -> Void) {
        fetchItems(from: top250MoviesUrl) { topResult in
            self.fetchItems(from: self.mostPopularMoviesUrl) { popularResult in
                var merged: [MostPopularMovie] = []
                var loadError: Error?
                
                for result in [topResult, popularResult] {
                    switch result {
                    case .success(let items):
                        merged += items
                    case .failure(let error):
                        loadError = loadError ?? error
                    }
                }
                
                var seen = Set<String>()
                merged = merged.filter { seen.insert($0.id ?? $0.title).inserted }
                
                if merged.isEmpty {
                    handler(.failure(loadError ?? NSError(
                        domain: "MoviesLoader",
                        code: 1,
                        userInfo: [NSLocalizedDescriptionKey: "Не удалось загрузить фильмы"]
                    )))
                } else {
                    handler(.success(MostPopularMovies(success: nil, errorMessage: nil, items: merged)))
                }
            }
        }
    }
    
    private func fetchItems(from url: URL, completion: @escaping (Result<[MostPopularMovie], Error>) -> Void) {
        networkClient.fetch(url: url) { result in
            switch result {
            case .success(let data):
                do {
                    let decoded = try JSONDecoder().decode(MostPopularMovies.self, from: data)
                    if let message = decoded.errorMessage, !message.isEmpty {
                        completion(.failure(NSError(
                            domain: "MoviesLoader",
                            code: 2,
                            userInfo: [NSLocalizedDescriptionKey: message]
                        )))
                        
                        return
                    }
                    
                    if decoded.success == false || decoded.items.isEmpty {
                        completion(.failure(NSError(
                            domain: "MoviesLoader",
                            code: 3,
                            userInfo: [NSLocalizedDescriptionKey: "Список фильмов пуст"]
                        )))
                        
                        return
                    }
                    
                    completion(.success(decoded.items.filter { $0.rating != nil && $0.imageURL != nil }))
                } catch {
                    completion(.failure(error))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
