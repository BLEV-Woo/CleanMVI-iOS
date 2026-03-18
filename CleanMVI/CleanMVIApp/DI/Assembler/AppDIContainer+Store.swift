//
//  AppDIContainer+Store.swift
//  CleanMVI
//
//  Created by 우영학 on 3/10/26.
//

import Foundation

import FeatureMain
import DomainTodo
import DomainWebSocket
import SharedNavigation

// Store에 UseCase만 주입한다. View는 resolve로 Store만 받는다.
extension AppDIContainer {
  func assembleStore() {
    register(MainStore.self) { container in
      MainStore.make(
        getTodoUseCase: container.resolve(GetTodoUseCaseProtocol.self),
        router: container.resolve(NavigationRouterProtocol.self)
      )
    }
  }
}
