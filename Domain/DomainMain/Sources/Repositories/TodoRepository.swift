//
//  TodoRepository.swift
//  DomainTodo
//
//  Created by Yeonghak Woo on 3/10/26.
//

// getTodo 규칙만 정의한다. 구현은 Data에 둔다.
public protocol TodoRepository {
  /// page로 Todo 하나를 가져온다. 실제 호출은 Data의 RepositoryImpl이 한다.
  func getTodo(page: Int) async throws -> Todo
}
