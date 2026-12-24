# Simul8:Console

**Website: [simul8.sentin8.dev](https://simul8.sentin8.dev/)** - the product
pages, the per-service design of record, and the security model.

The simulator operator console - simulator status, scenario picker, seeded
world, live message log, clock advance, and the per-environment opt-in.

## 1. Summary

Simul8:Console is the operator surface for the Simul8 extension:

- **Simulators** - per-family simulator status and the enable/disable switch;
- **Message log** - every simulated interaction the family service answered;
- **Run history** - the scenarios the control plane carries, scenario
  activation, and the seeded-world reset;
- **Clock** - read the simulated clock and advance it;
- **Provider config** - the per-environment opt-in, rendered from the
  declaration each family service owns.

## 2. Motivation

An extension that simulates the outside world needs a place to operate it:
enable a simulator for an environment, activate a scenario, inspect the
message log, advance the clock. Doing that through raw API calls is hostile to
the operator. Simul8:Console is that surface, and it renders the same pages
the family services declare over SDUI so Sentin8:Dash shows the same state.

## 3. Architecture & High-Level Design

```mermaid
graph TD
    OP["operator"] --> CON["Simul8:Console (Flutter web)"]
    CON -->|"BffApiClient /proxy/control/..."| CTRL["simul8:control"]
    CON -->|"BffApiClient /proxy/cards/..."| C["simul8:cards"]
    CON -->|"BffApiClient /proxy/payments/..."| P["simul8:payments"]
    CON -->|"BffApiClient /proxy/data/..."| D["simul8:data"]
    CON -->|"BffApiClient /proxy/identity/..."| I["simul8:identity"]
    CON -->|"BffApiClient /proxy/mobile|mail|push|pki/..."| F["the other families"]
    BFF["Sentin8:BFF"] -->|"holds the OAuth tokens server-side"| CON
```

Every call goes through the BFF proxy; tokens never reach the client.

## 4. Key Traits and Data Structures

- **`ConsoleClient`**: the typed BFF client over `/proxy/{service}/...` for the
  control plane and each family. Every mutation carries the session's CSRF
  token and a correlation id.
- **`families`**: the family list the console manages (control plus the eight
  protocol families), each with its leaf and its simulator ids.
- **The view models**: `SimulatorRecord`, `ScenarioRecord`, `RunRecord`,
  `SimulatedClock`, `ProviderConfigRecord` and `ProviderDeclaration`.
- **`ConsoleContext`**: runtime context, auth, and the typed client, rebuilt
  with the session's CSRF token on every session change.

## 5. Rationale, Trade-offs, and Alternatives

- **Why the console never hardcodes a family's provider form**: each family
  declares the provider rows it needs (`GET /v1/provider-config`, design
  §4.5(c)), so adding a family needs no console release.
- **Why the transport is injectable**: widget tests drive the whole app
  against a fake transport with no network and no token, the same code path the
  browser runs.
- **Why one shared Flutter package**: the console imports `sentin8-flutter`
  for the theme, BFF client and design system; it does not vendor a theme.

## 6. Internal Implementation & Invariants

- Bootstrap fails closed: an unresolved instance host renders an error
  scaffold, never a guess; not signed in renders the landing page.
- The client is rebuilt when the session changes, so a cached CSRF token never
  outlives its session.
- Every mutation is written through the BFF with the session's CSRF token.
- The provider form renders from the family's declaration, never a hardcoded
  list.

## 7. Unresolved Questions / Future Designs

- The console reads the control plane and family surfaces; a deeper admin
  surface (per-scenario script editing) is deferred to the SDUI pages the
  services declare.
