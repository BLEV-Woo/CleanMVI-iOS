//
//  TodoModel.swift
//  DataTodo
//
//  Created by Yeonghak Woo on 3/10/26.
//

import DomainTodo

// API JSON을 받는 DTO. Codable로 디코딩한 뒤 toEntity()로 Todo로 바꾼다.
public struct TodoModel: Codable {
  let userID: Int
  let id: Int
  let title: String
  let isCompleted: Bool

  enum CodingKeys: String, CodingKey {
    case userID = "userId"
    case id = "id"
    case title = "title"
    case isCompleted = "completed"
  }

  /// Domain의 Todo 엔티티로 바꾼다. RepositoryImpl에서 호출한다.
  func toEntity() -> Todo {
    return Todo(
      userID: String(self.userID),
      id: String(self.id),
      title: self.title,
      isCompleted: self.isCompleted
    )
  }
}
