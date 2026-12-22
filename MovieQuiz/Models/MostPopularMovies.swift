//
//  MostPopularMovies.swift
//  MovieQuiz
//
//  Created by Konstantin Popov on 17.12.2026.
//

import Foundation

struct MostPopularMovies: Codable {
    let success: Bool?
    let errorMessage: String?
    let items: [MostPopularMovie]
}

struct MostPopularMovie: Codable {
    let id: String?
    let title: String
    let rating: Double?
    let imageURL: URL?
    
    var resizedImageURL: URL? {
        guard let imageURL else { return nil }
        
        let urlString = imageURL.absoluteString
        let imageUrlString = urlString.components(separatedBy: "._")[0] + "._V0_UX600_.jpg"
        
        return URL(string: imageUrlString) ?? imageURL
    }
    
    private enum CodingKeys: String, CodingKey {
        case id
        case title = "fullTitle"
        case rating = "imDbRating"
        case imageURL = "image"
    }
}
