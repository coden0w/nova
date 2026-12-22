import Foundation

/// Contrato mínimo de un coordinador de navegación.
///
/// La navegación es estado de UI, así que vive aislada al `MainActor`.
@MainActor
public protocol Coordinator: AnyObject {}
