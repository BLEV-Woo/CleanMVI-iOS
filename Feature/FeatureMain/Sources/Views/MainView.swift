//
//  MainView.swift
//  FeatureMain
//
//  Created by Yeonghak Woo on 3/10/26.
//

import Combine
import SwiftUI

import DomainTodo

// MVI View: 사용자 입력은 send(action:)으로만 보내고, UI는 state와 viewEffect만 구독한다.
public struct MainView: View {

  // MARK: - Store

  /// DI에서 주입한 Store. View는 send만 호출하고 state만 읽는다.
  @StateObject private var mainStore: MainStore

  // MARK: - ViewEffect

  @State private var alertMessage: String?
  @State private var isAlertPresented: Bool = false

  // MARK: - Initializer

  private init(mainStore: MainStore) {
    self._mainStore = .init(wrappedValue: mainStore)
  }

  // MARK: - Factory

  /// DI·테스트에서 Store를 넣을 때 쓴다.
  public static func make(mainStore: MainStore) -> Self {
    return MainView(mainStore: mainStore)
  }

  // MARK: - UI

  private enum UI {
    static let stackVerticalPadding: CGFloat = 50
    static let stackVerticalSpacing: CGFloat = 25
    static let buttonPadding: CGFloat = 10
    static let buttonRadius: CGFloat = 8

    static let buttonBackground: Color = .green
  }

  // MARK: - View

  public var body: some View {
    ZStack {
      content
      if mainStore.state.isLoading {
        loadingOverlay
      }
    }
    // viewEffect가 nil이 아닐 때마다 한 번씩 받아서 handleViewEffect로 넘긴다.
    .onReceive(mainStore.$viewEffect.compactMap { $0 }) { effect in
      handleViewEffect(effect)
    }
    .alert(
      "알림",
      isPresented: $isAlertPresented,
      actions: {
        Button("확인", role: .cancel) {
          mainStore.clearViewEffect()
        }
      },
      message: {
        Text(alertMessage ?? "")
      }
    )
  }

  /// 본문. 버튼과 API 결과를 state 기준으로 그린다.
  private var content: some View {
    VStack(spacing: UI.stackVerticalSpacing) {
      Spacer()

      Text("Hello!!")

      Button {
        mainStore.send(action: .alertButtonDidTap)
      } label: {
        Text("Show Alert")
      }
      .padding(UI.buttonPadding)
      .background(UI.buttonBackground)
      .clipShape(.rect(cornerRadius: UI.buttonRadius))
      .disabled(mainStore.state.isLoading)

      HStack {
        ForEach([1, 2, 3, 4, 5], id: \.self) { number in
          Button {
            mainStore.send(action: .getAPIButtonDidTap(page: number))
          } label: {
            Text("\(number)")
          }
          .padding(UI.buttonPadding)
          .background(UI.buttonBackground)
          .clipShape(.rect(cornerRadius: UI.buttonRadius))
          .disabled(mainStore.state.isLoading)
        }
      }

      VStack(alignment: .leading) {
        if let todo = mainStore.state.todo {
          Text("API Result: \(todo.userID)")
          Text("API Result: \(todo.id)")
          Text("API Result: \(todo.title)")
        }
      }

      Spacer()
    }
  }

  /// state.isLoading이 true일 때 반투명 위에 ProgressView를 띄운다.
  private var loadingOverlay: some View {
    Color.black.opacity(0.3)
      .ignoresSafeArea()
      .overlay {
        ProgressView()
          .scaleEffect(1.2)
      }
  }

  /// viewEffect를 받아서 알림 메시지를 세팅하고 alert를 띄운다.
  private func handleViewEffect(_ effect: Main.MainViewEffect) {
    switch effect {
    case .showError(let message):
      alertMessage = message
      isAlertPresented = true
    case .showAlert(let message):
      alertMessage = message
      isAlertPresented = true
    }
  }
}
