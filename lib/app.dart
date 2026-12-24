// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// Simul8:Console root widget.
///
/// Bootstrap order, and each step fails closed:
///
/// 1. `fetchRuntimeContext` resolves the instance from the origin. An unknown
///    host is an error scaffold, never a guess.
/// 2. The BFF session is checked. Not signed in renders the SDK landing page.
/// 3. Only then is the typed client built, with the session's CSRF token.
///
/// A test can inject a fake transport, in which case steps 1 and 2 still run
/// against whatever the harness serves - the browser path is the only path.
library;

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import 'app_context.dart';
import 'bff_transport.dart';
import 'console_shell.dart';

class ConsoleApp extends StatefulWidget {
  /// Injected by tests; production leaves it null for the real BFF client.
  final TransportFactory? transport;

  /// Injected by tests to skip the network bootstrap.
  final AppRuntimeContext? runtimeOverride;

  /// Injected by tests to skip session resolution.
  final BffAuthProvider? authOverride;

  const ConsoleApp({
    super.key,
    this.transport,
    this.runtimeOverride,
    this.authOverride,
  });

  @override
  State<ConsoleApp> createState() => _ConsoleAppState();
}

class _ConsoleAppState extends State<ConsoleApp> {
  ConsoleContext? _ctx;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final runtime = widget.runtimeOverride ??
          await fetchRuntimeContext(
            appBaseUrl: '',
            logPrefix: 'Simul8',
          );
      final ctx = widget.authOverride != null
          ? ConsoleContext(
              runtime: runtime,
              auth: widget.authOverride!,
              transport: widget.transport,
            )
          : await createConsoleContext(runtime, transport: widget.transport);
      if (!mounted) return;
      setState(() {
        _ctx = ctx;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return themedApp(
        title: 'Simul8:Console',
        runtime: widget.runtimeOverride,
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (_error != null || _ctx == null) {
      return themedApp(
        title: 'Simul8:Console',
        runtime: widget.runtimeOverride,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text('Simul8:Console could not start:\n${_error ?? 'unknown error'}'),
            ),
          ),
        ),
      );
    }
    return ConsoleScope(
      context: _ctx!,
      child: themedApp(
        title: 'Simul8:Console',
        runtime: _ctx!.runtime,
        home: const ConsoleShell(),
      ),
    );
  }
}
