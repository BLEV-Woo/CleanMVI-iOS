//
//  TodoDataSource.swift
//  DataTodo
//
//  Created by Yeonghak Woo on 3/10/26.
//

import Foundation

import CoreNetwork

// 네트워크 호출 결과를 TodoModel로 반환한다.
public protocol TodoDataSource {
  /// NetworkClient로 호출한 뒤 DTO(TodoModel)를 그대로 반환한다.
  func getTodo(page: Int) async throws -> TodoModel
}

public struct TodoDataSourceImpl: TodoDataSource {
  
  // MARK: - Client
  
  public let client: NetworkClient
  
  // MARK: - Initializer
  
  public init(client: NetworkClient) {
    self.client = client
  }
  
  // MARK: - Implementation
  
  public func getTodo(page: Int) async throws -> TodoModel {
    return try await client.request(
      TodoAPI.getTodo(id: page).endPoint,
      baseURL: URL(string: "https://jsonplaceholder.typicode.com")!
    )
  }
}
