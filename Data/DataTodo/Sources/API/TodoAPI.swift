//
//  TodoAPI.swift
//  DataTodo
//
//  Created by Yeonghak Woo on 3/10/26.
//

import Foundation

import CoreNetwork

// API 경로·메서드를 정의한다. Endpoint로 바꿔 NetworkClient에 넘긴다.
enum TodoAPI {
  case getTodo(id: Int)
}

extension TodoAPI {
  /// 이 API를 Core의 Endpoint 타입으로 바꾼다.
  var endPoint: Endpoint {
    switch self {
    case .getTodo(let id):
      return Endpoint(
        path: "/todos/\(id)",
        method: .get
      )
    }
  }
}
