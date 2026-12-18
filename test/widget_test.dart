import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:iot_peringatan_dini_hive/main.dart';
import 'package:iot_peringatan_dini_hive/models/pembacaan_sensor.dart';

late Directory testDirectory;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    testDirectory = await Directory.systemTemp.createTemp();

    Hive.init(testDirectory.path);

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PembacaanSensorAdapter());
    }

    await Hive.openBox<PembacaanSensor>(
      'pembacaanSensorBox',
    );
  });

  tearDownAll(() async {
    await Hive.close();
    await testDirectory.delete(recursive: true);
  });

  testWidgets('Dashboard berhasil ditampilkan', (tester) async {
    await tester.pumpWidget(const AiotApp());

    await tester.pumpAndSettle();

    expect(
      find.text('Dashboard Pemantauan'),
      findsOneWidget,
    );
  });
}