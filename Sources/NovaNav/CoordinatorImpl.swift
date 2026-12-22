import Combine
import Foundation

/// Base de los coordinadores, igual que en StreakHub.
///
/// Cada coordinador de feature añade su `path` tipado o sus flags de
/// presentación modal como propiedades `@Published`.
@MainActor
open class CoordinatorImpl: Coordinator, ObservableObject, Identifiable {
    public init() {}
}
