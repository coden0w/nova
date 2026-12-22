import Foundation

/// Estado de carga estándar de las pantallas, igual que en StreakHub.
public enum FetchingState: Equatable, Sendable {
    case fetching
    case success(FetchingSuccess)
    case error

    public enum FetchingSuccess: Equatable, Sendable {
        case withData
        case withoutData
    }
}
