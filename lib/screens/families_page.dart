// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// The simulator families page: per-family simulator status, the enable and
/// disable switches, and the seeded-world reset.
library;

import 'package:flutter/material.dart';

import '../app_context.dart';
import '../models.dart';
import '../theme.dart';

class FamiliesPage extends StatefulWidget {
  const FamiliesPage({super.key});

  @override
  State<FamiliesPage> createState() => _FamiliesPageState();
}

class _FamiliesPageState extends State<FamiliesPage> {
  String _family = 'cards';
  Future<List<SimulatorRecord>>? _sims;
  String? _message;
  bool _busy = false;

  FamilyService get _service =>
      families.firstWhere((f) => f.leaf == _family, orElse: () => families[1]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    final client = ConsoleScope.of(context).client;
    if (client == null) return;
    setState(() {
      _sims = client.simulators(_family);
    });
  }

  Future<void> _toggle(SimulatorRecord sim) async {
    final client = ConsoleScope.of(context).client;
    if (client == null || _busy) return;
    setState(() => _busy = true);
    try {
      if (sim.enabled) {
        await client.disableSimulator(_family, sim.simulator);
      } else {
        await client.enableSimulator(_family, sim.simulator);
      }
      if (!mounted) return;
      setState(() => _message = '${sim.simulator} ${sim.enabled ? 'disabled' : 'enabled'}');
      _load();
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
        Text('Simulators', style: Sentin8Text.headlineMedium),
        const SizedBox(height: Sentin8Spacing.xs),
        Text(
          'Every simulator family this environment can adopt. Enable a simulator to let it answer its environment provider configuration.',
          style: Sentin8Text.bodyMedium.copyWith(color: Sentin8Colors.textSecondary),
        ),
        const SizedBox(height: Sentin8Spacing.lg),
        Wrap(
          spacing: Sentin8Spacing.sm,
          runSpacing: Sentin8Spacing.sm,
          children: [
            for (final f in families.where((f) => f.simulators.isNotEmpty))
              ChoiceChip(
                label: Text(f.label),
                selected: _family == f.leaf,
                onSelected: (_) {
                  setState(() => _family = f.leaf);
                  _load();
                },
              ),
          ],
        ),
        if (_message != null) ...[
          const SizedBox(height: Sentin8Spacing.md),
          Text(_message!, style: Sentin8Text.bodyMedium),
        ],
        const SizedBox(height: Sentin8Spacing.md),
        FutureBuilder<List<SimulatorRecord>>(
          future: _sims,
          builder: (context, snap) {
            if (snap.hasError) {
              return Text('Could not load: ${snap.error}', style: Sentin8Text.bodyMedium);
            }
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final sims = snap.data!;
            if (sims.isEmpty) {
              return Text('No simulators reported for ${_service.label} yet.',
                  style: Sentin8Text.bodyMedium);
            }
            return Column(
              children: [
                for (final sim in sims)
                  Card(
                    margin: const EdgeInsets.only(bottom: Sentin8Spacing.sm),
                    child: ListTile(
                      title: Text(sim.simulator, style: Sentin8Text.bodyMedium),
                      subtitle: Text(sim.activeScenario ?? 'no active scenario',
                          style: Sentin8Text.labelSmall),
                      trailing: Switch(
                        value: sim.enabled,
                        onChanged: _busy ? null : (_) => _toggle(sim),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
