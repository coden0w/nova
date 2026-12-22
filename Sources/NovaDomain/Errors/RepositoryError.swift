import Foundation

/// Errores que puede lanzar cualquier repositorio del dominio.
public enum RepositoryError: Error, Equatable, Sendable {
    case notFound
}
