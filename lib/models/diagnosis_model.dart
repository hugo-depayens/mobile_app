import 'package:hive/hive.dart';

part 'diagnosis_model.g.dart';

@HiveType(typeId: 5)
class DiagnosisModel extends HiveObject {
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
  String diagnosis;

  @HiveField(6)
  String? symptoms;

  @HiveField(7)
  String? recommendations;

  DiagnosisModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.appointmentId,
    required this.date,
    required this.diagnosis,
    this.symptoms,
    this.recommendations,
  });
}





