# Arquitectura portable de Nova

## Objetivo

Nova es la base compartida por apps de iOS y watchOS. Contiene solo
infraestructura reutilizable; **no contiene features de producto**. Un
proyecto que importa Nova define sus entidades, repositorios, casos de uso,
coordinadores, vistas y su composition root.

La referencia principal es `streakhub-ios`: se mantienen sus capas, sus
patrones y su modelo de concurrencia. Solo se han adaptado las piezas que
impedían compartir código entre iOS y watchOS.

## Capas

```
NovaCore (Foundation)
├── UseCase<Input, Output>
└── @globalActor BGActor

NovaDomain
└── RepositoryError
   ↳ la app define sus entidades, protocolos de repositorio y casos de uso

NovaData
└── SwiftDataContainer(schema:migrationPlan:inMemory:)
   ↳ la app define sus @Model, VersionedSchema, SchemaMigrationPlan y repositorios

NovaNav
├── @MainActor Coordinator
└── @MainActor CoordinatorImpl
   ↳ la app define sus coordinadores, rutas tipadas y coordinator views

NovaUI
├── @MainActor ViewModel<C>
├── LifeCycle
├── FetchingState
├── DidLoadModifier / LifeCycleModifier
└── View+Extras: .bind(vm:), .lifeCycle(vm:), .onLoad
   ↳ la app define sus ViewModels, vistas y DependencyInjector
```

Reglas de dependencia:

- `NovaCore` no depende de nada.
- `NovaDomain` solo puede importar Foundation y `NovaCore`.
- `NovaData` implementa las fronteras de dominio con SwiftData.
- `NovaNav` y `NovaUI` no importan UIKit ni AppKit.
- El dominio no conoce SwiftData, SwiftUI, Combine ni ningún framework de UI.

## Qué se conserva de StreakHub

| StreakHub | Nova | Nota |
| --- | --- | --- |
| `UseCase<Input, Output>` | `Sources/NovaCore/UseCase.swift` | misma API `execute` / `handle(input:)` |
| `BGActor` | `Sources/NovaCore/BGActor.swift` | mismo actor global para acceso a datos |
| Repositorios y `@BGActor` | los implementa cada app | la abstracción está en el dominio de la app |
| `SwiftDataContainer` | `Sources/NovaData/SwiftData/SwiftDataContainer.swift` | genérico: la app aporta el schema |
| Migraciones con `VersionedSchema` | las implementa cada app | una versión nueva por cambio de modelo |
| `ViewModel<C>` y `FetchingState` | `NovaUI` | misma forma, sin toasts ni analytics |
| `LifeCycle` y modificadores | `NovaUI` | `scenePhase` en lugar de notificaciones de UIKit |
| `Coordinator` / `CoordinatorImpl` | `NovaNav` | aislados al `MainActor` |
| Extensiones `View` con `.bind` | `Sources/NovaUI/Extensions/View+Extras.swift` | `bind` solo enlaza el ciclo de vida |
| `DependencyInjector` singleton | lo implementa cada app | conoce repositorios y casos de uso concretos |
| Módulos de feature | los implementa cada app | Nunca dentro del paquete |

## Ciclo de vida y `.bind`

`bind(vm:)` es el punto de entrada de una vista a su ViewModel y se apoya en
`lifeCycle(vm:)`:

- `onLoad()` se ejecuta una sola vez, en el primer `onAppear`.
- `onAppear()` se ejecuta cada vez que la vista aparece.
- `onDisappear()` se ejecuta al desaparecer.
- `onEnterForeground()` / `onEnterBackground()` salen de `scenePhase`.

StreakHub escuchaba notificaciones de `UIApplication`; esas notificaciones no
existen en watchOS. `scenePhase` es compartido por ambas plataformas.

La base no almacena ni presenta toasts. Si una app los necesita, su ViewModel
y su vista los gestionan; StreakHub es la referencia para ese caso.

Las operaciones de los ViewModels se escriben como funciones `async`. La
vista las lanza con `Task { await ... }`; así el ViewModel no crea tareas sin
estructura y las operaciones se pueden esperar desde tests.

## Concurrencia

- Modelos de dominio: `struct`/`enum` `Sendable`.
- ViewModels y coordinadores: `@MainActor`.
- `UseCase`: subclase de la base `@unchecked Sendable`, como en StreakHub.
- Acceso a SwiftData: métodos `@BGActor`.
- Un `ModelContext` por operación, creado dentro del repositorio.
- Conversión `@Model` → dominio en la frontera del repositorio.

## Navegación

`Coordinator` y `CoordinatorImpl` están aislados a `MainActor`.
Cada app define su coordinador con su propio estado `@Published`. En lugar
del `path: [AnyHashable]` de StreakHub, se recomienda un enum `Hashable`
tipado:

```swift
@MainActor
final class FooCoordinator: CoordinatorImpl, FooCoordinatorProtocol {
    enum Route: Hashable { case detail(id: UUID) }
    @Published var path: [Route] = []
}
```

La vista del coordinador monta un `NavigationStack(path:)` y resuelve las
rutas con `navigationDestination`. Las acciones específicas de plataforma
(abrir Ajustes, hápticos, deep links…) no van en el coordinador base: se
abstraen en la app con un protocolo o con el entorno de SwiftUI
(`openURL`, `sensoryFeedback`, etc.).

## Datos

`SwiftDataContainer` recibe el esquema de la app:

```swift
let container = try SwiftDataContainer(
    schema: Schema(versionedSchema: AppSchemaV1.self),
    migrationPlan: AppMigrationPlan.self
)
```

A diferencia de StreakHub, no borra la base de datos ante un error de
apertura o migración. Un fallo de esquema debe tratarse sin pérdida
silenciosa de datos.

Los repositorios usan `@BGActor` y crean un `ModelContext` por operación.
La app es responsable de su `DependencyInjector` y de convertir los modelos
SwiftData a modelos de dominio.

El almacén local de iOS y el de watchOS son independientes. Si el producto
necesita sincronización, habrá que decidirla explícitamente (CloudKit,
WatchConnectivity u otra) y modelarla como un repositorio/servicio; Nova no
la asume.

## Composition root de la app

El `DependencyInjector` no vive en Nova porque sus fábricas conocen tipos
concretos de la app. Se mantiene el patrón de StreakHub:

```swift
final class DependencyInjector: Sendable {
    static let shared = DependencyInjector()

    private let container: SwiftDataContainer
    private let itemRepository: any ItemRepository

    private init() {
        do {
            container = try SwiftDataContainer(
                schema: Schema(versionedSchema: AppSchemaV1.self),
                migrationPlan: AppMigrationPlan.self
            )
            itemRepository = ItemRepositoryPRO(container: container)
        } catch {
            fatalError("No se pudo abrir SwiftData: \(error)")
        }
    }

    func makeGetItemsUseCase() -> GetItemsUseCase {
        .init(itemRepository: itemRepository)
    }
}
```

## Lo que no entra en Nova

- Features, pantallas, ViewModels concretos, entidades o modelos `@Model`.
- `DependencyInjector`, analítica, notificaciones, hápticos o deep links.
- Toasts, temas, colores o assets.
- Adaptadores de UI específicos (`UIKit` / `AppKit`).

Todo lo que sea específico de plataforma se queda en la app o en un
adaptador de la app que implemente un protocolo del dominio.

## Añadir una feature en una app

1. Definir entidades `Sendable`, protocolo de repositorio y casos de uso en
   el dominio de la app.
2. Implementar el repositorio con SwiftData y `@BGActor`; convertir a dominio
   en la frontera.
3. Registrar las fábricas en el `DependencyInjector` de la app.
4. Crear el `ViewModel<C>` y las vistas; usar `.bind(vm:)` en la vista raíz.
5. Añadir el coordinador y sus rutas tipadas en la capa de presentación.
6. Si cambia el esquema, añadir una nueva `VersionedSchema` y su
   `MigrationStage`; no modificar una versión ya publicada.
7. Testear casos de uso y ViewModels con repositorios dobles.

## Validación

Compila en Swift 6 para ambos SDK de simulador:

```bash
swift build --triple arm64-apple-ios26.0-simulator \
  --sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)"

swift build --triple arm64-apple-watchos26.0-simulator \
  --sdk "$(xcrun --sdk watchsimulator --show-sdk-path)"
```
