import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';

/// The time of [date] as the device shows it: the app's language, unless the
/// system asks for the 24-hour clock.
String formatTime(BuildContext context, DateTime date) =>
    TimeOfDay.fromDateTime(date.toLocal()).format(context);

/// Day and time of [date] (see [formatTime]).
String formatDateTime(BuildContext context, DateTime date) =>
    '${DateFormat.yMd(context.l10n.localeName).format(date.toLocal())} '
    '${formatTime(context, date)}';
