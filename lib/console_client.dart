// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// Simul8:Console's typed BFF client.
///
/// Every call goes through the BFF proxy: `/proxy/{service}/...` on this
/// environment's BFF, with the session's CSRF token and a correlation id. The
/// console never reaches a service directly (sentin8/DESIGN.md §4.5.5).
library;

import 'bff_transport.dart';
import 'models.dart';

/// The services the console reads and writes.
class ConsoleClient {
  ConsoleClient({
    required String bffBaseUrl,
    String? csrfToken,
    String? correlationId,
    TransportFactory? transport,
  })  : _bffBaseUrl = bffBaseUrl,
        _csrf = csrfToken,
        _correlationId = correlationId,
        _transport = transport ?? defaultTransport;

  final String _bffBaseUrl;
  final String? _csrf;
  final String? _correlationId;
  final TransportFactory _transport;

  BffTransport _svc(String name) => _transport(
        bffBaseUrl: _bffBaseUrl,
        serviceName: name,
        csrfToken: _csrf,
        correlationId: _correlationId,
      );

  List<T> _list<T>(BffResult r, T Function(Map<String, dynamic>) from) {
    if (!r.ok) {
      throw ConsoleException(r.status, '${r.body}');
    }
    final raw = r.body;
    final list = raw is List ? raw : (raw is Map ? (raw['items'] ?? []) : []);
    return (list as List)
        .whereType<Map<String, dynamic>>()
        .map(from)
        .toList();
  }

  // ── control plane ────────────────────────────────────────────────────────

  /// `GET /v1/clock` on the control plane.
  Future<SimulatedClock> clock() async {
    final r = await _svc('control').get('/v1/clock');
    if (!r.ok) throw ConsoleException(r.status, '${r.body}');
    return SimulatedClock.fromJson(
      (r.body as Map).cast<String, dynamic>(),
    );
  }

  /// `POST /v1/clock/advance` on the control plane.
  Future<SimulatedClock> advanceClock(int seconds) async {
    final r = await _svc('control').post('/v1/clock/advance', body: {
      'seconds': seconds,
    });
    if (!r.ok) throw ConsoleException(r.status, '${r.body}');
    return SimulatedClock.fromJson(
      (r.body as Map).cast<String, dynamic>(),
    );
  }

  /// `GET /v1/scenarios` on the control plane.
  Future<List<ScenarioRecord>> scenarios() async {
    final r = await _svc('control').get('/v1/scenarios');
    return _list(r, ScenarioRecord.fromJson);
  }

  /// `POST /v1/scenarios/{id}/activate` on the control plane.
  Future<void> activateScenario(String id) async {
    final r = await _svc('control').post('/v1/scenarios/$id/activate');
    if (!r.ok) throw ConsoleException(r.status, '${r.body}');
  }

  /// `GET /v1/provider-configs` (the environment's opt-in records).
  Future<List<ProviderConfigRecord>> providerConfigs() async {
    final r = await _svc('control').get('/v1/provider-configs');
    return _list(r, ProviderConfigRecord.fromJson);
  }

  /// `POST /v1/reset` on the control plane (reset the seeded world).
  Future<void> reset() async {
    final r = await _svc('control').post('/v1/reset');
    if (!r.ok) throw ConsoleException(r.status, '${r.body}');
  }

  // ── family surfaces ──────────────────────────────────────────────────────

  /// `GET /v1/simulators` on a family service.
  Future<List<SimulatorRecord>> simulators(String family) async {
    final r = await _svc(family).get('/v1/simulators');
    return _list(r, SimulatorRecord.fromJson);
  }

  /// `GET /v1/runs` on a family service (the message log).
  Future<List<RunRecord>> runs(String family) async {
    final r = await _svc(family).get('/v1/runs');
    return _list(r, RunRecord.fromJson);
  }

  /// `POST /v1/simulators/{simulator}/enable` on a family service.
  Future<void> enableSimulator(String family, String simulator) async {
    final r = await _svc(family).post('/v1/simulators/$simulator/enable');
    if (!r.ok) throw ConsoleException(r.status, '${r.body}');
  }

  /// `POST /v1/simulators/{simulator}/disable` on a family service.
  Future<void> disableSimulator(String family, String simulator) async {
    final r = await _svc(family).post('/v1/simulators/$simulator/disable');
    if (!r.ok) throw ConsoleException(r.status, '${r.body}');
  }

  /// `GET /v1/provider-config` on a family service (the declared rows).
  Future<List<ProviderDeclaration>> declarations(String family) async {
    final r = await _svc(family).get('/v1/provider-config');
    if (!r.ok) throw ConsoleException(r.status, '${r.body}');
    final body = (r.body as Map).cast<String, dynamic>();
    final raw = body['declarations'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ProviderDeclaration.fromJson)
        .toList();
  }
}

/// A typed console error.
class ConsoleException implements Exception {
  final int status;
  final String message;

  const ConsoleException(this.status, this.message);

  /// Whether the caller was refused for lack of scope.
  bool get isForbidden => status == 403;

  /// The message an operator should read.
  String get operatorMessage => message;

  @override
  String toString() => 'ConsoleException($status): $message';
}
