# CleanMVI: MVI + Clean Architecture (with. SwiftUI)

**iOS에서 Clean Architecture + MVI + DI + 모듈러 구조**를 한 번에 맛볼 수 있는 템플릿입니다.  
외부 DI 프레임워크 없이 **순수 Swift**로 DI 컨테이너를 직접 구현했고,  
상·하위 레이어 분리가 잘 보이도록 작은 예제(간단한 TODO API 호출)로 구성되어 있습니다.

> DI 컨테이너 설계 시 **Swinject**의 아이디어를 참고했지만,  
> 이 프로젝트는 Swinject에 의존하지 않고 **자체 구현한 간단한 컨테이너**를 사용합니다.


```mermaid
graph TD
    subgraph App_Layer ["App Layer"]
        DI[AppDIContainer]
    end

    subgraph Feature_Layer ["Feature Layer: Main"]
        View[MainView]
        Store[MainStore]
        Contract[MainContract]
    end

    subgraph Domain_Layer ["Domain Layer: Todo"]
        UC[GetTodoUseCase]
        Entity[Todo Entity]
        RepoInterface[TodoRepository Protocol]
    end

    subgraph Data_Layer ["Data Layer: Todo"]
        RepoImpl[TodoRepositoryImpl]
        DS[TodoDataSource]
        Model[TodoModel]
    end

    subgraph Core_Layer ["Core Layer"]
        Net[CoreNetwork: NetworkClient]
        Arch[CoreArchitecture: BaseStore]
    end

    %% Dependency Flow
    DI -.-> Store
    DI -.-> UC
    DI -.-> RepoImpl

    Store --> UC
    UC --> RepoInterface
    RepoImpl --> RepoInterface
    RepoImpl --> DS
    DS --> Net
    Store --> Arch
    Store --> Contract

    %% MVI Data Flow
    View --> Store
    Store --> UC
    UC --> Store
    Store --> View

```

---

## 주요 특징

- **Clean Architecture 레이어링**
  - `Core` / `Domain` / `Data` / `Feature` / `App` 로 나뉜 계층 구조
  - 상위 레이어 → 하위 레이어 단방향 의존만 허용

- **MVI 스타일 Store (MVVM + Intent)**
  - `State`, `Intent`, `Effect`, `Store`로 나뉜 구조
  - View는 오직 `send(action:)`으로 이벤트만 전달하고, 상태는 Store에서만 변경

- **순수 Swift DI 컨테이너**
  - `AppDIContainer`에서 `register`, `registerSingleton`, `resolve` 구현
  - Swinject와 비슷한 개념을 **아주 단순한 형태**로 직접 구현

- **모듈 분리**
  - 각 레이어를 Xcode 프로젝트/타겟 기준으로 분리
  - 실제 서비스에서 모듈러 아키텍처를 도입할 때의 감을 잡기 좋음

- **간단한 네트워크 예제**
  - `https://jsonplaceholder.typicode.com/todos/{id}` 를 호출해서  
    버튼에 따라 다른 TODO 데이터를 가져오는 예제

---

## 아키텍처 개요

전체 구조는 다음과 같이 구성됩니다.

```text
App (CleanMVIApp)
 └─ Feature (FeatureMain)
     ├─ Views      (MainView)
     ├─ Store      (MainStore, MainContract)
 └─ Domain (DomainTodo)
     ├─ Entities   (Todo)
     ├─ Usecases   (GetTodoUseCase)
     └─ Repositories (TodoRepository)
 └─ Data (DataTodo)
     ├─ API        (TodoAPI)
     ├─ Models     (TodoModel)
     ├─ DataSources (TodoDataSource)
     └─ Repositories (TodoRepositoryImpl)
 └─ Core
     ├─ CoreArchitecture (BaseStore, BaseState/Intent/Effect)
     └─ CoreNetwork      (NetworkClient, DefaultNetworkClient)
 └─ App DI
     └─ AppDIContainer (+ Assembler 확장들)
```

### 레이어 역할 요약

- **App (`CleanMVIApp`)**
  - 앱의 진입점(`@main`) 역할을 하는 가장 바깥 레이어입니다.
  - `AppDIContainer`를 만들고, 이를 통해 `MainView`와 `MainStore`를 조립해서 화면을 시작합니다.
  - 아래 레이어들(`Feature`, `Domain`, `Data`, `Core`)을 모두 알고 있지만, 반대로 이 레이어들을 향한 의존성은 없습니다.

- **Feature (`FeatureMain`)**
  - 실제 화면(Feature)을 담는 레이어입니다.
  - `MainView`, `MainStore`, `MainContract`로 구성된 MVI 구조를 가지고 있습니다.
  - Domain에서 정의한 UseCase를 의존성 주입으로 받아서 화면 로직을 처리하고, Data 구현에는 직접 의존하지 않습니다.

- **Domain (`DomainTodo`)**
  - 비즈니스 규칙과 유스케이스, 도메인 모델이 모여 있는 레이어입니다.
  - `Todo` 엔티티, `GetTodoUseCase`, `TodoRepository` 인터페이스 등이 여기에 포함됩니다.
  - UI, 네트워크, 저장소 구현과는 완전히 분리되어 있고, 오직 인터페이스와 순수 로직만 가지도록 설계했습니다.

- **Data (`DataTodo`)**
  - Domain에서 정의한 Repository 인터페이스를 실제로 구현하는 레이어입니다.
  - `TodoDataSource`를 통해 API를 호출하고, `TodoModel` ↔ `Todo` 변환을 담당합니다.
  - Domain 쪽 코드를 수정하지 않고도 구현체를 바꿀 수 있도록, 인터페이스와 구현을 깨끗하게 분리하는 데 초점을 맞췄습니다.

- **Core (`CoreArchitecture`, `CoreNetwork`)**
  - 프로젝트 전반에서 재사용하는 아키텍처/인프라 레이어입니다.
  - `CoreArchitecture`는 `BaseStore`, `BaseState/Intent/Effect` 같은 MVI 공통 추상 타입을 제공합니다.
  - `CoreNetwork`는 `Endpoint`, `NetworkClient`, `DefaultNetworkClient` 등 네트워크 관련 공용 컴포넌트를 제공합니다.
  - 어떤 Feature나 Domain, Data에도 직접 의존하지 않고, 아래에서 전체 프로젝트를 받쳐주는 공용 모듈 역할을 합니다.

---

## MVI 구조 간단 소개

### BaseStore 추상화

```swift
public protocol BaseState {}
public protocol BaseIntent {}
public protocol BaseEffect {}

@MainActor
public protocol BaseStore: ObservableObject {
  associatedtype State: BaseState
  associatedtype Intent: BaseIntent
  
  var state: State { get }
  func send(action: Intent)
}
```

- **State**: 화면 상태 (로딩 여부, 데이터, 에러 메시지 등) — **지속되는 값**
- **Intent**: 사용자 액션/이벤트
- **Effect**: 비즈니스/도메인 관점의 부수효과(로딩 토글, 성공/실패 이벤트 등)를 표현
- **ViewEffect**: Alert / Toast / Navigation 등 **한 번만 발생하는 UI 이벤트**를 표현

### Main 화면 구조

- `MainState` / `MainIntent` / `MainEffect` / `MainViewEffect` 로 화면 계약을 정의하고,
- `MainStore`에서 Intent를 받아 UseCase를 호출한 뒤, Effect → State / ViewEffect 순서로 상태를 변경합니다.
- `MainView`는 `@StateObject`로 Store를 가지고, `send(action:)`으로만 이벤트를 전달합니다.
- `MainViewEffect`는 Alert 처럼 **한 번 발생하고 사라져야 하는 UI 이벤트**를 표현하고, View는 이를 구독해서 SwiftUI의 `@State`에 옮겨 담아 `.alert`·`.sheet` 등으로 렌더링합니다.

큰 흐름은 다음과 같습니다.

1. 사용자가 `MainView` 상단의 버튼(1~5) 중 하나를 탭한다.
2. 버튼이 `MainStore.send(action: .getAPIButtonDidTap(page: number))` 를 호출한다.
3. `MainStore`는 Intent를 받아서 내부 `mutate` → `getTodo(page:)` 로 이어진다.
4. `GetTodoUseCase` 가 호출되고, Domain 레이어에서 비즈니스 로직을 수행한다.
5. UseCase는 `TodoRepository`(인터페이스)를 통해 Data 레이어에 요청을 보낸다.
6. `TodoRepositoryImpl` → `TodoDataSourceImpl` → `NetworkClient` 순서로 실제 API를 호출한다.
7. 응답(JSON)을 `TodoModel`로 디코딩한 뒤, `Todo` 엔티티로 변환해서 Domain으로 돌려준다.
8. `MainStore`는 받은 `Todo` 를 기반으로 `state.todo` 를 업데이트하고, View는 이 상태를 그린다.

---

## DI 구조 (AppDIContainer)

DI 컨테이너는 App 레벨에 위치한 `AppDIContainer`가 담당합니다.

```swift
public final class AppDIContainer {
  
  private struct ServiceEntry {
    let factory: (AppDIContainer) -> Any
    var instance: Any?
  }
  
  private var services: [ObjectIdentifier: ServiceEntry] = [:]
  
  public init() {
    assembleCore()
    assembleDataSource()
    assembleRepository()
    assembleUseCase()
    assembleStore()
  }
  
  public func register<Service>(
    _ serviceType: Service.Type,
    factory: @escaping (AppDIContainer) -> Service
  )
  
  public func registerSingleton<Service>(
    _ serviceType: Service.Type,
    factory: @escaping (AppDIContainer) -> Service
  )
  
  public func resolve<Service>(_ serviceType: Service.Type) -> Service
}
```

- `register` : 매번 새 인스턴스를 생성하는 등록
- `registerSingleton` : 한 번만 생성하고 재사용하는 등록
- `resolve` : 타입 기반 조회 (`resolve(MyService.self)`)

각 레이어별 조립은 확장(Assembler)에서 담당합니다.

- `assembleCore()`  
  → `NetworkClient` 등 Core 레이어 등록
- `assembleDataSource()`  
  → `TodoDataSource` 등 DataSource 등록
- `assembleRepository()`  
  → `TodoRepositoryImpl` 등 Repository 구현 등록
- `assembleUseCase()`  
  → `GetTodoUseCase` 등 UseCase 등록
- `assembleStore()`  
  → `MainStore` 등록

App 진입부에서는 다음처럼 사용합니다.

```swift
@main
struct CleanMVIApp: App {
  
  private let appDIContainer = AppDIContainer()
  
  var body: some Scene {
    WindowGroup {
      MainView.make(mainStore: appDIContainer.resolve(MainStore.self))
    }
  }
}
```

---

## 실행 방법

### 1. 프로젝트 클론

```bash
git clone https://github.com/your-id/CleanMVI.git
cd CleanMVI
```

### 2. Xcode에서 열기

- `CleanMVI.xcodeproj` 또는 `CleanMVI.xcworkspace`를 더블 클릭해서 엽니다.
- 기본 타겟은 `CleanMVI` 입니다.

### 3. 빌드 & 실행

1. 상단에서 시뮬레이터(예: iPhone 15 Pro)를 선택합니다.
2. `⌘ + R` 로 실행합니다.
3. 상단의 녹색 버튼(1~5)을 눌러 보면서, 화면 아래쪽의 `API Result: {id}` 값이 어떻게 바뀌는지 확인해 보세요.

> 실제 기기에 설치하려면 Xcode에서 **Signing & Capabilities** 탭에서  
> 본인 **Apple Developer Team** 을 선택해 주면 됩니다.

---

## 이 템플릿을 어떻게 활용하면 좋을까?

- **학습용으로**
  - 한 번은 그냥 코드 전체를 쭉 읽으면서 “레이어가 어떻게 나뉘었는지”만 봅니다.
  - 그 다음엔 Feature를 하나 더 만들어 보면서, 동일한 패턴을 복습해 봅니다.
  - 마지막으로 DI 컨테이너에 새로운 서비스/유스케이스를 등록해 보면서, Swinject와 어떤 점이 비슷한지 비교해 봅니다.

- **팀 템플릿으로**
  - 새 iOS 프로젝트를 시작할 때 이 레포를 포크해서,
    - 모듈 구조,
    - Store/View 패턴,
    - DI 컨테이너
    를 공통 베이스로 삼을 수 있습니다.
  - 이후 실제 기능을 붙여도, 전체 구조는 그대로 가져가고 세부 구현만 교체하는 식으로 확장할 수 있습니다.

- **실험용으로**
  - Store를 다른 방식(예: AsyncStream)으로 바꿔보거나,
  - DI 컨테이너를 Swinject로 교체해 보는 실험을 하기에 좋은 크기의 프로젝트입니다.

---

## 요구 사항

- **Xcode**: 15.x 이상 권장
- **iOS Deployment Target**: (프로젝트 설정 기준에 맞춰 작성)
- **언어**: Swift

Swift Package Manager / CocoaPods 등의 외부 라이브러리는 사용하지 않고,  
모든 코드는 순수 Swift + 표준 프레임워크(Foundation, SwiftUI 등)만으로 구성되어 있습니다.

---

## 네트워크 / 보안 관련 메모

- 사용 중인 API:
  - `https://jsonplaceholder.typicode.com/todos/{id}`
  - 공개 테스트용 API로, 인증 토큰이나 비밀번호 등의 민감한 정보는 전혀 포함되어 있지 않습니다.

- 이 레포에는:
  - API 키, 클라이언트 시크릿, 비밀번호, 토큰 등이 **아예 없습니다.**
  - Apple Developer Team ID / 프로비저닝 설정도 템플릿용으로 비워져 있습니다.

실제 서비스에 적용할 때는:

- 환경별 설정(.xcconfig, Environment enum 등)로 baseURL을 관리하고,
- 인증 토큰은 Keychain / Secure Enclave / 서버 통신 등으로 안전하게 관리해 주세요.

---

## 커스터마이징 아이디어

- **새 화면(Feature) 추가하기**
  - `FeatureMain` 구조를 참고해서:
    - `NewFeatureContract` (State/Intent/Effect),
    - `NewFeatureStore`,
    - `NewFeatureView`
    를 같은 패턴으로 만들어 볼 수 있습니다.
  - `AppDIContainer+Store` 에서 새 Store를 등록하고, App에서 View를 띄워보면 됩니다.

- **새 UseCase / Repository 추가하기**
  - Domain에 `SomeUseCase`, `SomeRepository` 인터페이스를 추가합니다.
  - Data에 `SomeRepositoryImpl`, `SomeDataSource`, `SomeModel`을 추가합니다.
  - `AppDIContainer+Repository`, `AppDIContainer+UseCase` 에서 의존성을 조립합니다.

- **DI 컨테이너 확장하기**
  - 현재는 `register` / `registerSingleton` 두 가지만 있지만,
  - 필요하다면:
    - 스코프(`graph`, `transient` 등) 추가,
    - 이름/태그 기반 등록,
    - 순환 의존성 체크
    같은 기능을 직접 구현해 보며 DI를 더 깊게 공부할 수 있습니다.

---

## 라이선스

이 프로젝트는 예시로 **MIT License**를 사용합니다.  
원하면 다른 라이선스로 자유롭게 교체해도 괜찮습니다.

```text
MIT License

Copyright (c) 2026 [Your Name]

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights  
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell  
copies of the Software, and to permit persons to whom the Software is  
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in  
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR  
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,  
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE  
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER  
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,  
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN  
THE SOFTWARE.
```

`[Your Name]` 부분만 본인 이름이나 닉네임으로 바꿔서 써 주시면 됩니다.

