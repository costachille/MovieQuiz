//
//  AlertModel.swift
//  MovieQuiz
//
//  Created by Konstantin Popov on 02.12.2026.
//

import Foundation

struct AlertModel {
    var title: String
    var message: String
    var buttonText: String
    
    var completion: () -> Void
}
