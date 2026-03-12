//
//  Todo.swift
//  DomainTodo
//
//  Created by Yeonghak Woo on 3/10/26.
//

// Domain 엔티티.
/// UI·네트워크와 무관한 비즈니스 모델. Data 레이어에서만 생성한다.
public struct Todo {
  public let userID: String
  public let id: String
  public let title: String
  public let isCompleted: Bool
  
  public init(userID: String, id: String, title: String, isCompleted: Bool) {
    self.userID = userID
    self.id = id
    self.title = title
    self.isCompleted = isCompleted
  }
}
