import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_clinic/models/prescription_model.dart';
import 'package:mobile_clinic/models/user_model.dart';
import 'package:mobile_clinic/services/hive_service.dart';

class PrescriptionsScreen extends StatefulWidget {
  final UserModel user;

  const PrescriptionsScreen({super.key, required this.user});

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen> {
  List<PrescriptionModel> _prescriptions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPrescriptions();
  }

  void _loadPrescriptions() {
    setState(() {
      _isLoading = true;
    });

    final prescriptions = HiveService.getPrescriptionsByPatient(widget.user.id);

    setState(() {
      _prescriptions = prescriptions;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Рецепты'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _prescriptions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.medication_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Нет рецептов',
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
                    _loadPrescriptions();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _prescriptions.length,
                    itemBuilder: (context, index) {
                      final prescription = _prescriptions[index];
                      final doctor = HiveService.userBox.values.firstWhere(
                        (u) => u.id == prescription.doctorId,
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

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ExpansionTile(
                          leading: Icon(
                            Icons.medication,
                            color: Colors.green,
                          ),
                          title: Text(
                            'Рецепт от ${DateFormat('dd.MM.yyyy', 'ru').format(prescription.date)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text('Врач: ${doctor.name}'),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Лекарства:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ...prescription.medications.map((med) {
                                    return Card(
                                      color: Colors.green[50],
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              med.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text('Дозировка: ${med.dosage}'),
                                            Text('Частота: ${med.frequency}'),
                                            Text(
                                              'Длительность: ${med.duration} дней',
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                  if (prescription.instructions != null &&
                                      prescription.instructions!.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    const Text(
                                      'Инструкции:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      prescription.instructions!,
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}





