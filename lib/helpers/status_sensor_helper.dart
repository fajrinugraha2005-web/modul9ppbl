import '../models/pembacaan_sensor.dart';
import 'pengaturan_helper.dart';

class StatusSensorHelper {

  static Future<String> hitungStatus(
    PembacaanSensor pembacaan,
  ) async {

    String keyWaspada;
    String keySiaga;

    double defaultWaspada;
    double defaultSiaga;

    // Menentukan ambang batas berdasarkan jenis sensor
    switch (pembacaan.jenisSensor) {

      case 'Ketinggian Air':
        keyWaspada = PengaturanHelper.airWaspada;
        keySiaga = PengaturanHelper.airSiaga;
        defaultWaspada = 100;
        defaultSiaga = 150;
        break;

      case 'Pergeseran Tanah':
        keyWaspada = PengaturanHelper.tanahWaspada;
        keySiaga = PengaturanHelper.tanahSiaga;
        defaultWaspada = 10;
        defaultSiaga = 20;
        break;

      case 'Curah Hujan':
        keyWaspada = PengaturanHelper.hujanWaspada;
        keySiaga = PengaturanHelper.hujanSiaga;
        defaultWaspada = 50;
        defaultSiaga = 100;
        break;

      default:
        return 'Tidak diketahui';
    }

    // Membaca ambang batas dari SharedPreferences
    final waspada = await PengaturanHelper.muatAmbangBatas(
      keyWaspada,
      defaultWaspada,
    );

    final siaga = await PengaturanHelper.muatAmbangBatas(
      keySiaga,
      defaultSiaga,
    );

    // Memeriksa konfigurasi ambang batas
    if (waspada >= siaga) {
      return 'Konfigurasi tidak valid';
    }

    // Menghitung status sensor
    if (pembacaan.nilai >= siaga) {
      return 'Siaga';
    } else if (pembacaan.nilai >= waspada) {
      return 'Waspada';
    } else {
      return 'Aman';
    }
  }
  static Future<String> hitungStatusKeseluruhan(
  List<PembacaanSensor> daftar,
) async {

  if (daftar.isEmpty) return 'Belum ada data';

  final terbaruPerSensor = <String, PembacaanSensor>{};

  for (final data in daftar) {
    final sebelumnya = terbaruPerSensor[data.jenisSensor];

    if (sebelumnya == null ||
        data.waktu.isAfter(sebelumnya.waktu)) {
      terbaruPerSensor[data.jenisSensor] = data;
    }
  }

  const prioritas = {
    'Aman': 0,
    'Waspada': 1,
    'Siaga': 2,
  };

  String statusTertinggi = 'Aman';

  for (final data in terbaruPerSensor.values) {
    final status = await hitungStatus(data);

    if ((prioritas[status] ?? 0) >
        (prioritas[statusTertinggi] ?? 0)) {
      statusTertinggi = status;
    }
  }

  return statusTertinggi;
}
}