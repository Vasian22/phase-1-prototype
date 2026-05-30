import 'package:flutter/material.dart';
import '../../models/patient.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_chart.dart';

class PatientHealthDetailsScreen extends StatefulWidget {
  final String patientId;

  const PatientHealthDetailsScreen({
    super.key,
    required this.patientId,
  });

  @override
  State<PatientHealthDetailsScreen> createState() => _PatientHealthDetailsScreenState();
}

class _PatientHealthDetailsScreenState extends State<PatientHealthDetailsScreen> {
  late Patient _patient;

  @override
  void initState() {
    super.initState();
    final p = MockDataService().getPatientById(widget.patientId);
    if (p == null) {
      throw Exception("Patient not found");
    }
    _patient = p;
  }

  @override
  Widget build(BuildContext context) {
    // Map lists to double lists for charting
    final hrData = _patient.historicalHeartRate.map((e) => e.toDouble()).toList();
    final spo2Data = _patient.historicalSpO2.map((e) => e.toDouble()).toList();
    final stepsData = _patient.historicalSteps.map((e) => e.toDouble()).toList();
    final sleepData = _patient.historicalSleepHours;

    final weekLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final timeLabels = ['9am', '10am', '11am', '12pm', '1pm', '2pm', '3pm', '4pm', '5pm', '6pm', '7pm'];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Smartwatch Vitals'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Patient Demographics Brief Card
              CustomCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(_patient.avatarUrl),
                      backgroundColor: AppTheme.secondaryLight,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _patient.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Smartwatch Device: Synchronized • ${_patient.gender}, ${_patient.age} yrs',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Heart Rate Monitor
              _buildVitalGraphSection(
                title: 'Cardiovascular Pulse (HR)',
                currentValue: '${_patient.heartRate} bpm',
                status: 'Resting Normal',
                color: AppTheme.heartRate,
                icon: Icons.favorite_rounded,
                chart: CustomChart(
                  data: hrData,
                  chartType: 'line',
                  themeColor: AppTheme.heartRate,
                  labels: timeLabels.take(hrData.length).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // SpO2 Monitor
              _buildVitalGraphSection(
                title: 'Blood Oxygen Saturation (SpO2)',
                currentValue: '${_patient.spO2}%',
                status: _patient.spO2 >= 95 ? 'Normal Saturation' : 'Low Saturation',
                color: AppTheme.spO2,
                icon: Icons.opacity_rounded,
                chart: CustomChart(
                  data: spo2Data,
                  chartType: 'line',
                  themeColor: AppTheme.spO2,
                  labels: timeLabels.take(spo2Data.length).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Steps Monitor
              _buildVitalGraphSection(
                title: 'Physical Activity (Steps)',
                currentValue: '${_patient.steps}',
                status: 'Goal: 10,000 steps',
                color: AppTheme.steps,
                icon: Icons.directions_run_rounded,
                chart: CustomChart(
                  data: stepsData,
                  chartType: 'bar',
                  themeColor: AppTheme.steps,
                  labels: weekLabels,
                ),
              ),
              const SizedBox(height: 24),

              // Sleep Monitor
              _buildVitalGraphSection(
                title: 'Sleep Assessment',
                currentValue: '${_patient.sleepHours} hrs',
                status: 'Normal Cycle',
                color: AppTheme.sleep,
                icon: Icons.bedtime_rounded,
                chart: CustomChart(
                  data: sleepData,
                  chartType: 'bar',
                  themeColor: AppTheme.sleep,
                  labels: weekLabels,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVitalGraphSection({
    required String title,
    required String currentValue,
    required String status,
    required Color color,
    required IconData icon,
    required Widget chart,
  }) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                currentValue.split(' ')[0],
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
              if (currentValue.contains(' ')) ...[
                const SizedBox(width: 4),
                Text(
                  currentValue.split(' ')[1],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            'Smartwatch Trend Analysis',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.textLight,
            ),
          ),
          const SizedBox(height: 10),
          chart,
        ],
      ),
    );
  }
}
