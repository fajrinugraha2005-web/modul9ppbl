import 'package:hive_flutter/hive_flutter.dart';

import '../models/pembacaan_sensor.dart';

class HiveHelper {
  // Singleton
  HiveHelper._();

  // Nama Box
  static const String namaBoxPembacaan =
      'pembacaanSensorBox';

  // Inisialisasi Hive
  static Future<void> init() async {
    await Hive.initFlutter();

    // Registrasi Adapter
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PembacaanSensorAdapter());
    }

    // Membuka Box
    await Hive.openBox<PembacaanSensor>(
      namaBoxPembacaan,
    );
  }

  // Mengakses Box
  static Box<PembacaanSensor> get box =>
      Hive.box<PembacaanSensor>(namaBoxPembacaan);
}