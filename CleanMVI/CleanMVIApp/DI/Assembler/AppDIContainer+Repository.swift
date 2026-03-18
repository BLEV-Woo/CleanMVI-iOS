//
//  AppDIContainer+Repository.swift
//  CleanMVI
//
//  Created by 우영학 on 3/10/26.
//

import Foundation

import DomainTodo
import DataTodo
import DomainWebSocket
import DataWebSocket

// Repository에 DataSource를 주입한다. TodoRepository를 구현한다.
extension AppDIContainer {
  func assembleRepository() {
    registerSingleton(TodoRepository.self) { container in
      TodoRepositoryImpl(remoteDataSource: container.resolve(TodoDataSource.self))
    }
    
    registerSingleton(WebSocketRepository.self) { container in
      WebSocketRepositoryImpl(dataSource: container.resolve(WebSocketDataSource.self))
    }
  }
}
