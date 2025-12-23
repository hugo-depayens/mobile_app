import 'package:flutter/material.dart';
import 'package:mobile_clinic/models/appointment_model.dart';
import 'package:mobile_clinic/models/user_model.dart';
import 'package:mobile_clinic/services/auth_service.dart';
import 'package:mobile_clinic/services/hive_service.dart';

class CreateDiagnosisScreen extends StatefulWidget {
  final AppointmentModel appointment;
  final UserModel patient;

  const CreateDiagnosisScreen({
    super.key,
    required this.appointment,
    required this.patient,
  });

  @override
  State<CreateDiagnosisScreen> createState() => _CreateDiagnosisScreenState();
}

class _CreateDiagnosisScreenState extends State<CreateDiagnosisScreen> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosisController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _recommendationsController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _diagnosisController.dispose();
    _symptomsController.dispose();
    _recommendationsController.dispose();
    super.dispose();
  }

  Future<void> _saveDiagnosis() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final user = await AuthService.getCurrentUser();
    if (user == null) return;

    await HiveService.createDiagnosis(
      patientId: widget.patient.id,
      doctorId: user.id,
      appointmentId: widget.appointment.id,
      diagnosis: _diagnosisController.text.trim(),
      symptoms: _symptomsController.text.isEmpty
          ? null
          : _symptomsController.text.trim(),
      recommendations: _recommendationsController.text.isEmpty
          ? null
          : _recommendationsController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Диагноз успешно создан!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Поставить диагноз'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Пациент: ${widget.patient.name}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Диагноз *',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _diagnosisController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Введите диагноз',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите диагноз';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Симптомы (необязательно)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _symptomsController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Опишите симптомы пациента',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Рекомендации (необязательно)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _recommendationsController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Добавьте рекомендации по лечению',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveDiagnosis,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Сохранить диагноз',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}





