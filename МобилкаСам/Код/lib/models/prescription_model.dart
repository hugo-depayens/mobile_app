import 'package:hive/hive.dart';

part 'prescription_model.g.dart';

@HiveType(typeId: 3)
class PrescriptionModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String patientId;

  @HiveField(2)
  String doctorId;

  @HiveField(3)
  String appointmentId;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  List<MedicationItem> medications;

  @HiveField(6)
  String? instructions;

  PrescriptionModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.appointmentId,
    required this.date,
    required this.medications,
    this.instructions,
  });
}

@HiveType(typeId: 4)
class MedicationItem extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String dosage;

  @HiveField(2)
  String frequency;

  @HiveField(3)
  int duration;

  MedicationItem({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
  });
}

