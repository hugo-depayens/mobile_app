import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_clinic/models/appointment_model.dart';
import 'package:mobile_clinic/models/user_model.dart';
import 'package:mobile_clinic/services/hive_service.dart';
import 'package:mobile_clinic/screens/appointments/appointment_detail_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  final UserModel user;

  const AppointmentsScreen({super.key, required this.user});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<AppointmentModel> _appointments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  void _loadAppointments() {
    setState(() {
      _isLoading = true;
    });

    final appointments = widget.user.role == 'doctor'
        ? HiveService.getAppointmentsByDoctor(widget.user.id)
        : HiveService.getAppointmentsByPatient(widget.user.id);

    setState(() {
      _appointments = appointments;
      _isLoading = false;
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Записи на приём'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _appointments.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Нет записей',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    _loadAppointments();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _appointments.length,
                    itemBuilder: (context, index) {
                      final appointment = _appointments[index];
                      final doctorUser = widget.user.role == 'doctor'
                          ? null
                          : HiveService.userBox.values.firstWhere(
                              (u) => u.id == appointment.doctorId,
                              orElse: () => UserModel(
                                id: '',
                                name: 'Неизвестно',
                                email: '',
                                password: '',
                                phone: '',
                                role: 'doctor',
                                createdAt: DateTime.now(),
                              ),
                            );
                      final patientUser = widget.user.role == 'patient'
                          ? null
                          : HiveService.userBox.values.firstWhere(
                              (u) => u.id == appointment.patientId,
                              orElse: () => UserModel(
                                id: '',
                                name: 'Неизвестно',
                                email: '',
                                password: '',
                                phone: '',
                                role: 'patient',
                                createdAt: DateTime.now(),
                              ),
                            );

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: () async {
                            final result = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AppointmentDetailScreen(
                                  appointment: appointment,
                                  user: widget.user,
                                ),
                              ),
                            );
                            if (result == true) {
                              _loadAppointments();
                            }
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.user.role == 'doctor'
                                              ? patientUser?.name ?? 'Неизвестно'
                                              : doctorUser?.name ?? 'Неизвестно',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (widget.user.role == 'doctor')
                                          Text(
                                            patientUser?.phone ?? '',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(appointment.status)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _getStatusText(appointment.status),
                                      style: TextStyle(
                                        color: _getStatusColor(appointment.status),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateFormat('dd.MM.yyyy', 'ru')
                                        .format(appointment.dateTime),
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Icon(
                                    Icons.access_time,
                                    size: 16,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateFormat('HH:mm', 'ru')
                                        .format(appointment.dateTime),
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                              if (appointment.notes != null &&
                                  appointment.notes!.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(
                                  appointment.notes!,
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      );
                    },
                  ),
                ),
    );
  }
}

