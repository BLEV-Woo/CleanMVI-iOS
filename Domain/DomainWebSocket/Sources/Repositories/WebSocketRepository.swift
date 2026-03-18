//
//  WebSocketRepository.swift
//  DomainWebSocket
//
//  Created by Yeonghak Woo on 3/18/26.
//

import Foundation

public protocol WebSocketRepository {
  func connect()
  func sendMessage(text: String) async throws
  var messageStream: AsyncStream<String> { get }
}
