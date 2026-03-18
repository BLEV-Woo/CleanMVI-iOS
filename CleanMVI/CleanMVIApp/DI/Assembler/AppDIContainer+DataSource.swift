//
//  AppDIContainer+DataSource.swift
//  CleanMVI
//
//  Created by 우영학 on 3/10/26.
//

import Foundation

import CoreNetwork
import DataTodo
import CoreWebSocket
import DataWebSocket

// DataSource에 NetworkClient를 주입한다.
extension AppDIContainer {
  func assembleDataSource() {
    registerSingleton(TodoDataSource.self) { container in
      TodoDataSourceImpl(client: container.resolve(NetworkClient.self))
    }
    
    registerSingleton(WebSocketDataSource.self) { container in
      WebSocketDataSourceImpl(client: container.resolve(WebSocketClientProtocol.self))
    }
  }
}
