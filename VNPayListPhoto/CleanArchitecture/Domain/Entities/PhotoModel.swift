//
//  Photo.swift
//  VNPayListPhoto
//
//  Created by Minh Vũ on 10/9/25.
//

import Foundation

struct PhotoModel: Codable {
    let id: String
    let author: String
    let width: Int
    let height: Int
    let downloadUrl: String
    
    enum CodingKeys: String, CodingKey {
        case id, author, width, height
        case downloadUrl = "download_url"
    }
}
