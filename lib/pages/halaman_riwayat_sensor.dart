
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/pembacaan_sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';
import '../helpers/status_sensor_helper.dart';

class HalamanRiwayatSensor extends StatelessWidget {
  const HalamanRiwayatSensor({super.key});

  // UPDATE: Dialog untuk mengoreksi nilai sensor
  Future<void> ubahPembacaan(
    BuildContext context,
    PembacaanSensor data,
  ) async {
    final controller = TextEditingController(
      text: data.nilai.toString(),
    );

    final hasil = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Koreksi Pembacaan'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Nilai pembacaan baru',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text,
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (hasil == null || !context.mounted) return;

    final nilaiBaru = double.tryParse(
      hasil.trim().replaceAll(',', '.'),
    );

    if (nilaiBaru == null ||
        !nilaiBaru.isFinite ||
        nilaiBaru < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nilai yang valid'),
        ),
      );
      return;
    }

    await context.read<PembacaanSensorCubit>().ubahNilai(
      data.id,
      nilaiBaru,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pembacaan berhasil dikoreksi'),
      ),
    );
  }

  // Menampilkan indikator status
  Widget tampilStatus(PembacaanSensor data) {
    return FutureBuilder<String>(
      future: StatusSensorHelper.hitungStatus(data),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          );
        }

        final status = snapshot.data!;

        Color warna;

        switch (status) {
          case 'Aman':
            warna = Colors.green;
            break;
          case 'Waspada':
            warna = Colors.orange;
            break;
          case 'Siaga':
            warna = Colors.red;
            break;
          default:
            warna = Colors.grey;
        }

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: warna.withAlpha(30),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: warna,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Sensor'),
      ),
      body: BlocBuilder<
          PembacaanSensorCubit,
          List<PembacaanSensor>
      >(
        builder: (context, daftarSensor) {
          if (daftarSensor.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada riwayat sensor',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () {
              return context
                  .read<PembacaanSensorCubit>()
                  .muatData();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: daftarSensor.length,
              itemBuilder: (context, index) {
                final data = daftarSensor[index];

                String satuan;

                switch (data.jenisSensor) {
                  case 'Ketinggian Air':
                    satuan = 'cm';
                    break;
                  case 'Pergeseran Tanah':
                    satuan = 'mm';
                    break;
                  case 'Curah Hujan':
                    satuan = 'mm/jam';
                    break;
                  default:
                    satuan = '';
                }

                return Dismissible(
                  key: ValueKey(data.id),
                  direction: DismissDirection.endToStart,

                  // Konfirmasi sebelum menghapus
                  confirmDismiss: (_) async {
                    return await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) {
                        return AlertDialog(
                          title: const Text('Hapus Pembacaan?'),
                          content: Text(
                            'Data ${data.jenisSensor} di ${data.lokasiPos} '
                            'akan dihapus secara permanen.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(
                                  dialogContext,
                                  false,
                                );
                              },
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(
                                  dialogContext,
                                  true,
                                );
                              },
                              child: const Text(
                                'Hapus',
                                style: TextStyle(
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ) ?? false;
                  },

                  // DELETE: Menghapus satu pembacaan
                  onDismissed: (_) {
                    context
                        .read<PembacaanSensorCubit>()
                        .hapusPembacaan(data.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Pembacaan berhasil dihapus',
                        ),
                      ),
                    );
                  },

                  background: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.only(right: 20),
                    alignment: Alignment.centerRight,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),

                  child: Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  data.jenisSensor,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              tampilStatus(data),
                            ],
                          ),

                          const SizedBox(height: 14),

                          Text(
                            '${data.nilai} $satuan',
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text('Lokasi: ${data.lokasiPos}'),

                          const SizedBox(height: 4),

                          Text(
                            'Waktu: ${data.waktu.toLocal()}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),

                          const Divider(height: 24),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                ubahPembacaan(context, data);
                              },
                              icon: const Icon(Icons.edit),
                              label: const Text('Koreksi Nilai'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
