import Foundation

/// Serializa el acceso a la capa de persistencia.
///
/// Igual que en StreakHub, los repositorios se ejecutan aquí para que ningún
/// `ModelContext` de SwiftData cruce de hilo.
@globalActor
public actor BGActor {
    public static let shared = BGActor()
}
