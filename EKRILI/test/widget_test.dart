import 'dart:io';

import 'package:ekrili/main.dart';
import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/di/service_locator/service_locator.dart';
import 'package:ekrili/common/router/app_router.dart';
import 'package:ekrili/features/home/data/model/user_model.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/presentation/screens/marketplace_flow_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
    final tempDirectory = await Directory.systemTemp.createTemp('ekrili_test');
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserModelAdapter());
    }
    await Hive.openBox<UserModel>(StorageService.userBoxName);
    await Hive.openBox<String>('settingsBox');
    await AppRouter.authNotifier.initializeAuth();
  });

  testWidgets('App builds smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: EkriliApp()));
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Booking total updates when the rental slot changes', (
    WidgetTester tester,
  ) async {
    final vehicule = MarketplaceStore.instance.vehicule('demo-3')!;

    await tester.pumpWidget(
      MaterialApp(home: BookingSlotScreen(vehicule: vehicule)),
    );
    await tester.pumpAndSettle();

    expect(find.text('170 DT'), findsOneWidget);
    await tester.tap(find.text('Après-midi'));
    await tester.pumpAndSettle();
    expect(find.text('162 DT'), findsOneWidget);
  });
}
