//
//  PhotoTableViewCell.swift
//  VNPayListPhoto
//
//  Created by Minh Vũ on 10/9/25.
//

import UIKit

class PhotoTableViewCell: UITableViewCell {

    @IBOutlet weak var photoImage: UIImageView!
    @IBOutlet weak var idLabel: UILabel!
    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var sizeLabel: UILabel!
    private var imageTask: URLSessionDataTask?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        photoImage.contentMode = .scaleAspectFit
        photoImage.clipsToBounds = true
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        photoImage.image = nil
    }
    func configure(with photo: PhotoModel, viewModel: PhotoListViewModel) {
        authorLabel.text = photo.author
        sizeLabel.text = String(format: "Size: %dx%d", photo.width, photo.height)
        idLabel.text = "ID: \(photo.id)"
        imageTask = viewModel.loadImage(for: photo) { [weak self] image in
            guard let self = self, let image = image else { return }
            self.photoImage.image = image
        }
    }
    
}
