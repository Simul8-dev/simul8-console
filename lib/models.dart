// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// Simul8:Console's view models over the control plane and family surfaces.
library;

/// One simulator record from a family's management surface.
class SimulatorRecord {
  final String simulator;
  final bool enabled;
  final String? activeScenario;

  const SimulatorRecord({
    required this.simulator,
    required this.enabled,
    this.activeScenario,
  });

  factory SimulatorRecord.fromJson(Map<String, dynamic> j) => SimulatorRecord(
        simulator: (j['simulator'] ?? '') as String,
        enabled: (j['enabled'] ?? false) as bool,
        activeScenario: j['active_scenario'] as String?,
      );
}

/// One scenario record.
class ScenarioRecord {
  final String id;
  final String family;
  final String simulator;
  final String name;
  final String description;

  const ScenarioRecord({
    required this.id,
    required this.family,
    required this.simulator,
    required this.name,
    required this.description,
  });

  factory ScenarioRecord.fromJson(Map<String, dynamic> j) => ScenarioRecord(
        id: (j['id'] ?? '') as String,
        family: (j['family'] ?? '') as String,
        simulator: (j['simulator'] ?? '') as String,
        name: (j['name'] ?? '') as String,
        description: (j['description'] ?? '') as String,
      );
}

/// One run-log record (a simulated interaction).
class RunRecord {
  final String id;
  final String simulator;
  final String outcome;
  final String createdAt;

  const RunRecord({
    required this.id,
    required this.simulator,
    required this.outcome,
    required this.createdAt,
  });

  factory RunRecord.fromJson(Map<String, dynamic> j) => RunRecord(
        id: (j['id'] ?? '') as String,
        simulator: (j['simulator'] ?? '') as String,
        outcome: (j['outcome'] ?? '') as String,
        createdAt: (j['created_at'] ?? '') as String,
      );
}

/// The simulated clock.
class SimulatedClock {
  final String now;
  final int offsetSeconds;
  final bool frozen;

  const SimulatedClock({
    required this.now,
    required this.offsetSeconds,
    required this.frozen,
  });

  factory SimulatedClock.fromJson(Map<String, dynamic> j) => SimulatedClock(
        now: (j['now'] ?? '') as String,
        offsetSeconds: (j['offset_seconds'] ?? 0) as int,
        frozen: (j['frozen'] ?? false) as bool,
      );
}

/// One provider-config declaration from a family service.
class ProviderDeclaration {
  final String providerKind;
  final List<String> configKeys;
  final String target;
  final String description;

  const ProviderDeclaration({
    required this.providerKind,
    required this.configKeys,
    required this.target,
    required this.description,
  });

  factory ProviderDeclaration.fromJson(Map<String, dynamic> j) =>
      ProviderDeclaration(
        providerKind: (j['provider_kind'] ?? '') as String,
        configKeys: ((j['config_keys'] ?? []) as List).cast<String>(),
        target: (j['target'] ?? '') as String,
        description: (j['description'] ?? '') as String,
      );
}

/// One provider-config record (an environment's opt-in).
class ProviderConfigRecord {
  final String family;
  final String providerKind;
  final bool enabled;

  const ProviderConfigRecord({
    required this.family,
    required this.providerKind,
    required this.enabled,
  });

  factory ProviderConfigRecord.fromJson(Map<String, dynamic> j) =>
      ProviderConfigRecord(
        family: (j['family'] ?? '') as String,
        providerKind: (j['provider_kind'] ?? '') as String,
        enabled: (j['enabled'] ?? false) as bool,
      );
}

/// One family service the console talks to (its BFF proxy leaf).
class FamilyService {
  final String leaf;
  final String label;
  final List<String> simulators;

  const FamilyService({
    required this.leaf,
    required this.label,
    required this.simulators,
  });
}

/// The families the console manages, in display order.
const List<FamilyService> families = [
  FamilyService(
    leaf: 'control',
    label: 'Control plane',
    simulators: [],
  ),
  FamilyService(
    leaf: 'mobile',
    label: 'Mobile',
    simulators: ['gsm-modem', 'smsc', 'sms-aggregator'],
  ),
  FamilyService(
    leaf: 'mail',
    label: 'Mail',
    simulators: ['smtp-relay', 'webhook'],
  ),
  FamilyService(
    leaf: 'push',
    label: 'Push',
    simulators: ['apns', 'fcm'],
  ),
  FamilyService(
    leaf: 'pki',
    label: 'PKI',
    simulators: ['acme-ca', 'dns-provider'],
  ),
  FamilyService(
    leaf: 'identity',
    label: 'Identity',
    simulators: ['oidc-idp', 'saml-idp'],
  ),
  FamilyService(
    leaf: 'cards',
    label: 'Cards',
    simulators: [
      'iso8583',
      'iso20022-card',
      'debit-rail',
      'wallet-token',
      'scheme',
    ],
  ),
  FamilyService(
    leaf: 'payments',
    label: 'Payments',
    simulators: [
      'sepa-credit-transfer',
      'sepa-instant',
      'fedwire',
      'swift-agi',
    ],
  ),
  FamilyService(
    leaf: 'data',
    label: 'Data',
    simulators: ['mdoc-verifier', 'watchlist-feed', 'collateral-feed'],
  ),
];
