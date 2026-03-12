//
//  TodoRepositoryImpl.swift
//  DataTodo
//
//  Created by Yeonghak Woo on 3/10/26.
//

import Foundation

import DomainTodo

// Domain의 TodoRepository를 구현한다. DataSource 결과를 Entity로 바꿔 반환한다.
public struct TodoRepositoryImpl: TodoRepository {

  // MARK: - DataSource

  public let remoteDataSource: TodoDataSource

  // MARK: - Initializer

  public init(remoteDataSource: TodoDataSource) {
    self.remoteDataSource = remoteDataSource
  }

  // MARK: - Implementation

  /// DataSource에서 DTO를 받아 toEntity()로 Domain Todo를 만들어 반환한다.
  public func getTodo(page: Int) async throws -> Todo {
    let result = try await remoteDataSource.getTodo(page: page)
    return result.toEntity()
  }
}
