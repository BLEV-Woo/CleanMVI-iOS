//
//  BaseStore.swift
//  CoreArchitecture
//
//  Created by Yeonghak Woo on 3/10/26.
//

import Combine

// State와 send(Intent)만 둔다. Effect와 reduce는 각 Store 구현에서 처리한다.
public protocol BaseState {}
public protocol BaseIntent {}
public protocol BaseEffect {}

/// 모든 화면 Store가 따르는 공통 형태. state는 읽기만 하고, 입력은 send(action:)으로만 넣는다.
@MainActor
public protocol BaseStore: ObservableObject {
  associatedtype State: BaseState
  associatedtype Intent: BaseIntent

  /// View가 구독하는 현재 상태.
  var state: State { get }

  /// 사용자 액션을 받아서 mutate·reduce로 처리한다.
  func send(action: Intent)
}
