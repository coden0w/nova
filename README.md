# Nova

Base de arquitectura portable para apps de iOS y watchOS. Nova no es una app
ni una feature: es el paquete Swift con las piezas reutilizables que importan
los proyectos. Los modelos, repositorios, casos de uso y pantallas de cada
producto viven en la app que importa Nova.

## Módulos

| Módulo | Responsabilidad | Depende de |
| --- | --- | --- |
| `NovaCore` | `UseCase<Input, Output>` y el actor global `BGActor` | — |
| `NovaDomain` | `RepositoryError`. La app añade entidades, protocolos y casos de uso | `NovaCore` |
| `NovaData` | `SwiftDataContainer`, genérico: recibe `Schema` y `SchemaMigrationPlan` | `NovaDomain`, `NovaCore` |
| `NovaNav` | `Coordinator` y `CoordinatorImpl` | `NovaCore` |
| `NovaUI` | `ViewModel<C>`, `LifeCycle`, `FetchingState` y extensiones de `View` (`.bind`, `.lifeCycle`, `.onLoad`) | `NovaDomain`, `NovaNav`, `NovaCore` |

```
NovaCore
├── NovaDomain ── NovaData
├── NovaNav ───── NovaUI
└──────────────── NovaUI
```

La app define su propio `DependencyInjector` (patrón de StreakHub): el paquete
no puede conocer features ni implementaciones concretas. Tampoco hay toasts
en la base; cada app decide su feedback visual.

## Uso mínimo en una app

```swift
import NovaUI

final class FooViewModel: ViewModel<FooCoordinatorProtocol> {
    // ...
}

struct FooView: View {
    @StateObject private var viewModel: FooViewModel

    var body: some View {
        content.bind(vm: viewModel)
    }
}
```

## Requisitos y compilación

- Swift 6.4, iOS 26+, watchOS 26+.
- Compilado con Swift 6 estricto.

```bash
# iOS Simulator
swift build \
  --triple arm64-apple-ios26.0-simulator \
  --sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)"

# watchOS Simulator
swift build \
  --triple arm64-apple-watchos26.0-simulator \
  --sdk "$(xcrun --sdk watchsimulator --show-sdk-path)"
```

El detalle de las decisiones y de lo que queda fuera del paquete está en
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
