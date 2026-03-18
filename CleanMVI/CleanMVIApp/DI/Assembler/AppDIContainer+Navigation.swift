//
//  AppDIContainer+Navigation.swift
//  CleanMVI
//
//  Created by Yeonghak Woo on 3/18/26.
//

import Foundation

import SharedNavigation

// NavigationRouter를 싱글톤으로 둔다.
extension AppDIContainer {
  func assembleNavigation() {
    registerSingleton(NavigationRouter.self) { _ in
      NavigationRouter()
    }
    
    // Feature는 프로토콜로 주입받도록 유지한다.
    registerSingleton(NavigationRouterProtocol.self) { container in
      container.resolve(NavigationRouter.self)
    }
  }
}
