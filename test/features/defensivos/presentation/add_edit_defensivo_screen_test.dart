import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/storage/catalog_image_picker.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/storage/photo_storage_provider.dart';
import 'package:polypodium/features/defensivos/domain/defensivo_model.dart';
import 'package:polypodium/features/defensivos/presentation/providers/defensivos_providers.dart';
import 'package:polypodium/features/defensivos/presentation/screens/add_edit_defensivo_screen.dart';
import 'package:polypodium/l10n/app_localizations.dart';

class _FakeDefensivosNotifier extends DefensivosNotifier {
  _FakeDefensivosNotifier(this.saved, this.failures);
  final List<DefensivoModel> saved;

  /// How many of the next saves fail.
  final List<Object> failures;

  @override
  Stream<List<DefensivoModel>> build() => Stream.value(const []);

  @override
  Future<void> save(DefensivoModel defensivo) async {
    saved.add(defensivo);
    if (failures.isNotEmpty) throw failures.removeAt(0);
  }
}

class _FakePhotoStorage extends PhotoStorage {
  final deleted = <String>[];
  var _next = 1;

  @override
  Future<String> savePhoto(File sourceFile) async => '/stored/${_next++}.jpg';

  @override
  Future<void> deletePhoto(String path) async => deleted.add(path);
}

void main() {
  late List<DefensivoModel> saved;
  late _FakePhotoStorage storage;

  final original = DefensivoModel(
    id: 'd1',
    name: 'Óleo de Neem',
    imagePath: '/stored/original.jpg',
    createdAt: DateTime(2026, 1, 1),
  );

  Future<void> pump(WidgetTester tester,
      {DefensivoModel? defensivo, List<Object> failures = const []}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    saved = [];
    storage = _FakePhotoStorage();
    // Outlives the notifier, which is rebuilt while nothing watches it.
    final pending = [...failures];
    await tester.pumpWidget(ProviderScope(
      overrides: [
        defensivosNotifierProvider.overrideWith(
            () => _FakeDefensivosNotifier(saved, pending)),
        photoStorageProvider.overrideWithValue(storage),
        catalogImagePickerProvider.overrideWithValue(() async => '/picked.jpg'),
      ],
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        AddEditDefensivoScreen(defensivo: defensivo)),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> pickImage(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Alterar imagem'));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('leaving without saving keeps the original image',
      (tester) async {
    await pump(tester, defensivo: original);
    await pickImage(tester);
    expect(storage.deleted, isEmpty);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.byType(AddEditDefensivoScreen), findsNothing);
    // Only the copy made for this form goes away.
    expect(storage.deleted, ['/stored/1.jpg']);
  });

  testWidgets('the original image is deleted once the new one is saved',
      (tester) async {
    await pump(tester, defensivo: original);
    await pickImage(tester);
    await pickImage(tester);
    expect(storage.deleted, ['/stored/1.jpg']);

    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(saved.single.imagePath, '/stored/2.jpg');
    expect(storage.deleted, ['/stored/1.jpg', '/stored/original.jpg']);
  });

  testWidgets('a failed save keeps the images, tells why and can be retried',
      (tester) async {
    await pump(tester, failures: [Exception('disk full')]);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Nome do Defensivo *'), 'Neem');
    await pickImage(tester);

    await tester.tap(find.text('Criar defensivo'));
    await tester.pump();
    expect(find.textContaining('Não foi possível salvar'), findsOneWidget);
    expect(storage.deleted, isEmpty);

    await tester.tap(find.text('Criar defensivo'));
    await tester.pumpAndSettle();
    expect(saved, hasLength(2));
    expect(saved.first.id, saved.last.id);
    expect(find.byType(AddEditDefensivoScreen), findsNothing);
  });
}
