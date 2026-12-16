# Architecture

PosSwift follows Clean Architecture. Dependencies point inward: presentation depends on domain, and data implements domain interfaces.

```mermaid
flowchart LR
    subgraph Presentation
        P[Pages and widgets]
        C[Riverpod StateNotifier controllers]
    end
    subgraph Domain
        U[Use cases]
        E[Entities and value objects]
        R1[Repository interfaces]
    end
    subgraph Data
        RI[Repository implementations]
        D[Drift DAOs]
        S[Services: printing, licence, backup]
    end
    DB[(SQLite via Drift)]
    P --> C --> U --> R1
    RI -. implements .-> R1
    RI --> D --> DB
    RI --> S
    U --> E
```

## Layers

- **Presentation:** pages, widgets and controllers. Controllers are Riverpod `StateNotifier`s. Pages hold no business rules.
- **Domain:** entities, value objects, repository interfaces and use cases. This layer has no dependency on Flutter or Drift.
- **Data:** repository implementations, Drift tables and DAOs, and device services (receipt printing, licence verification, backups).

## Provider chain

Providers are wired in this order:

1. Data source (DAO or service)
2. Repository implementation
3. Use case
4. Controller (StateNotifier)

Each feature has its own folder under `features/`, with the same four layers.

## Money

All monetary values use a decimal type. They are stored as text in SQLite through a Drift type converter (see `samples/dart/decimal_converter.dart`) and aggregated in SQL or Dart without floating-point arithmetic.

## Offline behaviour

- Local SQLite is the source of truth for sales, stock and reports. Each sale is saved on the device as it happens.
- Licence tokens are signed with Ed25519 and verified on the device with a bundled public key, so entitlement is checked without a network call.
- Server contact is limited to the licence check, catalogue suggestions, push notifications and purchases. Selling never waits for a network request.

## Quality gates

- Static analysis runs before each commit.
- Unit and widget tests cover use cases, repositories and significant screens.
- The feature catalogue is tested against the routes, permissions and plan gates in code.
