import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/agenda_postponements.dart';

/// Keeps the postponed agenda tasks on this device, like the snoozed
/// notifications: they say when this person means to do it, not when the
/// plant needs it, so they don't sync.
class AgendaPostponementsStore {
  AgendaPostponementsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'agenda_postponements';

  AgendaPostponements load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return const AgendaPostponements();
    try {
      return AgendaPostponements.fromJson(jsonDecode(raw));
    } on FormatException {
      return const AgendaPostponements();
    }
  }

  Future<void> save(AgendaPostponements postponements) =>
      _prefs.setString(_key, jsonEncode(postponements.toJson()));
}
