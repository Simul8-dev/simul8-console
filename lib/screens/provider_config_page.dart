// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// The provider configuration page: the per-environment opt-in.
///
/// A simulator is configured, never assumed. This page renders the provider
/// rows a family service DECLARES (design 4.5(c)) so the operator configures
/// the simulator exactly as they would configure the real outside party - the
/// console never hardcodes a family's form.
library;

import 'package:flutter/material.dart';

import '../app_context.dart';
import '../models.dart';
import '../theme.dart';

class ProviderConfigPage extends StatefulWidget {
  const ProviderConfigPage({super.key});

  @override
  State<ProviderConfigPage> createState() => _ProviderConfigPageState();
}

class _ProviderConfigPageState extends State<ProviderConfigPage> {
  String _family = 'cards';
  Future<List<ProviderDeclaration>>? _declarations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    final client = ConsoleScope.of(context).client;
    if (client == null) return;
    setState(() {
      _declarations = client.declarations(_family);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Provider config', style: Sentin8Text.headlineMedium),
        const SizedBox(height: Sentin8Spacing.xs),
        Text(
          'An environment adopts a simulator by adding the same provider configuration it would add for the real outside party. Each family declares the rows it needs.',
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
        FutureBuilder<List<ProviderDeclaration>>(
          future: _declarations,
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
            final decls = snap.data!;
            if (decls.isEmpty) {
              return Text('This family declares no provider rows.',
                  style: Sentin8Text.bodyMedium);
            }
            return Column(
              children: [
                for (final d in decls)
                  Card(
                    margin: const EdgeInsets.only(bottom: Sentin8Spacing.sm),
                    child: Padding(
                      padding: const EdgeInsets.all(Sentin8Spacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.providerKind, style: Sentin8Text.bodyMedium),
                          const SizedBox(height: Sentin8Spacing.xs),
                          Text(d.description, style: Sentin8Text.bodyMedium),
                          const SizedBox(height: Sentin8Spacing.sm),
                          Text('target: ${d.target}', style: Sentin8Text.labelSmall),
                          Text('keys: ${d.configKeys.join(', ')}',
                              style: Sentin8Text.labelSmall),
                        ],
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
