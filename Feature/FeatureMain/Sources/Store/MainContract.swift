//
//  MainContract.swift
//  FeatureMain
//
//  Created by Yeonghak Woo on 3/10/26.
//

import CoreArchitecture
import DomainTodo

// 이 화면의 State / Intent / Effect / ViewEffect를 한곳에 정의한다.
public enum Main {

  /// 화면이 그릴 때 참조하는 단일 상태. View는 이걸 구독해서만 UI를 그린다.
  public struct MainState: BaseState {
    public var isLoading: Bool = false
    public var todo: Todo?
    public var errorMessage: String?
  }

  /// 사용자가 발생시킨 의도. View는 send(action:)으로만 넘긴다.
  public enum MainIntent: BaseIntent {
    case getAPIButtonDidTap(page: Int)
    case alertButtonDidTap
  }

  /// Intent 처리 결과(비동기 완료 등). Store가 reduce(effect:)로 state를 갱신할 때 쓴다.
  public enum MainEffect: BaseEffect {
    case setLoading(Bool)
    case loadTodoSuccess(Todo)
    case loadTodoFailure(String)
  }

  /// 일회성 UI 이벤트(알림·토스트). state와 분리해 두면 소비 후 초기화하기 좋다.
  public enum MainViewEffect: BaseEffect {
    case showError(message: String)
    case showAlert(message: String)
  }
}
