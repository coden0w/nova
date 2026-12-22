import Foundation

/// Base de todos los casos de uso del dominio.
///
/// Conserva la API de StreakHub: una subclase solo implementa `handle(input:)`
/// y el llamador usa `execute(_:)`. Para entradas `Void` existe `execute()`.
open class UseCase<Input, Output>: @unchecked Sendable {
    public init() {}

    open func execute(_ input: Input) async throws -> Output {
        try await handle(input: input)
    }

    open func handle(input: Input) async throws -> Output {
        throw UseCaseError.notImplemented
    }
}

public enum UseCaseError: Error, Equatable, Sendable {
    case notImplemented
}

extension UseCase where Input == Void {
    public func execute() async throws -> Output {
        try await execute(())
    }
}
