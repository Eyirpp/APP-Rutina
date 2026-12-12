//
//  Comment.swift
//  app-Rutina
//
//  Created by Alumno on 21/11/26.
//



import Foundation
import SwiftData

@Model
final class Comment {
    var id: UUID
    var postID: UUID
    var parentCommentID: UUID?
    var userName: String
    var text: String
    var createdAt: Date

    init(
        postID: UUID,
        userName: String,
        text: String,
        parentCommentID: UUID? = nil
    ) {
        self.id = UUID()
        self.postID = postID
        self.parentCommentID = parentCommentID
        self.userName = userName
        self.text = text
        self.createdAt = Date()
    }
}
