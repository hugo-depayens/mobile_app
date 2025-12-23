import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_clinic/models/appointment_model.dart';
import 'package:mobile_clinic/models/user_model.dart';
import 'package:mobile_clinic/services/hive_service.dart';
import 'package:mobile_clinic/screens/prescriptions/create_prescription_screen.dart';
import 'package:mobile_clinic/screens/diagnoses/create_diagnosis_screen.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final AppointmentModel appointment;
  final UserModel user;

  const AppointmentDetailScreen({
    super.key,
    required this.appointment,
    required this.user,
  });

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final isDoctor = widget.user.role == 'doctor';
    final patientUser = isDoctor
        ? HiveService.userBox.values.firstWhere(
            (u) => u.id == widget.appointment.patientId,
            orElse: () => UserModel(
              id: '',
              name: 'Неизвестно',
              email: '',
              password: '',
              phone: '',
              role: 'patient',
              createdAt: DateTime.now(),
            ),
          )
        : null;

    final doctorUser = !isDoctor
        ? HiveService.userBox.values.firstWhere(
            (u) => u.id == widget.appointment.doctorId,
            orElse: () => UserModel(
              id: '',
              name: 'Неизвестно',
              email: '',
              password: '',
              phone: '',
              role: 'doctor',
              createdAt: DateTime.now(),
            ),
          )
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали записи'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isDoctor
                          ? 'Пациент: ${patientUser?.name ?? "Неизвестно"}'
                          : 'Врач: ${doctorUser?.name ?? "Неизвестно"}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isDoctor && patientUser != null) ...[
                      const SizedBox(height: 8),
                      Text('Телефон: ${patientUser.phone}'),
                      Text('Email: ${patientUser.email}'),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('dd.MM.yyyy', 'ru')
                              .format(widget.appointment.dateTime),
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('HH:mm', 'ru')
                              .format(widget.appointment.dateTime),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(widget.appointment.status)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getStatusText(widget.appointment.status),
                        style: TextStyle(
                          color: _getStatusColor(widget.appointment.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (widget.appointment.notes != null &&
                        widget.appointment.notes!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Заметки:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(widget.appointment.notes!),
                    ],
                  ],
                ),
              ),
            ),
            if (isDoctor && widget.appointment.status == 'scheduled') ...[
              const SizedBox(height: 24),
              const Text(
                'Действия',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.medication, color: Colors.green),
                  title: const Text('Выписать рецепт'),
                  subtitle: const Text('Создать рецепт для пациента'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CreatePrescriptionScreen(
                          appointment: widget.appointment,
                          patient: patientUser!,
                        ),
                      ),
                    );
                    if (result == true && mounted) {
                      Navigator.of(context).pop(true);
                    }
                  },
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.medical_information, color: Colors.orange),
                  title: const Text('Поставить диагноз'),
                  subtitle: const Text('Добавить диагноз и рекомендации'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CreateDiagnosisScreen(
                          appointment: widget.appointment,
                          patient: patientUser!,
                        ),
                      ),
                    );
                    if (result == true && mounted) {
                      Navigator.of(context).pop(true);
                    }
                  },
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.blue),
                  title: const Text('Завершить приём'),
                  subtitle: const Text('Отметить приём как завершённый'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    widget.appointment.status = 'completed';
                    widget.appointment.save();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Приём завершён'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.of(context).pop(true);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'scheduled':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'scheduled':
        return 'Запланировано';
      case 'completed':
        return 'Завершено';
      case 'cancelled':
        return 'Отменено';
      default:
        return status;
    }
  }
}

