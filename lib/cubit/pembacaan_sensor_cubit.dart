import 'package:flutter_bloc/flutter_bloc.dart';

import '../helpers/hive_helper.dart';
import '../models/pembacaan_sensor.dart';

class PembacaanSensorCubit extends Cubit<List<PembacaanSensor>> {
  PembacaanSensorCubit() : super([]);

  // READ: Memuat seluruh riwayat sensor
  Future<void> muatData() async {
    final daftar = HiveHelper.box.values.toList();

    // Mengurutkan data dari terbaru
    daftar.sort(
      (a, b) => b.waktu.compareTo(a.waktu),
    );

    emit(daftar);
  }

  // CREATE: Menambahkan pembacaan sensor
  Future<void> tambahPembacaan(
    PembacaanSensor pembacaan,
  ) async {
    await HiveHelper.box.put(
      pembacaan.id,
      pembacaan,
    );

    await muatData();
  }

  // UPDATE: Mengoreksi nilai sensor
  Future<void> ubahNilai(
    String id,
    double nilaiBaru,
  ) async {
    final data = HiveHelper.box.get(id);

    if (data == null) return;

    data.nilai = nilaiBaru;

    await data.save();

    await muatData();
  }

  // DELETE: Menghapus pembacaan sensor
  Future<void> hapusPembacaan(String id) async {
    await HiveHelper.box.delete(id);

    await muatData();
  }
}