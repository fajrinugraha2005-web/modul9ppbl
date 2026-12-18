import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/pembacaan_sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';
import '../helpers/status_sensor_helper.dart';

import 'tambah_pembacaan_page.dart';
import 'halaman_riwayat_sensor.dart';
import 'halaman_pengaturan.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Color warnaStatus(String status) {
    switch (status) {
      case 'Aman':
        return Colors.green;
      case 'Waspada':
        return Colors.orange;
      case 'Siaga':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget indikatorStatus(String status) {
    final warna = warnaStatus(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: warna.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(color: warna, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget kartuSensor({
    required List<PembacaanSensor> data,
    required String jenis,
    required String satuan,
    required IconData ikon,
    required Color warna,
  }) {
    final daftar = data.where((item) => item.jenisSensor == jenis).toList()
      ..sort((a, b) => b.waktu.compareTo(a.waktu));

    final terbaru = daftar.isEmpty ? null : daftar.first;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: warna.withAlpha(30),
                  child: Icon(ikon, color: warna),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    jenis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (terbaru == null)
                  indikatorStatus('Belum ada data')
                else
                  FutureBuilder<String>(
                    future: StatusSensorHelper.hitungStatus(terbaru),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      }

                      return indikatorStatus(
                        snapshot.data ?? 'Tidak diketahui',
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              terbaru == null
                  ? '--'
                  : '${terbaru.nilai % 1 == 0 ? terbaru.nilai.toStringAsFixed(0) : terbaru.nilai.toStringAsFixed(1)} $satuan',
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              terbaru == null
                  ? 'Belum ada pembacaan sensor'
                  : 'Lokasi: ${terbaru.lokasiPos}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            if (terbaru != null)
              Text(
                'Waktu: ${terbaru.waktu.toLocal().toString().split(".").first}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AIoT Monitoring',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Peringatan Dini Bencana', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pengaturan Ambang Batas',
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HalamanPengaturan(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Riwayat Sensor',
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HalamanRiwayatSensor(),
                ),
              );
            },
          ),
          BlocBuilder<PembacaanSensorCubit, List<PembacaanSensor>>(
            builder: (context, data) {
              if (data.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: indikatorStatus('Belum ada data'),
                );
              }

              return FutureBuilder<String>(
                future: StatusSensorHelper.hitungStatusKeseluruhan(data),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.only(right: 16),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: indikatorStatus(snapshot.data!),
                  );
                },
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TambahPembacaanPage(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Data'),
      ),
      body: BlocBuilder<PembacaanSensorCubit, List<PembacaanSensor>>(
        builder: (context, data) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Dashboard Pemantauan',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Pantau kondisi sensor pada titik rawan bencana.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),

              kartuSensor(
                data: data,
                jenis: 'Ketinggian Air',
                satuan: 'cm',
                ikon: Icons.water,
                warna: Colors.blue,
              ),

              kartuSensor(
                data: data,
                jenis: 'Pergeseran Tanah',
                satuan: 'mm',
                ikon: Icons.landscape,
                warna: Colors.brown,
              ),

              kartuSensor(
                data: data,
                jenis: 'Curah Hujan',
                satuan: 'mm/jam',
                ikon: Icons.cloud,
                warna: Colors.indigo,
              ),
            ],
          );
        },
      ),
    );
  }
}
