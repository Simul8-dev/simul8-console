# Simul8:Console - Detailed Design Document

## 1. Scope & Context

Simul8:Console is the operator app for the Simul8 extension. It renders the
simulator control surface (status, scenario picker, seeded-world reset, message
log, clock, provider config) and delegates every read and write to the
services through Sentin8:BFF.

It explicitly does NOT own:

| Concern | Owner |
|---|---|
| Storing simulators, scenarios, runs, provider configs | simul8:control / each family |
| Hosting the OAuth session | Sentin8:BFF |
| The SDUI page definitions | each family service |

### System Context

```mermaid
graph TD
    OP["operator"] --> CON["Simul8:Console"]
    CON -->|"BffApiClient"| BFF["Sentin8:BFF"]
    BFF --> CTRL["simul8:control"]
    BFF --> FAM["simul8:mobile|mail|push|pki|identity|cards|payments|data"]
```

## 2. Runtime Architecture

```mermaid
graph TD
    subgraph "simul8-console"
        M["main.dart"] --> A["app.dart (bootstrap)"]
        A --> CTX["ConsoleContext"]
        CTX --> C["ConsoleClient"]
        C --> T["BffTransport"]
        SHELL["ConsoleShell"] --> P1["FamiliesPage"]
        SHELL --> P2["MessageLogPage"]
        SHELL --> P3["RunsPage"]
        SHELL --> P4["ClockPage"]
        SHELL --> P5["ProviderConfigPage"]
        P1 --> CTX
        P2 --> CTX
        P3 --> CTX
        P4 --> CTX
        P5 --> CTX
    end
```

### Request lifecycle - loading a family's simulators

```mermaid
sequenceDiagram
    participant Op as operator
    participant Con as Simul8:Console
    participant BFF as Sentin8:BFF
    participant Card as simul8:cards
    Op->>Con: open Simulators page
    Con->>BFF: GET /proxy/cards/v1/simulators
    BFF->>Card: GET /v1/simulators (with the session token)
    Card-->>BFF: [simulators]
    BFF-->>Con: 200 [...]
    Con-->>Op: render status + enable switches
```

## 3. Data Model

The console holds no persistent store; it renders the control plane's records
(`control.simulators`, `control.scenarios`, `control.runs`,
`control.env_provider_configs`) and each family's simulator state.

## 4. API Surface

Every call is a BFF proxy call on `/proxy/{service}/...`:

| Page | Calls |
|---|---|
| Simulators | `GET /v1/simulators`, `POST /v1/simulators/{id}/enable|disable` |
| Message log | `GET /v1/runs` |
| Run history | `GET /v1/scenarios`, `POST /v1/scenarios/{id}/activate`, `POST /v1/reset` |
| Clock | `GET /v1/clock`, `POST /v1/clock/advance` |
| Provider config | `GET /v1/provider-config` (per family), `GET /v1/provider-configs` |

## 5. Cross-Cutting Concerns

- **AuthN/AuthZ**: the BFF holds the OAuth tokens server-side; the console
  never sees them. Every mutation is written through the BFF with the
  session's CSRF token.
- **Bootstrap fails closed**: an unresolved instance host renders an error
  scaffold.
- **Four-state rendering**: loading, empty, refused and failed each render
  their own state so a refusal names the scope that would fix it.

## 6. Failure Modes & Recovery

- A failed bootstrap renders the error scaffold, never a blank page.
- A refused read (403) names the scope that would fix it.
- A failed write surfaces the error message to the operator.

## 7. Concurrency & Performance Model

Reads are `FutureBuilder`-driven; a page reload re-issues its read. No shared
mutable state beyond the single `ConsoleContext`.

## 8. Invariants, Insecure-Defaults Rejected, Unsafe Rationale

1. The client is rebuilt when the session changes.
2. No token ever reaches the console's own memory beyond the BFF session
   cookie/CSRF.
3. The provider form renders from the family's declaration.

## 9. Testing Strategy

Widget tests drive the whole app through an injected fake transport
(`TransportFactory`), the same code path the browser runs. The analyzer runs
clean of errors and warnings.

## 10. Open Questions

- Per-scenario script editing is deferred to the SDUI pages the family services
  declare.
