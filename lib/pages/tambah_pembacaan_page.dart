import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/pembacaan_sensor.dart';
import '../cubit/pembacaan_sensor_cubit.dart';

class TambahPembacaanPage extends StatefulWidget {
  const TambahPembacaanPage({super.key});

  @override
  State<TambahPembacaanPage> createState() =>
      _TambahPembacaanPageState();
}

class _TambahPembacaanPageState
    extends State<TambahPembacaanPage> {

  final _formKey = GlobalKey<FormState>();

  final controllerNilai = TextEditingController();
  final controllerLokasi = TextEditingController();

  String jenisSensor = 'Ketinggian Air';

  final daftarSensor = [
    'Ketinggian Air',
    'Pergeseran Tanah',
    'Curah Hujan',
  ];

  @override
  void dispose() {
    controllerNilai.dispose();
    controllerLokasi.dispose();
    super.dispose();
  }

  Future<void> simpanPembacaan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final nilai = double.parse(
      controllerNilai.text.replaceAll(',', '.'),
    );

    final pembacaan = PembacaanSensor(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      jenisSensor: jenisSensor,
      nilai: nilai,
      lokasiPos: controllerLokasi.text.trim(),
      waktu: DateTime.now(),
    );

    await context
        .read<PembacaanSensorCubit>()
        .tambahPembacaan(pembacaan);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pembacaan sensor berhasil disimpan'),
      ),
    );

    Navigator.pop(context);
  }

  String satuanSensor() {
    switch (jenisSensor) {
      case 'Ketinggian Air':
        return 'cm';
      case 'Pergeseran Tanah':
        return 'mm';
      case 'Curah Hujan':
        return 'mm/jam';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Pembacaan Sensor'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'Input Data Sensor',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Masukkan hasil pembacaan sensor dari pos pemantauan.',
              ),

              const SizedBox(height: 25),

              // Jenis Sensor
              const Text(
                'Jenis Sensor',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: jenisSensor,

                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.sensors),
                ),

                items: daftarSensor.map((sensor) {
                  return DropdownMenuItem(
                    value: sensor,
                    child: Text(sensor),
                  );
                }).toList(),

                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      jenisSensor = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              // Nilai Sensor
              const Text(
                'Nilai Pembacaan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: controllerNilai,

                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),

                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[0-9,.]'),
                  ),
                ],

                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.analytics),
                  hintText: 'Masukkan nilai sensor',
                  suffixText: satuanSensor(),
                ),

                validator: (value) {
                  final angka = double.tryParse(
                    (value ?? '').replaceAll(',', '.'),
                  );

                  if (angka == null ||
                      !angka.isFinite ||
                      angka < 0) {
                    return 'Masukkan nilai angka yang valid';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Lokasi Pos
              const Text(
                'Lokasi Pos Pemantauan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: controllerLokasi,

                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                  hintText: 'Contoh: Pos Pemantauan Sungai A',
                ),

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Lokasi pos harus diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                  onPressed: simpanPembacaan,

                  icon: const Icon(Icons.save),

                  label: const Text(
                    'Simpan Pembacaan',
                    style: TextStyle(fontSize: 16),
                  ),

                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}