import 'package:shared_preferences/shared_preferences.dart';

class PengaturanHelper {
  PengaturanHelper._();

  // Key untuk setiap ambang batas sensor

  static const String airWaspada = 'air_waspada';
  static const String airSiaga = 'air_siaga';

  static const String tanahWaspada = 'tanah_waspada';
  static const String tanahSiaga = 'tanah_siaga';

  static const String hujanWaspada = 'hujan_waspada';
  static const String hujanSiaga = 'hujan_siaga';

  // Menyimpan ambang batas

  static Future<void> simpanAmbangBatas(
    String key,
    double nilai,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(key, nilai);
  }

  // Membaca ambang batas

  static Future<double> muatAmbangBatas(
    String key,
    double nilaiDefault,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getDouble(key) ?? nilaiDefault;
  }
}