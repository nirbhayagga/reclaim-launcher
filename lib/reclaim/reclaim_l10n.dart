/*
 * Reclaim Launcher
 * Copyright (C) 2026  Nirbhay Aggarwal
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';

/// The fork's strings live in upstream's ARB files under `reclaim*` keys, so they are translated
/// with the rest (untranslated ones fall back to English when the files are generated). Widget
/// tests that mount a bare MaterialApp have no localizations, so they get English too.
AppLocalizations reclaimL10n(BuildContext context) => AppLocalizations.of(context) ?? AppLocalizationsEn();
