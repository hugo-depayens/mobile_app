import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_clinic/models/diagnosis_model.dart';
import 'package:mobile_clinic/models/user_model.dart';
import 'package:mobile_clinic/services/hive_service.dart';

class DiagnosesScreen extends StatefulWidget {
  final UserModel user;

  const DiagnosesScreen({super.key, required this.user});

  @override
  State<DiagnosesScreen> createState() => _DiagnosesScreenState();
}

class _DiagnosesScreenState extends State<DiagnosesScreen> {
  List<DiagnosisModel> _diagnoses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDiagnoses();
  }

  void _loadDiagnoses() {
    setState(() {
      _isLoading = true;
    });

    final diagnoses = HiveService.getDiagnosesByPatient(widget.user.id);

    setState(() {
      _diagnoses = diagnoses;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Диагнозы'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _diagnoses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Нет диагнозов',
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
                    _loadDiagnoses();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _diagnoses.length,
                    itemBuilder: (context, index) {
                      final diagnosis = _diagnoses[index];
                      final doctor = HiveService.userBox.values.firstWhere(
                        (u) => u.id == diagnosis.doctorId,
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
                            Icons.medical_information,
                            color: Colors.orange,
                          ),
                          title: Text(
                            DateFormat('dd.MM.yyyy', 'ru').format(diagnosis.date),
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
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.orange[50],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Диагноз:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: Colors.orange,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          diagnosis.diagnosis,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (diagnosis.symptoms != null &&
                                      diagnosis.symptoms!.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    const Text(
                                      'Симптомы:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      diagnosis.symptoms!,
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                  if (diagnosis.recommendations != null &&
                                      diagnosis.recommendations!.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    const Text(
                                      'Рекомендации:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      diagnosis.recommendations!,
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





