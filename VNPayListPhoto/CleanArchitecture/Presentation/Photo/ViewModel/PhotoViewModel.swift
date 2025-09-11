//
//  PhotoViewModel.swift
//  VNPayListPhoto
//
//  Created by Minh Vũ on 10/9/25.
//

import Foundation
import UIKit

class PhotoListViewModel {
    private let photoUseCase: PhotoUseCaseProtocol
    private var photos: [PhotoModel] = []
    private var cachedFirstPage: [PhotoModel]?
    private var currentPage = 1
    private let limit = 100
    private var isLoading = false
    private var canLoadMore = true
    
    var numberOfPhotos: Int { photos.count }
    var isEmpty: Bool { photos.isEmpty }
    
    var onPhotosUpdated: (() -> Void)?
    var onLoadingChanged: ((Bool) -> Void)?
    var onError: ((Error) -> Void)?
    
    init(photoUseCase: PhotoUseCaseProtocol) {
        self.photoUseCase = photoUseCase
    }
    
    func photo(at indexPath: IndexPath) -> PhotoModel {
        return photos[indexPath.row]
    }
    
    func loadPhotos(searchQuery: String? = nil, isRefresh: Bool = false) {
        if isLoading && !isRefresh { return }
        
        if isRefresh {
            currentPage = 1
            canLoadMore = true
            print("Refresh photos")
            if let cached = cachedFirstPage {
                self.photos = cached
                self.onPhotosUpdated?()
                return
            }
        }
        
        isLoading = true
        onLoadingChanged?(true)
        
        photoUseCase.execute(page: currentPage, limit: limit, query: searchQuery) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                self?.onLoadingChanged?(false)
                
                switch result {
                case .success(let newPhotos):
                    if self?.currentPage == 1 {
                        self?.photos = newPhotos
                        print("Cached first page \(self?.currentPage)")
                    } else {
                        self?.photos.append(contentsOf: newPhotos)
                    }
                    self?.canLoadMore = !newPhotos.isEmpty
                    self?.onPhotosUpdated?()
                    if !newPhotos.isEmpty {
                        self?.currentPage += 1
                    }
                case .failure(let error):
                    self?.onError?(error)
                }
            }
        }
    }
    
    func loadImage(for photo: PhotoModel, completion: @escaping (UIImage?) -> Void) -> URLSessionDataTask? {
        return photoUseCase.loadImage(from: photo.downloadUrl, completion: completion)
    }
    
    func shouldLoadMore(for indexPath: IndexPath) -> Bool {
        return indexPath.row >= photos.count - 1 && !isLoading && canLoadMore
    }
}
