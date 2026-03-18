//
//  AppDIContainer+Core.swift
//  CleanMVI
//
//  Created by 우영학 on 3/10/26.
//

import Foundation

import CoreNetwork
import CoreWebSocket

// NetworkClient를 싱글톤으로 둔다. DataSource·API에서 재사용한다.
extension AppDIContainer {
  func assembleCore() {
    registerSingleton(NetworkClient.self) { _ in
      DefaultNetworkClient()
    }
    
    registerSingleton(WebSocketClientProtocol.self) { _ in
      WebSocketClient()
    }
  }
}
