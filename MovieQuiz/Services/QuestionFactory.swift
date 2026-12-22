//
//  QuestionFactory.swift
//  MovieQuiz
//
//  Created by Konstantin Popov on 27.11.2026.
//
import Foundation

final class QuestionFactory: QuestionFactoryProtocol {
    private let moviesLoader: MoviesLoading
    private weak var delegate: QuestionFactoryDelegate?

    init(moviesLoader: MoviesLoading, delegate: QuestionFactoryDelegate?) {
        self.moviesLoader = moviesLoader
        self.delegate = delegate
    }
    
    // MARK: - Properties
    
    private var movies: [MostPopularMovie] = []
    
//    let questions: [QuizQuestion] = [
//        QuizQuestion(
//            imageName: "The Godfather",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: true),
//        QuizQuestion(
//            imageName: "The Dark Knight",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: true),
//        QuizQuestion(
//            imageName: "Kill Bill",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: true),
//        QuizQuestion(
//            imageName: "The Avengers",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: true),
//        QuizQuestion(
//            imageName: "Deadpool",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: true),
//        QuizQuestion(
//            imageName: "The Green Knight",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: true),
//        QuizQuestion(
//            imageName: "Old",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: false),
//        QuizQuestion(
//            imageName: "The Ice Age Adventures of Buck Wild",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: false),
//        QuizQuestion(
//            imageName: "Tesla",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: false),
//        QuizQuestion(
//            imageName: "Vivarium",
//            text: "Рейтинг этого фильма больше чем 6?",
//            correctAnswer: false)
//    ]
    
    // MARK: - Methods
    
    func setup(delegate: QuestionFactoryDelegate) {
        self.delegate = delegate
    }
    
    func loadData() {
        moviesLoader.loadMovies { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch result {
                case .success(let mostPopularMovies):
                    guard !mostPopularMovies.items.isEmpty else {
                        let error = NSError( domain: "QuestionFactory", code: 1, userInfo: [NSLocalizedDescriptionKey: "Список фильмов пуст"]
                        )
                        DispatchQueue.main.async { [weak self] in
                            self?.delegate?.didFailToLoadData(with: error)
                        }
                        
                        return
                    }
                    
                    self.movies = mostPopularMovies.items
                    self.delegate?.didLoadDataFromServer()
                case .failure(let error):
                    self.delegate?.didFailToLoadData(with: error)
                }
            }
        }
    }
    
    func requestNextQuestion() {
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            
            let index = (0..<self.movies.count).randomElement() ?? 0
            
            guard let movie = self.movies[safe: index] else { return }
            
            guard let imageURL = movie.resizedImageURL else {
                DispatchQueue.main.async { [weak self] in
                    self?.delegate?.didFailToLoadData(with: NSError(
                        domain: "QuestionFactory",
                        code: 2,
                        userInfo: [NSLocalizedDescriptionKey: "У фильма \(movie.title) нет картинки"]
                    ))
                }
                
                return
            }
            
            var imageData = Data()
            
            do {
                imageData = try Data(contentsOf: imageURL)
            } catch {
                DispatchQueue.main.async { [weak self] in
                    self?.delegate?.didFailToLoadData(with: error)
                }
                
                return
            }
            
            let rating = movie.rating ?? 0
            
            let thresholds: [Double] = [5, 6, 6.5, 7, 7.5, 8]
            let threshold = thresholds.randomElement() ?? 7
            let isMore = Bool.random()
            
            let comparison = isMore ? "больше" : "меньше"
            
            let thresholdText = threshold.truncatingRemainder(dividingBy: 1) == 0
                ? String(Int(threshold))
                : String(threshold)
            
            let text = "Рейтинг этого фильма \(comparison), чем \(thresholdText)?"
            let correctAnswer = isMore ? rating > threshold : rating < threshold
            
            let question = QuizQuestion(imageName: imageData,
                                        text: text,
                                        correctAnswer: correctAnswer)
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.delegate?.didReceiveNextQuestion(question: question)
            }
        }
    }
}
