//
//  AppDIContainer+UseCase.swift
//  CleanMVI
//
//  Created by 우영학 on 3/10/26.
//

import Foundation

import DomainTodo
import DomainWebSocket

// UseCase에 Repository를 주입한다. Store에 넘긴다.
extension AppDIContainer {
  func assembleUseCase() {
    registerSingleton(GetTodoUseCaseProtocol.self) { container in
      GetTodoUseCase(repository: container.resolve(TodoRepository.self))
    }
    
    registerSingleton(WebSocketUseCaseProtocol.self) { container in
      WebSocketUseCase(repository: container.resolve(WebSocketRepository.self))
    }
  }
}
