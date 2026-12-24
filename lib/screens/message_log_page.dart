// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// The live message log: the run records a family service wrote for the
/// simulated interactions it answered.
library;

import 'package:flutter/material.dart';

import '../app_context.dart';
import '../models.dart';
import '../theme.dart';

class MessageLogPage extends StatefulWidget {
  const MessageLogPage({super.key});

  @override
  State<MessageLogPage> createState() => _MessageLogPageState();
}

class _MessageLogPageState extends State<MessageLogPage> {
  String _family = 'cards';
  Future<List<RunRecord>>? _runs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    final client = ConsoleScope.of(context).client;
    if (client == null) return;
    setState(() {
      _runs = client.runs(_family);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Message log', style: Sentin8Text.headlineMedium),
        const SizedBox(height: Sentin8Spacing.xs),
        Text(
          'Every simulated interaction the family service answered, newest first.',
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
        const SizedBox(height: Sentin8Spacing.md),
        FutureBuilder<List<RunRecord>>(
          future: _runs,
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
            final runs = snap.data!;
            if (runs.isEmpty) {
              return Text('No simulated interactions recorded yet.',
                  style: Sentin8Text.bodyMedium);
            }
            return Column(
              children: [
                for (final run in runs)
                  Card(
                    margin: const EdgeInsets.only(bottom: Sentin8Spacing.sm),
                    child: ListTile(
                      title: Text(run.simulator, style: Sentin8Text.bodyMedium),
                      subtitle: Text('${run.outcome} - ${run.createdAt}',
                          style: Sentin8Text.labelSmall),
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
