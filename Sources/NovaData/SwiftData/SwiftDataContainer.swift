import Foundation
import SwiftData

/// Contenedor de SwiftData reutilizable. El esquema y el plan de migración
/// los aporta el proyecto que importa NovaData.
///
/// A diferencia de StreakHub, no borra la base de datos ante un fallo de
/// apertura o migración: un error de esquema no debe convertirse en pérdida
/// silenciosa de datos del usuario.
public final class SwiftDataContainer: @unchecked Sendable {
    public let modelContainer: ModelContainer

    public init(
        schema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil,
        inMemory: Bool = false
    ) throws {
        let configuration = ModelConfiguration(schema: schema,
                                               isStoredInMemoryOnly: inMemory)
        if let migrationPlan {
            modelContainer = try ModelContainer(for: schema,
                                                 migrationPlan: migrationPlan,
                                                 configurations: [configuration])
        } else {
            modelContainer = try ModelContainer(for: schema,
                                                 configurations: [configuration])
        }
    }

    public func createContext() -> ModelContext {
        ModelContext(modelContainer)
    }
}
