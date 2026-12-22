import SwiftUI

/// Ejecuta una acción una sola vez, en el primer `onAppear` de la vista.
struct DidLoadModifier: ViewModifier {
    @State private var didLoad = false

    let action: (() -> Void)?

    func body(content: Content) -> some View {
        content.onAppear {
            guard !didLoad else { return }
            didLoad = true
            action?()
        }
    }
}
