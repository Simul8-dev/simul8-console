# Simul8:Console - the operator console

The operator surface for the extension: simulator status, the scenario picker,
the seeded world, the live message log, the simulated clock, and the
per-environment provider opt-in.

## What it demonstrates

- **The provider config renders from a declaration.** Each family service
  declares the provider rows it needs (`GET /v1/provider-config`), so adding a
  family needs no console release and no hardcoded form.
- **Every call rides the BFF proxy.** Tokens never reach the client; each
  mutation carries the session's CSRF token and a correlation id.
- **The console and Sentin8:Dash agree.** The family services publish the same
  SDUI pages, so an operator sees the same simulator state from either surface.
- **Enablement is one switch, audited.** Turning a simulator on for an
  environment is an operator action recorded like any other mutation.

## Who it serves

| Role | What they do in the console |
|---|---|
| Developer | Enable a simulator, pick a scene, read the message log |
| QA / test engineer | Reset the seeded world, advance the clock, replay a run |
| Operator | Configure the per-environment provider rows and enable state |
| Solutions engineer | Drive a full business flow live in a demo |

## What it never does

- It never holds an OAuth token; the BFF does.
- It never invents a family's provider form - the family declares it.
- It never answers a protocol request; the family services do.

## Full documentation

- [Architecture (DDD)](design)
- [Business rules (BRD)](business)
- [Security](security)
- [Overview (repo README)](/docs/reference/console/)
