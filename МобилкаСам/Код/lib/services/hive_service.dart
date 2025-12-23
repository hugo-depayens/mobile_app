import 'package:hive_flutter/hive_flutter.dart';
import 'package:mobile_clinic/models/user_model.dart';
import 'package:mobile_clinic/models/appointment_model.dart';
import 'package:mobile_clinic/models/prescription_model.dart';
import 'package:mobile_clinic/models/diagnosis_model.dart';
import 'package:mobile_clinic/models/doctor_model.dart';
import 'package:uuid/uuid.dart';

class HiveService {
  static late Box<UserModel> userBox;
  static late Box<DoctorModel> doctorBox;
  static late Box<AppointmentModel> appointmentBox;
  static late Box<PrescriptionModel> prescriptionBox;
  static late Box<DiagnosisModel> diagnosisBox;
  
  static const uuid = Uuid();

  static Future<void> init() async {
    userBox = await Hive.openBox<UserModel>('users');
    doctorBox = await Hive.openBox<DoctorModel>('doctors');
    appointmentBox = await Hive.openBox<AppointmentModel>('appointments');
    prescriptionBox = await Hive.openBox<PrescriptionModel>('prescriptions');
    diagnosisBox = await Hive.openBox<DiagnosisModel>('diagnoses');
    
    await _createInitialData();
  }

  static Future<void> _createInitialData() async {
    if (userBox.isEmpty) {
      final doctor1 = UserModel(
        id: uuid.v4(),
        name: 'Доктор Иванов',
        email: 'doctor1@clinic.ru',
        password: '123456',
        phone: '+7 (999) 123-45-67',
        role: 'doctor',
        createdAt: DateTime.now(),
      );
      
      final doctor2 = UserModel(
        id: uuid.v4(),
        name: 'Доктор Петрова',
        email: 'doctor2@clinic.ru',
        password: '123456',
        phone: '+7 (999) 234-56-78',
        role: 'doctor',
        createdAt: DateTime.now(),
      );
      
      await userBox.put(doctor1.id, doctor1);
      await userBox.put(doctor2.id, doctor2);
      
      final doctorProfile1 = DoctorModel(
        id: uuid.v4(),
        userId: doctor1.id,
        specialization: 'Терапевт',
        experience: '10 лет',
        description: 'Опытный терапевт с многолетним стажем работы',
        workingHours: List.generate(7, (index) => '09:00-18:00'),
      );
      
      final doctorProfile2 = DoctorModel(
        id: uuid.v4(),
        userId: doctor2.id,
        specialization: 'Кардиолог',
        experience: '15 лет',
        description: 'Специалист по заболеваниям сердечно-сосудистой системы',
        workingHours: List.generate(7, (index) => '10:00-19:00'),
      );
      
      await doctorBox.put(doctorProfile1.id, doctorProfile1);
      await doctorBox.put(doctorProfile2.id, doctorProfile2);
    }
  }

  static Future<UserModel?> getUserByEmail(String email) async {
    for (var user in userBox.values) {
      if (user.email == email) {
        return user;
      }
    }
    return null;
  }

  static Future<UserModel?> login(String email, String password) async {
    final user = await getUserByEmail(email);
    if (user != null && user.password == password) {
      return user;
    }
    return null;
  }

  static Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    final user = UserModel(
      id: uuid.v4(),
      name: name,
      email: email,
      password: password,
      phone: phone,
      role: role,
      createdAt: DateTime.now(),
    );
    await userBox.put(user.id, user);
    return user;
  }

  // Doctor methods
  static List<DoctorModel> getAllDoctors() {
    return doctorBox.values.toList();
  }

  static DoctorModel? getDoctorByUserId(String userId) {
    for (var doctor in doctorBox.values) {
      if (doctor.userId == userId) {
        return doctor;
      }
    }
    return null;
  }

  static Future<AppointmentModel> createAppointment({
    required String patientId,
    required String doctorId,
    required DateTime dateTime,
    String? notes,
  }) async {
    final appointment = AppointmentModel(
      id: uuid.v4(),
      patientId: patientId,
      doctorId: doctorId,
      dateTime: dateTime,
      status: 'scheduled',
      notes: notes,
    );
    await appointmentBox.put(appointment.id, appointment);
    return appointment;
  }

  static List<AppointmentModel> getAppointmentsByPatient(String patientId) {
    return appointmentBox.values
        .where((apt) => apt.patientId == patientId)
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  static List<AppointmentModel> getAppointmentsByDoctor(String doctorId) {
    return appointmentBox.values
        .where((apt) => apt.doctorId == doctorId)
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  static Future<PrescriptionModel> createPrescription({
    required String patientId,
    required String doctorId,
    required String appointmentId,
    required List<MedicationItem> medications,
    String? instructions,
  }) async {
    final prescription = PrescriptionModel(
      id: uuid.v4(),
      patientId: patientId,
      doctorId: doctorId,
      appointmentId: appointmentId,
      date: DateTime.now(),
      medications: medications,
      instructions: instructions,
    );
    await prescriptionBox.put(prescription.id, prescription);
    return prescription;
  }

  static List<PrescriptionModel> getPrescriptionsByPatient(String patientId) {
    return prescriptionBox.values
        .where((pres) => pres.patientId == patientId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static Future<DiagnosisModel> createDiagnosis({
    required String patientId,
    required String doctorId,
    required String appointmentId,
    required String diagnosis,
    String? symptoms,
    String? recommendations,
  }) async {
    final diagnosisModel = DiagnosisModel(
      id: uuid.v4(),
      patientId: patientId,
      doctorId: doctorId,
      appointmentId: appointmentId,
      date: DateTime.now(),
      diagnosis: diagnosis,
      symptoms: symptoms,
      recommendations: recommendations,
    );
    await diagnosisBox.put(diagnosisModel.id, diagnosisModel);
    return diagnosisModel;
  }

  static List<DiagnosisModel> getDiagnosesByPatient(String patientId) {
    return diagnosisBox.values
        .where((diag) => diag.patientId == patientId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}

