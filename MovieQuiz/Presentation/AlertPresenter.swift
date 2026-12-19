//
//  AlertPresenter.swift
//  MovieQuiz
//
//  Created by Konstantin Popov on 02.12.2026.
//

import UIKit

final class ResultAlertPresenter {
    
    // MARK: - Public Methods
    
    func show(in viewController: UIViewController, model: AlertModel) {
        let alert = UIAlertController(
            title: model.title,
            message: model.message,
            preferredStyle: .alert
        )
        
        let action = UIAlertAction(title: model.buttonText, style: .default) { _ in
            model.completion()
        }
        
        alert.addAction(action)
        viewController.present(alert, animated: true, completion: nil)
    }
}
