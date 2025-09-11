//
//  PhotoUseCase.swift
//  VNPayListPhoto
//
//  Created by Minh Vũ on 10/9/25.
//

import Foundation
import UIKit

protocol PhotoUseCaseProtocol {
    func execute(page: Int, limit: Int, query: String?, completion: @escaping (Result<[PhotoModel], Error>) -> Void)
    @discardableResult
    func loadImage(from url: String, completion: @escaping (UIImage?) -> Void) -> URLSessionDataTask?
    func validateSearchQuery(_ query: String) -> String
}

class PhotoUseCase: PhotoUseCaseProtocol {
    private let repository: PhotoRepository
    
    init(repository: PhotoRepository) {
        self.repository = repository
    }
    
    func execute(page: Int, limit: Int, query: String?, completion: @escaping (Result<[PhotoModel], Error>) -> Void) {
        let validatedQuery = query != nil ? validateQuery(query!) : nil
        
        if let query = validatedQuery, query.isEmpty {
            completion(.failure(NSError(domain: "Invalid search query", code: -1, userInfo: nil)))
            return
        }
        
        repository.fetchPhotos(page: page, limit: limit) { photos in
            if let photos = photos {
                let resultPhotos = validatedQuery != nil ? photos.filter {
                    $0.author.lowercased().contains(validatedQuery!.lowercased()) ||
                    $0.id.contains(validatedQuery!)
                } : photos
                completion(.success(resultPhotos))
            } else {
                completion(.failure(NSError(domain: "Fetch photos failed", code: -1, userInfo: nil)))
            }
        }
    }
    
    @discardableResult
    func loadImage(from url: String, completion: @escaping (UIImage?) -> Void) -> URLSessionDataTask? {
        return repository.loadImage(from: url, completion: completion)
    }
    
    func validateSearchQuery(_ query: String) -> String {
        return validateQuery(query)
    }
    
    private func validateQuery(_ query: String) -> String {
        let allowedChars = CharacterSet(charactersIn: "!@#$%^&*():.,<>/\\[]?0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ")
        let filtered = query.components(separatedBy: allowedChars.inverted).joined()
        let noDiacritics = filtered.folding(options: .diacriticInsensitive, locale: .current)
        return String(noDiacritics.prefix(15))
    }

}
