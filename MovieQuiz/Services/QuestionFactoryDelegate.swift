//
//  QuestionFactoryDelegate.swift
//  MovieQuiz
//
//  Created by Konstantin Popov on 30.11.2026.
//

import Foundation

protocol QuestionFactoryDelegate: AnyObject {
    func didReceiveNextQuestion(question: QuizQuestion?)
    func didLoadDataFromServer()
    func didFailToLoadData(with error: Error)
}
