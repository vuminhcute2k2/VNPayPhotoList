//
//  PhotoRepository.swift
//  VNPayListPhoto
//
//  Created by Minh Vũ on 10/9/25.
//

import Foundation
import UIKit

protocol PhotoRepository {
    func fetchPhotos(page: Int, limit: Int, completion: @escaping ([PhotoModel]?) -> Void)
    @discardableResult
    func loadImage(from url: String, completion: @escaping (UIImage?) -> Void) -> URLSessionDataTask?
}

class PhotoRepositoryImpl: PhotoRepository {
    private let session: URLSession
    private var imageCache = NSCache<NSString, UIImage>()
    
    init(session: URLSession = {
        let config = URLSessionConfiguration.default
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.urlCache = nil
        config.httpAdditionalHeaders = ["Accept": "application/json"]
        config.tlsMaximumSupportedProtocolVersion = .TLSv12
        return URLSession(configuration: config)
    }(), imageCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.totalCostLimit = 50 * 1024 * 1024
        cache.removeAllObjects()
        return cache
    }()) {
        self.session = session
        self.imageCache = imageCache
    }
    
    func fetchPhotos(page: Int, limit: Int, completion: @escaping ([PhotoModel]?) -> Void) {
        guard let url = URL(string: "https://picsum.photos/v2/list?page=\(page)&limit=\(limit)") else {
            DispatchQueue.main.async {
                completion(nil)
            }
            return
        }
        session.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }
            let photos = try? JSONDecoder().decode([PhotoModel].self, from: data)
            DispatchQueue.main.async {
                completion(photos)
            }
        }.resume()
    }
    func loadImage(from url: String, completion: @escaping (UIImage?) -> Void) -> URLSessionDataTask? {
        if let cachedImage = imageCache.object(forKey: url as NSString) {
            completion(cachedImage)
            return nil
        }

        guard let imageUrl = URL(string: url) else {
            completion(nil)
            return nil
        }

        let task = session.dataTask(with: imageUrl) { data, _, error in
            guard let data = data, error == nil, let image = UIImage(data: data) else {
                completion(nil)
                return
            }
            self.imageCache.setObject(image, forKey: url as NSString)
            DispatchQueue.main.async {
                completion(image)
            }
        }
        task.resume()
        return task
    }

}
