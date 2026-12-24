// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// The Simul8:Console shell.
///
/// The console has five operator pages: the simulator families (simulator
/// status, scenario picker, seeded-world reset), the message log, the run
/// history, the clock, and the provider config (the per-environment opt-in).
/// One app, one job: operating the simulators.
library;

import 'package:flutter/material.dart';

import 'app_context.dart';
import 'screens/clock_page.dart';
import 'screens/families_page.dart';
import 'screens/message_log_page.dart';
import 'screens/provider_config_page.dart';
import 'screens/runs_page.dart';
import 'theme.dart';

class ConsoleShell extends StatefulWidget {
  const ConsoleShell({super.key});

  @override
  State<ConsoleShell> createState() => _ConsoleShellState();
}

class _ConsoleShellState extends State<ConsoleShell> {
  String _route = 'families';

  Widget _page() {
    switch (_route) {
      case 'families':
        return const FamiliesPage();
      case 'log':
        return const MessageLogPage();
      case 'runs':
        return const RunsPage();
      case 'clock':
        return const ClockPage();
      case 'provider':
        return const ProviderConfigPage();
      default:
        return const FamiliesPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctx = ConsoleScope.of(context);
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 248,
            decoration: const BoxDecoration(
              color: Sentin8Colors.surface,
              border: Border(right: BorderSide(color: Sentin8Colors.border)),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(Sentin8Spacing.lg),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: simul8Accent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: const Text('S8',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              )),
                        ),
                        const SizedBox(width: Sentin8Spacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Simul8:Console',
                                  style: Sentin8Text.bodyMedium
                                      .copyWith(fontWeight: FontWeight.w700)),
                              Text(
                                ctx.runtime.displayName,
                                overflow: TextOverflow.ellipsis,
                                style: Sentin8Text.labelSmall.copyWith(
                                  color: Sentin8Colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Sentin8Colors.border),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                          vertical: Sentin8Spacing.sm),
                      children: [
                        NavItem(
                          icon: Icons.memory_outlined,
                          label: 'Simulators',
                          route: 'families',
                          current: _route,
                          onTap: (r) => setState(() => _route = r),
                        ),
                        NavItem(
                          icon: Icons.receipt_long_outlined,
                          label: 'Message log',
                          route: 'log',
                          current: _route,
                          onTap: (r) => setState(() => _route = r),
                        ),
                        NavItem(
                          icon: Icons.history,
                          label: 'Run history',
                          route: 'runs',
                          current: _route,
                          onTap: (r) => setState(() => _route = r),
                        ),
                        NavItem(
                          icon: Icons.schedule,
                          label: 'Clock',
                          route: 'clock',
                          current: _route,
                          onTap: (r) => setState(() => _route = r),
                        ),
                        NavItem(
                          icon: Icons.settings_suggest_outlined,
                          label: 'Provider config',
                          route: 'provider',
                          current: _route,
                          onTap: (r) => setState(() => _route = r),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: Sentin8Colors.background,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(Sentin8Spacing.xl),
                  child: KeyedSubtree(
                    key: ValueKey(_route),
                    child: _page(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 44,
        decoration: const BoxDecoration(
          color: Sentin8Colors.surface,
          border: Border(top: BorderSide(color: Sentin8Colors.border)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: Sentin8Spacing.lg),
        child: Row(
          children: [
            Text(
              ctx.user?.email ?? '',
              style: Sentin8Text.labelSmall
                  .copyWith(color: Sentin8Colors.textSecondary),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: ctx.signOut,
              icon: const Icon(Icons.logout, size: 16),
              label: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
