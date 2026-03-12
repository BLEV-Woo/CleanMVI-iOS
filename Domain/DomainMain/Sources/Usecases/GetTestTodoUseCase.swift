//
//  GetTodoUseCase.swift
//  DomainTodo
//
//  Created by Yeonghak Woo on 3/10/26.
//

import Foundation

public struct GetTodoParams {
  /// getTodo 호출 시 넘기는 인자.
  public let page: Int

  public init(page: Int) {
    self.page = page
  }
}

// Repository에 위임한다. Feature는 이 프로토콜만 의존한다.
public protocol GetTodoUseCaseProtocol {
  func execute(params: GetTodoParams) async throws -> Todo
}

public struct GetTodoUseCase: GetTodoUseCaseProtocol {

  // MARK: - Repository

  let repository: TodoRepository

  // MARK: - Initializer

  public init(repository: TodoRepository) {
    self.repository = repository
  }

  // MARK: - Implementation

  /// Repository에 getTodo를 위임한다.
  public func execute(params: GetTodoParams) async throws -> Todo {
    return try await repository.getTodo(page: params.page)
  }
}
