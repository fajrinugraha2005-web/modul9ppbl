
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../helpers/pengaturan_helper.dart';

class HalamanPengaturan extends StatefulWidget {
  const HalamanPengaturan({super.key});

  @override
  State<HalamanPengaturan> createState() =>
      _HalamanPengaturanState();
}

class _HalamanPengaturanState extends State<HalamanPengaturan> {
  final _formKey = GlobalKey<FormState>();

  // Controller ambang batas ketinggian air
  final airWaspadaController = TextEditingController();
  final airSiagaController = TextEditingController();

  // Controller ambang batas pergeseran tanah
  final tanahWaspadaController = TextEditingController();
  final tanahSiagaController = TextEditingController();

  // Controller ambang batas curah hujan
  final hujanWaspadaController = TextEditingController();
  final hujanSiagaController = TextEditingController();

  bool sedangMemuat = true;
  bool sedangMenyimpan = false;

  @override
  void initState() {
    super.initState();
    muatPengaturan();
  }

  // READ: Memuat ambang batas dari SharedPreferences
  Future<void> muatPengaturan() async {
    final hasil = await Future.wait<double>([
      PengaturanHelper.muatAmbangBatas(
        PengaturanHelper.airWaspada, 100,
      ),
      PengaturanHelper.muatAmbangBatas(
        PengaturanHelper.airSiaga, 150,
      ),
      PengaturanHelper.muatAmbangBatas(
        PengaturanHelper.tanahWaspada, 10,
      ),
      PengaturanHelper.muatAmbangBatas(
        PengaturanHelper.tanahSiaga, 20,
      ),
      PengaturanHelper.muatAmbangBatas(
        PengaturanHelper.hujanWaspada, 50,
      ),
      PengaturanHelper.muatAmbangBatas(
        PengaturanHelper.hujanSiaga, 100,
      ),
    ]);

    if (!mounted) return;

    setState(() {
      airWaspadaController.text = hasil[0].toString();
      airSiagaController.text = hasil[1].toString();

      tanahWaspadaController.text = hasil[2].toString();
      tanahSiagaController.text = hasil[3].toString();

      hujanWaspadaController.text = hasil[4].toString();
      hujanSiagaController.text = hasil[5].toString();

      sedangMemuat = false;
    });
  }

  // Mengambil nilai angka dari controller
  double ambilNilai(TextEditingController controller) {
    return double.parse(
      controller.text.trim().replaceAll(',', '.'),
    );
  }

  // CREATE / UPDATE: Menyimpan seluruh ambang batas
  Future<void> simpanPengaturan() async {
    if (!_formKey.currentState!.validate()) return;

    final airWaspada = ambilNilai(airWaspadaController);
    final airSiaga = ambilNilai(airSiagaController);

    final tanahWaspada = ambilNilai(tanahWaspadaController);
    final tanahSiaga = ambilNilai(tanahSiagaController);

    final hujanWaspada = ambilNilai(hujanWaspadaController);
    final hujanSiaga = ambilNilai(hujanSiagaController);

    if (airWaspada >= airSiaga ||
        tanahWaspada >= tanahSiaga ||
        hujanWaspada >= hujanSiaga) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nilai Waspada harus lebih kecil dari Siaga',
          ),
        ),
      );
      return;
    }

    setState(() => sedangMenyimpan = true);

    try {
      await PengaturanHelper.simpanAmbangBatas(
        PengaturanHelper.airWaspada, airWaspada,
      );
      await PengaturanHelper.simpanAmbangBatas(
        PengaturanHelper.airSiaga, airSiaga,
      );

      await PengaturanHelper.simpanAmbangBatas(
        PengaturanHelper.tanahWaspada, tanahWaspada,
      );
      await PengaturanHelper.simpanAmbangBatas(
        PengaturanHelper.tanahSiaga, tanahSiaga,
      );

      await PengaturanHelper.simpanAmbangBatas(
        PengaturanHelper.hujanWaspada, hujanWaspada,
      );
      await PengaturanHelper.simpanAmbangBatas(
        PengaturanHelper.hujanSiaga, hujanSiaga,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pengaturan ambang batas berhasil disimpan',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => sedangMenyimpan = false);
      }
    }
  }

  // Widget input ambang batas
  Widget inputAmbangBatas({
    required String label,
    required TextEditingController controller,
    required String satuan,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(r'[0-9,.]'),
        ),
      ],
      decoration: InputDecoration(
        labelText: label,
        suffixText: satuan,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final angka = double.tryParse(
          (value ?? '').trim().replaceAll(',', '.'),
        );

        if (angka == null ||
            !angka.isFinite ||
            angka < 0) {
          return 'Masukkan nilai angka yang valid';
        }

        return null;
      },
    );
  }

  // Bagian pengaturan untuk setiap sensor
  Widget bagianSensor({
    required String judul,
    required IconData ikon,
    required TextEditingController waspada,
    required TextEditingController siaga,
    required String satuan,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ikon, color: Colors.blue),
                const SizedBox(width: 10),
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            inputAmbangBatas(
              label: 'Ambang Waspada',
              controller: waspada,
              satuan: satuan,
            ),
            const SizedBox(height: 14),
            inputAmbangBatas(
              label: 'Ambang Siaga',
              controller: siaga,
              satuan: satuan,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    airWaspadaController.dispose();
    airSiagaController.dispose();

    tanahWaspadaController.dispose();
    tanahSiagaController.dispose();

    hujanWaspadaController.dispose();
    hujanSiagaController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Ambang Batas'),
      ),
      body: sedangMemuat
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Konfigurasi Status Siaga',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Atur batas nilai Waspada dan Siaga '
                    'untuk setiap jenis sensor.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 22),

                  bagianSensor(
                    judul: 'Ketinggian Air',
                    ikon: Icons.water,
                    waspada: airWaspadaController,
                    siaga: airSiagaController,
                    satuan: 'cm',
                  ),

                  bagianSensor(
                    judul: 'Pergeseran Tanah',
                    ikon: Icons.landscape,
                    waspada: tanahWaspadaController,
                    siaga: tanahSiagaController,
                    satuan: 'mm',
                  ),

                  bagianSensor(
                    judul: 'Curah Hujan',
                    ikon: Icons.cloud,
                    waspada: hujanWaspadaController,
                    siaga: hujanSiagaController,
                    satuan: 'mm/jam',
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: sedangMenyimpan
                          ? null
                          : simpanPengaturan,
                      icon: const Icon(Icons.save),
                      label: Text(
                        sedangMenyimpan
                            ? 'Menyimpan...'
                            : 'Simpan Pengaturan',
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
