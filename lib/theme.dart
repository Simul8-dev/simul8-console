// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-License-Identifier: Apache-2.0

/// Simul8:Console theme - a re-export of the Sentin8 design system.
///
/// The console does not own colours. Every value comes from `sentin8`, so a
/// tenant's branding resolution and the WCAG floor are the platform's job.
library;

import 'package:flutter/material.dart';

export 'package:sentin8/sentin8.dart'
    show
        Sentin8Colors,
        Sentin8ColorsDark,
        Sentin8Spacing,
        Sentin8Text,
        GlassPanel,
        sentin8Theme,
        sentin8DarkTheme,
        sentin8ThemeForContext,
        sentin8DarkThemeForContext,
        NavItem;

/// The simul8 accent used when a tenant sets none.
const simul8Accent = Color(0xFF7C5CBF);
