
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'helpers/hive_helper.dart';
import 'cubit/pembacaan_sensor_cubit.dart';
import 'pages/dashboard_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveHelper.init();

  runApp(const AiotApp());
}

class AiotApp extends StatelessWidget {
  const AiotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PembacaanSensorCubit()..muatData(),
      child: MaterialApp(
        title: 'AIoT Peringatan Dini Bencana',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const DashboardPage(),
      ),
    );
  }
}
