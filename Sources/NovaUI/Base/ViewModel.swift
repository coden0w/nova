import Combine
import Foundation
import NovaNav

/// Base de todos los ViewModels.
///
/// Conserva la forma de StreakHub: `@MainActor`, `ObservableObject`,
/// coordinador opcional tipado por genérico y métodos de ciclo de vida.
@MainActor
open class ViewModel<C>: ObservableObject, LifeCycle {
    private let baseCoordinator: any Coordinator

    public var subscriptions: [AnyCancellable] = []

    public var coordinator: C? {
        baseCoordinator as? C
    }

    public init(coordinator: any Coordinator) {
        self.baseCoordinator = coordinator
    }

    open func onLoad() async {}
    open func onAppear() async {}
    open func onDisappear() async {}
    open func onEnterForeground() async {}
    open func onEnterBackground() async {}
}
