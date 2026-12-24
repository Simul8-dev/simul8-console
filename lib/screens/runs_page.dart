// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// The run history and seeded-world reset page.
library;

import 'package:flutter/material.dart';

import '../app_context.dart';
import '../models.dart';
import '../theme.dart';

class RunsPage extends StatefulWidget {
  const RunsPage({super.key});

  @override
  State<RunsPage> createState() => _RunsPageState();
}

class _RunsPageState extends State<RunsPage> {
  Future<List<ScenarioRecord>>? _scenarios;
  Future<List<ProviderConfigRecord>>? _configs;
  String? _message;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    final client = ConsoleScope.of(context).client;
    if (client == null) return;
    setState(() {
      _scenarios = client.scenarios();
      _configs = client.providerConfigs();
    });
  }

  Future<void> _activate(ScenarioRecord s) async {
    final client = ConsoleScope.of(context).client;
    if (client == null || _busy) return;
    setState(() => _busy = true);
    try {
      await client.activateScenario(s.id);
      if (!mounted) return;
      setState(() => _message = 'Activated ${s.name}');
    } catch (e) {
      if (!mounted) return;
      setState(() => _message = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final client = ConsoleScope.of(context).client;
    if (client == null || _busy) return;
    setState(() => _busy = true);
    try {
      await client.reset();
      if (!mounted) return;
      setState(() => _message = 'Seeded world reset');
    } catch (e) {
      if (!mounted) return;
      setState(() => _message = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Run history', style: Sentin8Text.headlineMedium),
        const SizedBox(height: Sentin8Spacing.xs),
        Text(
          'The scenarios the control plane carries, and the seeded-world reset.',
          style: Sentin8Text.bodyMedium.copyWith(color: Sentin8Colors.textSecondary),
        ),
        const SizedBox(height: Sentin8Spacing.lg),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _busy ? null : _reset,
              icon: const Icon(Icons.restart_alt, size: 16),
              label: const Text('Reset seeded world'),
            ),
            const SizedBox(width: Sentin8Spacing.sm),
            if (_message != null)
              Text(_message!, style: Sentin8Text.bodyMedium),
          ],
        ),
        const SizedBox(height: Sentin8Spacing.lg),
        FutureBuilder<List<ScenarioRecord>>(
          future: _scenarios,
          builder: (context, snap) {
            if (snap.hasError) {
              return Text('Could not load scenarios: ${snap.error}',
                  style: Sentin8Text.bodyMedium);
            }
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final scenarios = snap.data!;
            if (scenarios.isEmpty) {
              return Text('No scenarios defined yet.', style: Sentin8Text.bodyMedium);
            }
            return Column(
              children: [
                for (final s in scenarios)
                  Card(
                    margin: const EdgeInsets.only(bottom: Sentin8Spacing.sm),
                    child: ListTile(
                      title: Text(s.name, style: Sentin8Text.bodyMedium),
                      subtitle: Text('${s.family}/${s.simulator} - ${s.description}',
                          style: Sentin8Text.labelSmall),
                      trailing: TextButton(
                        onPressed: _busy ? null : () => _activate(s),
                        child: const Text('Activate'),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: Sentin8Spacing.lg),
        FutureBuilder<List<ProviderConfigRecord>>(
          future: _configs,
          builder: (context, snap) {
            if (!snap.hasData || snap.data!.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Provider opt-ins', style: Sentin8Text.bodyMedium),
                const SizedBox(height: Sentin8Spacing.sm),
                for (final c in snap.data!)
                  Text('${c.family}: ${c.providerKind} (${c.enabled ? 'enabled' : 'disabled'})',
                      style: Sentin8Text.labelSmall),
              ],
            );
          },
        ),
      ],
    );
  }
}
