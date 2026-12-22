import SwiftUI

/// Conecta el ciclo de vida de SwiftUI con el ViewModel.
///
/// StreakHub escuchaba `UIApplication.willEnterForegroundNotification` y
/// `didEnterBackgroundNotification`. Esas notificaciones son de UIKit y no
/// existen en watchOS; aquí se usa `scenePhase`, disponible en ambas.
struct LifeCycleModifier: ViewModifier {
    let viewModel: any LifeCycle

    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .onLoad {
                Task { await viewModel.onLoad() }
            }
            .onAppear {
                Task { await viewModel.onAppear() }
            }
            .onDisappear {
                Task { await viewModel.onDisappear() }
            }
            .onChange(of: scenePhase) { _, newPhase in
                switch newPhase {
                case .active:
                    Task { await viewModel.onEnterForeground() }
                case .background:
                    Task { await viewModel.onEnterBackground() }
                default:
                    break
                }
            }
    }
}
