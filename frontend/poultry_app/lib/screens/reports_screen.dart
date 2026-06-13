import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/download_helper.dart';
import '../services/report_service.dart';
import '../theme/app_colors.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late Future<Map<String, dynamic>> _reportData;
  late Future<Map<String, dynamic>> _summaryData;
  String _selectedReportType = 'daily';
  String _selectedDate = DateTime.now().toIso8601String().split('T').first;
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    _loadReportData();
    _loadSummaryData();
  }

  void _loadReportData() {
    setState(() {
      if (_selectedReportType == 'daily') {
        _reportData = ReportService.getDailyReport(_selectedDate);
      } else if (_selectedReportType == 'weekly') {
        _reportData = ReportService.getWeeklyReport();
      } else {
        _reportData = ReportService.getMonthlyReport(_selectedYear, _selectedMonth);
      }
    });
  }

  void _loadSummaryData() {
    setState(() {
      _summaryData = ReportService.getSummary();
    });
  }

  Future<void> _downloadReport(String format) async {
    try {
      final result = await ReportService.downloadReport(
        reportType: _selectedReportType,
        format: format,
        date: _selectedReportType == 'daily' ? _selectedDate : null,
        year: _selectedReportType == 'monthly' ? _selectedYear : null,
        month: _selectedReportType == 'monthly' ? _selectedMonth : null,
      );

      if (!mounted) return;
      if (kIsWeb) {
        saveFile(result.bytes, result.filename);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${kIsWeb ? 'Downloaded' : 'Received'} ${result.bytes.length} bytes as ${result.filename}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to download report: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _reportData,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Unable to load report data.',
              style: const TextStyle(color: AppColors.danger),
            ),
          );
        }

        final report = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reports',
                        style: TextStyle(
                          color: AppColors.primaryGreen,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Generate daily, weekly, or monthly farm reports.',
                        style: TextStyle(color: AppColors.mutedText),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _downloadReport('pdf'),
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: const Text('Export PDF'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _downloadReport('excel'),
                  icon: const Icon(Icons.table_chart_rounded),
                  label: const Text('Export Excel'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildReportControls(),
            const SizedBox(height: 24),
            FutureBuilder<Map<String, dynamic>>(
              future: _summaryData,
              builder: (context, summarySnapshot) {
                if (summarySnapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (summarySnapshot.hasError) {
                  return const Text('Unable to load report summary.');
                }
                return _ReportTopSummary(summary: summarySnapshot.data!);
              },
            ),
            const SizedBox(height: 24),
            _ReportSummary(report: report),
          ],
        );
      },
    );
  }

  Widget _buildReportControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _ReportTypeButton(
              label: 'Daily',
              selected: _selectedReportType == 'daily',
              onTap: () {
                _selectedReportType = 'daily';
                _loadReportData();
              },
            ),
            _ReportTypeButton(
              label: 'Weekly',
              selected: _selectedReportType == 'weekly',
              onTap: () {
                _selectedReportType = 'weekly';
                _loadReportData();
              },
            ),
            _ReportTypeButton(
              label: 'Monthly',
              selected: _selectedReportType == 'monthly',
              onTap: () {
                _selectedReportType = 'monthly';
                _loadReportData();
              },
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (_selectedReportType == 'daily')
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Report date',
                    hintText: 'YYYY-MM-DD',
                  ),
                  keyboardType: TextInputType.datetime,
                  controller: TextEditingController(text: _selectedDate),
                  onChanged: (value) {
                    _selectedDate = value;
                  },
                  onSubmitted: (_) => _loadReportData(),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _loadReportData,
                child: const Text('Load'),
              ),
            ],
          )
        else if (_selectedReportType == 'monthly')
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Year',
                  ),
                  keyboardType: TextInputType.number,
                  controller: TextEditingController(text: _selectedYear.toString()),
                  onChanged: (value) {
                    _selectedYear = int.tryParse(value) ?? _selectedYear;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Month',
                  ),
                  keyboardType: TextInputType.number,
                  controller: TextEditingController(text: _selectedMonth.toString()),
                  onChanged: (value) {
                    _selectedMonth = int.tryParse(value) ?? _selectedMonth;
                  },
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _loadReportData,
                child: const Text('Load'),
              ),
            ],
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }
}

class _ReportTypeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ReportTypeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: selected ? AppColors.primaryGreen : AppColors.iconBackground,
        foregroundColor: selected ? Colors.white : AppColors.primaryGreen,
      ),
      child: Text(label),
    );
  }
}

class _ReportSummary extends StatelessWidget {
  final Map<String, dynamic> report;

  const _ReportSummary({required this.report});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: AppColors.cardBackground,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary',
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _ReportMetric(label: 'Type', value: report['report_type'] as String? ?? ''),
          const SizedBox(height: 8),
          _ReportMetric(
            label: 'Period',
            value: report['period'] as String? ??
                '${report['period_start'] ?? ''} - ${report['period_end'] ?? ''}',
          ),
          const SizedBox(height: 8),
          _ReportMetric(
            label: 'Eggs Total',
            value: '${report['eggs_total'] ?? 0}',
          ),
          const SizedBox(height: 8),
          _ReportMetric(
            label: 'Feed Stock (kg)',
            value: '${report['feed_stock_kg'] ?? 0}',
          ),
          const SizedBox(height: 8),
          _ReportMetric(
            label: 'Feed Purchased (kg)',
            value: '${report['feed_purchased_kg'] ?? 0}',
          ),
          const SizedBox(height: 16),
          if (report['egg_daily_breakdown'] != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily Egg Breakdown',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 180,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (report['egg_daily_breakdown'] as List<dynamic>)
                              .map((entry) => (entry as Map<String, dynamic>)['eggs'] as int)
                              .fold<int>(0, (prev, value) => value > prev ? value : prev)
                              .toDouble() + 5,
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              final entries = report['egg_daily_breakdown'] as List<dynamic>;
                              if (index < 0 || index >= entries.length) return const SizedBox.shrink();
                              final item = entries[index] as Map<String, dynamic>;
                              final date = item['date'] as String;
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  date.split('-').sublist(1).join('/'),
                                  style: const TextStyle(fontSize: 10, color: AppColors.mutedText),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(
                        (report['egg_daily_breakdown'] as List<dynamic>).length,
                        (index) {
                          final item = (report['egg_daily_breakdown'] as List<dynamic>)[index] as Map<String, dynamic>;
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: (item['eggs'] as int).toDouble(),
                                color: AppColors.primaryGreen,
                                width: 18,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _ReportMetric extends StatelessWidget {
  final String label;
  final String value;

  const _ReportMetric({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.mutedText)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _ReportTopSummary extends StatelessWidget {
  final Map<String, dynamic> summary;

  const _ReportTopSummary({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _SummaryCard(label: 'Total Birds', value: '${summary['total_birds'] ?? 0}'),
        _SummaryCard(label: 'Total Batches', value: '${summary['total_batches'] ?? 0}'),
        _SummaryCard(label: 'Total Eggs', value: '${summary['total_eggs'] ?? 0}'),
        _SummaryCard(label: 'Feed Stock', value: '${summary['total_feed_kg']?.toStringAsFixed(1) ?? '0.0'} kg'),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: AppColors.primaryGreen, fontSize: 18, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
