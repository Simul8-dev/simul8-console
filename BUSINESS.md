# Simul8:Console - Business Requirements & Functionality

> Audience: product owners, business analysts, and anyone evaluating what
> Simul8:Console **does for the business**. For architecture read `README.md`;
> for wire-level detail read `DESIGN.md`.

## 1. Business Purpose

- Operate the simulators from one console: enable them, pick scenarios, reset
  the seeded world, inspect the message log, advance the clock.
- Adopt a simulator per environment the same way an operator configures the
  real provider.
- Give the operator the same simulator views Sentin8:Dash shows, from one app.

## 2. Business Scope (What the Service Provides)

| Capability | What it does |
|---|---|
| Simulator status | Lists each family's simulators and their enable switch |
| Scenario picker | Lists the scenarios and activates one |
| Seeded-world reset | Resets an environment's seeded world |
| Message log | Lists every simulated interaction a family service answered |
| Clock | Reads the simulated clock and advances it |
| Provider config | Renders the provider rows each family declares |

### What the service does NOT own

| Concern | Owner |
|---|---|
| Storing the records | simul8:control / each family |
| The OAuth session | Sentin8:BFF |
| The SDUI page definitions | each family service |

## 3. Business Capabilities

| Area | Business rule |
|---|---|
| Fail closed | An unresolved instance renders an error, never a guess |
| Session safety | A cached CSRF token never outlives its session |
| Declared forms | The provider form comes from the family, never hardcoded |

## 4. Business Events

The console emits no domain events of its own; the mutations it issues emit
the services' own events (`simul8:control:scenario:activated`,
`simul8:control:provider:configured`, and each family's simulator enable /
disable events).

## 5. Business Rules & Invariants

1. Every call goes through the BFF proxy.
2. Tokens never reach the client.
3. Bootstrap fails closed.
4. A refusal names the scope that would fix it.

## 6. Target-User Roles & Use Cases

| Persona | Use case |
|---|---|
| Platform operator | Enable a simulator for an environment |
| QA engineer | Activate a scenario and inspect the message log |
| Developer | Advance the clock to exercise a time-dependent flow |

## 7. KPIs / Success Criteria

- An operator can adopt and enable a simulator without an API call.
- A scenario is activated and its message log inspected from one console.

## 8. Dependencies & Reliance on Other Services

| Reliance | Service |
|---|---|
| Proxy and session | Sentin8:BFF |
| Control plane | simul8:control |
| Family surfaces | each simplex:family service |

## 9. Acceptance Criteria

1. Each of the five pages renders its view.
2. A simulator can be enabled and disabled.
3. A scenario can be activated and the seeded world reset.
4. The provider form renders from each family's declaration.

## 10. Open Business Questions

- Which additional operator actions (per-scenario script editing) the business
  needs next.
