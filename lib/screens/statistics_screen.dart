// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Map<String, int> _statistics = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final stats = await DatabaseHelper.instance.getStatistics();
    setState(() {
      _statistics = stats;
      _isLoading = false;
    });
  }

  double _getCompletionPercentage() {
    final total = _statistics['total'] ?? 0;
    final completed = _statistics['completed'] ?? 0;

    if (total == 0) return 0;
    return (completed / total) * 100;
  }

  @override
  Widget build(BuildContext context) {
    final completionPercentage = _getCompletionPercentage();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStatistics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Text(
                              'Tingkat Penyelesaian',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 120,
                                    height: 120,
                                    child: CircularProgressIndicator(
                                      value: completionPercentage / 100,
                                      strokeWidth: 12,
                                      backgroundColor: Colors.grey.shade200,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        completionPercentage >= 75
                                            ? Colors.green
                                            : completionPercentage >= 50
                                            ? Colors.orange
                                            : Colors.red,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${completionPercentage.toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              '${_statistics['completed']} dari ${_statistics['total']} tugas selesai',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Detail Statistik',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildStatCard(
                      icon: Icons.assignment,
                      title: 'Total Tugas',
                      value: _statistics['total'].toString(),
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 12),
                    _buildStatCard(
                      icon: Icons.check_circle,
                      title: 'Tugas Selesai',
                      value: _statistics['completed'].toString(),
                      color: Colors.green,
                    ),
                    const SizedBox(height: 12),
                    _buildStatCard(
                      icon: Icons.pending,
                      title: 'Tugas Belum Selesai',
                      value: _statistics['incomplete'].toString(),
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    _buildStatCard(
                      icon: Icons.priority_high,
                      title: 'Prioritas Tinggi',
                      value: _statistics['highPriority'].toString(),
                      color: Colors.red,
                    ),
                    const SizedBox(height: 20),
                    if (_statistics['total']! > 0)
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Motivasi',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _getMotivationalMessage(completionPercentage),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMotivationalMessage(double percentage) {
    if (percentage == 100) {
      return 'Luar biasa! Semua tugas telah selesai! Pertahankan!';
    } else if (percentage >= 75) {
      return 'Kerja yang bagus! Sedikit lagi untuk menyelesaikan semua!';
    } else if (percentage >= 50) {
      return 'Sudah setengah jalan! Terus semangat!';
    } else if (percentage >= 25) {
      return 'Terus maju! Setiap langkah kecil adalah kemajuan!';
    } else {
      return 'Ayo mulai! Jangan males mulu!';
    }
  }
}
