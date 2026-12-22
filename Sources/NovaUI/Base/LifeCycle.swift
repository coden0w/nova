import Foundation

/// Ciclo de vida que SwiftUI delega en un ViewModel.
@MainActor
public protocol LifeCycle: AnyObject {
    func onLoad() async
    func onAppear() async
    func onDisappear() async
    func onEnterForeground() async
    func onEnterBackground() async
}
