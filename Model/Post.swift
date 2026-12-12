//
//  Post.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//


import Foundation
import SwiftData

@Model
final class Post: Identifiable {

    // Identificador local de SwiftData
    var id: UUID

    // Identificador de la publicación en el API
    var apiRecordID: String?

    var authorID: String?
    var userName: String
    var imageName: String
    var postDescription: String
    var likes: Int
    var comments: Int
    var isLiked: Bool = false
    var imageData: Data?

    init(
        userName: String,
        imageName: String,
        postDescription: String,
        likes: Int = 0,
        comments: Int = 0,
        isLiked: Bool = false,
        imageData: Data? = nil,
        authorID: String? = nil,
        apiRecordID: String? = nil
    ) {

        self.id = UUID()
        self.apiRecordID = apiRecordID
        self.authorID = authorID
        self.userName = userName
        self.imageName = imageName
        self.postDescription = postDescription
        self.likes = likes
        self.comments = comments
        self.isLiked = isLiked
        self.imageData = imageData
    }
}

