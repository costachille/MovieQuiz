//
//  StatisticServiceProtocol.swift
//  MovieQuiz
//
//  Created by Konstantin Popov on 05.12.2026.
//

import Foundation

protocol StatisticServiceProtocol {
    var totalAccuracy: Double { get }
    var gamesCount: Int { get }
    var bestGame: GameResult { get }
    
    func store(correct count: Int, total amount: Int)
}
