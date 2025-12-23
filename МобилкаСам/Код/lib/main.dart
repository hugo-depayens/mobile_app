import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mobile_clinic/models/user_model.dart';
import 'package:mobile_clinic/models/appointment_model.dart';
import 'package:mobile_clinic/models/prescription_model.dart';
import 'package:mobile_clinic/models/diagnosis_model.dart';
import 'package:mobile_clinic/models/doctor_model.dart';
import 'package:mobile_clinic/screens/splash_screen.dart';
import 'package:mobile_clinic/services/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(AppointmentModelAdapter());
  Hive.registerAdapter(PrescriptionModelAdapter());
  Hive.registerAdapter(MedicationItemAdapter());
  Hive.registerAdapter(DiagnosisModelAdapter());
  Hive.registerAdapter(DoctorModelAdapter());
  
  await HiveService.init();
  
  runApp(const MobileClinicApp());
}

class MobileClinicApp extends StatelessWidget {
  const MobileClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Мобильная Клиника',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ru', 'RU'),
        Locale('en', 'US'),
      ],
      locale: const Locale('ru', 'RU'),
      home: const SplashScreen(),
    );
  }
}

