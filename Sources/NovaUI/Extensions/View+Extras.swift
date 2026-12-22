import SwiftUI

public extension View {
    /// Ejecuta `action` una sola vez, cuando la vista aparece por primera vez.
    func onLoad(perform action: (() -> Void)? = nil) -> some View {
        modifier(DidLoadModifier(action: action))
    }

    /// Conecta los eventos de ciclo de vida de SwiftUI con el ViewModel.
    func lifeCycle(vm: any LifeCycle) -> some View {
        modifier(LifeCycleModifier(viewModel: vm))
    }

    /// Punto de entrada de la vista a su ViewModel: enlaza el ciclo de vida.
    func bind<T>(vm: ViewModel<T>) -> some View {
        lifeCycle(vm: vm)
    }
}
