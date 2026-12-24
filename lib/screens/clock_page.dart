// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// The simulated clock page: read the clock and advance it by a chosen
/// number of seconds, so a sandbox run can exercise time-dependent behaviour.
library;

import 'package:flutter/material.dart';

import '../app_context.dart';
import '../models.dart';
import '../theme.dart';

class ClockPage extends StatefulWidget {
  const ClockPage({super.key});

  @override
  State<ClockPage> createState() => _ClockPageState();
}

class _ClockPageState extends State<ClockPage> {
  Future<SimulatedClock>? _clock;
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
      _clock = client.clock();
    });
  }

  Future<void> _advance(int seconds) async {
    final client = ConsoleScope.of(context).client;
    if (client == null || _busy) return;
    setState(() => _busy = true);
    try {
      final clock = await client.advanceClock(seconds);
      if (!mounted) return;
      setState(() {
        _clock = Future.value(clock);
        _message = 'Advanced by ${seconds}s -> ${clock.now}';
      });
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
        Text('Clock', style: Sentin8Text.headlineMedium),
        const SizedBox(height: Sentin8Spacing.xs),
        Text(
          'The simulated clock the scenarios run against.',
          style: Sentin8Text.bodyMedium.copyWith(color: Sentin8Colors.textSecondary),
        ),
        const SizedBox(height: Sentin8Spacing.lg),
        FutureBuilder<SimulatedClock>(
          future: _clock,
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
            final c = snap.data!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(Sentin8Spacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('now', style: Sentin8Text.labelSmall),
                        Text(c.now, style: Sentin8Text.headlineMedium),
                        const SizedBox(height: Sentin8Spacing.sm),
                        Text(
                          'offset ${c.offsetSeconds}s - ${c.frozen ? 'frozen' : 'running'}',
                          style: Sentin8Text.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Sentin8Spacing.lg),
                Wrap(
                  spacing: Sentin8Spacing.sm,
                  children: [
                    for (final s in [60, 300, 3600, 86400])
                      ElevatedButton(
                        onPressed: _busy ? null : () => _advance(s),
                        child: Text('+${s}s'),
                      ),
                  ],
                ),
                if (_message != null) ...[
                  const SizedBox(height: Sentin8Spacing.md),
                  Text(_message!, style: Sentin8Text.bodyMedium),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
