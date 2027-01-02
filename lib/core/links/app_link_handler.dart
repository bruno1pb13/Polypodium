import 'package:flutter/material.dart';

import '../../features/agenda/presentation/screens/agenda_screen.dart';
import '../../features/plants/domain/plant_model.dart';
import '../../features/plants/presentation/screens/plant_detail_screen.dart';
import '../../features/pots/domain/pot_model.dart';
import '../../features/pots/presentation/screens/pot_detail_screen.dart';
import '../l10n/l10n.dart';
import 'app_link.dart';

/// Looks a plant up in the active workspace.
typedef PlantLookup = Future<PlantModel?> Function(String plantId);

/// Looks a pot up in the active workspace.
typedef PotLookup = Future<PotModel?> Function(String potId);

/// The screen a link to a plant opens.
typedef PlantScreenBuilder = Widget Function(String plantId);

/// The screen a link to a pot opens.
typedef PotScreenBuilder = Widget Function(String potId);

Widget _plantDetail(String plantId) => PlantDetailScreen(plantId: plantId);

Widget _potDetail(String potId) => PotDetailScreen(potId: potId);

/// Opens the links that launch or reach the running app: home-screen widget
/// taps (agenda, plant) and plant or pot labels scanned with the system camera.
class AppLinkHandler {
  AppLinkHandler(this.navigatorKey, this.findPlant, this.findPot,
      {this.plantScreen = _plantDetail, this.potScreen = _potDetail});

  final GlobalKey<NavigatorState> navigatorKey;
  final PlantLookup findPlant;
  final PotLookup findPot;
  final PlantScreenBuilder plantScreen;
  final PotScreenBuilder potScreen;

  void handle(Uri? uri, {bool retry = true}) {
    final link = AppLink.parse(uri);
    if (link == null ||
        link.type == AppLinkType.water ||
        link.type == AppLinkType.refresh) {
      return;
    }
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      // App launched by the link: the navigator exists after the first frame.
      if (retry) {
        WidgetsBinding.instance
            .addPostFrameCallback((_) => handle(uri, retry: false));
      }
      return;
    }
    if (link.type == AppLinkType.agenda) {
      navigator.push(MaterialPageRoute(builder: (_) => const AgendaScreen()));
    } else {
      _openLabel(navigator, link, findPlant, findPot, plantScreen, potScreen);
    }
  }
}

/// Opens the plant or pot of [link] when it exists in the active workspace;
/// otherwise says so in a snack bar.
Future<void> _openLabel(
  NavigatorState navigator,
  AppLink link,
  PlantLookup findPlant,
  PotLookup findPot,
  PlantScreenBuilder plantScreen,
  PotScreenBuilder potScreen,
) async {
  final potId = link.potId;
  final bool found;
  if (potId != null) {
    final pot = await findPot(potId);
    found = pot != null && pot.deletedAt == null;
  } else {
    final plant = await findPlant(link.plantId!);
    found = plant != null && plant.deletedAt == null;
  }
  if (!navigator.mounted) return;
  if (!found) {
    final l10n = AppLocalizations.of(navigator.context);
    _showMessage(navigator,
        potId != null ? l10n.labelPotNotFound : l10n.labelPlantNotFound);
    return;
  }
  navigator.push(MaterialPageRoute(
      builder: (_) =>
          potId != null ? potScreen(potId) : plantScreen(link.plantId!)));
}

/// Opens the plant or pot a code read by the in-app scanner points to.
Future<void> openScannedLabel(
  NavigatorState navigator,
  String code,
  PlantLookup findPlant,
  PotLookup findPot, {
  PlantScreenBuilder plantScreen = _plantDetail,
  PotScreenBuilder potScreen = _potDetail,
}) async {
  final link = AppLink.tryParse(code);
  if (link == null ||
      (link.type != AppLinkType.plant && link.type != AppLinkType.pot)) {
    _showMessage(
        navigator, AppLocalizations.of(navigator.context).labelScanInvalid);
    return;
  }
  await _openLabel(
      navigator, link, findPlant, findPot, plantScreen, potScreen);
}

void _showMessage(NavigatorState navigator, String message) {
  ScaffoldMessenger.maybeOf(navigator.context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
