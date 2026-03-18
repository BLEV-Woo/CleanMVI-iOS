//
//  MainStore.swift
//  FeatureMain
//
//  Created by Yeonghak Woo on 3/10/26.
//

import Combine
import Foundation

import CoreArchitecture
import DomainTodo
import SharedNavigation

// send(Intent) → mutate → (비동기 후) reduce(Effect)로 state와 viewEffect를 갱신한다.
@MainActor
public class MainStore: BaseStore {

  // MARK: - State

  /// UI가 구독하는 상태. 여기만 바꾸면 화면이 갱신된다.
  @Published public private(set) var state: Main.MainState
  /// 알림·토스트처럼 한 번 보여주고 끝나는 이벤트. View가 소비한 뒤 clearViewEffect()를 부른다.
  @Published public private(set) var viewEffect: Main.MainViewEffect?

  // MARK: - UseCase

  private let getTodoUseCase: GetTodoUseCaseProtocol
  
  // MARK: - Properties
  
  private let router: NavigationRouterProtocol

  // MARK: - Initializer

  private init(
    getTodoUseCase: GetTodoUseCaseProtocol,
    router: NavigationRouterProtocol
  ) {
    self.state = Main.MainState()
    self.getTodoUseCase = getTodoUseCase
    self.router = router
  }

  // MARK: - Factory

  public static func make(
    getTodoUseCase: GetTodoUseCaseProtocol,
    router: NavigationRouterProtocol
  ) -> MainStore {
    return MainStore(
      getTodoUseCase: getTodoUseCase,
      router: router
    )
  }

  // MARK: - Send

  /// View의 단일 진입점. 사용자 액션은 전부 여기로 들어온다.
  public func send(action: Main.MainIntent) {
    switch action {
    case .getAPIButtonDidTap(let page):
      mutate(.getAPIButtonDidTap(page: page))
    case .alertButtonDidTap:
      mutate(.alertButtonDidTap)
    }
  }

  /// ViewEffect를 한 번 썼으면 호출해서 nil로 만든다. 중복 알림을 막는다.
  public func clearViewEffect() {
    viewEffect = nil
  }
}

// MARK: - Handler

private extension MainStore {
  /// Intent를 받아 UseCase를 부르거나 즉시 viewEffect를 세팅한다.
  func mutate(_ intent: Main.MainIntent) {
    switch intent {
    case .getAPIButtonDidTap(let page):
      getTodo(page: page)
    case .alertButtonDidTap:
      viewEffect = .showAlert(message: "CleanMVI")
    }
  }

  /// Effect를 state에 반영한다. 비동기 결과가 여기서 state로 들어간다.
  func reduce(effect: Main.MainEffect) {
    switch effect {
    case .setLoading(let isLoading):
      state.isLoading = isLoading
      
    case .loadTodoSuccess(let todo):
      state.todo = todo
      state.errorMessage = nil
      
    case .loadTodoFailure(let message):
      state.errorMessage = message
      viewEffect = .showError(message: message)
    }
  }
}

// MARK: - Side Effect

private extension MainStore {
  /// UseCase 호출 후 성공/실패를 Effect로 바꿔 reduce에 넘긴다.
  func getTodo(page: Int) {
    Task {
      do {
        reduce(effect: .setLoading(true))
        let result = try await getTodoUseCase.execute(params: GetTodoParams(page: page))
        reduce(effect: .loadTodoSuccess(result))
      } catch {
        reduce(effect: .loadTodoFailure(error.localizedDescription))
      }
      reduce(effect: .setLoading(false))
    }
  }
}
