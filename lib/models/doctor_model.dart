import 'package:hive/hive.dart';

part 'doctor_model.g.dart';

@HiveType(typeId: 1)
class DoctorModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String specialization;

  @HiveField(3)
  String experience;

  @HiveField(4)
  String description;

  @HiveField(5)
  String imageUrl;

  @HiveField(6)
  List<String> workingHours;

  DoctorModel({
    required this.id,
    required this.userId,
    required this.specialization,
    required this.experience,
    required this.description,
    this.imageUrl = '',
    required this.workingHours,
  });
}

