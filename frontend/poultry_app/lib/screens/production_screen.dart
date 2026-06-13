import 'package:flutter/material.dart';

import '../models/egg_production.dart';
import '../services/egg_production_service.dart';
import '../theme/app_colors.dart';
import '../widgets/production_chart.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  late Future<_ProductionData> _productionData;

  @override
  void initState() {
    super.initState();
    _refreshProductionData();
  }

  void _refreshProductionData() {
    _productionData = _loadProductionData();
  }

  Future<_ProductionData> _loadProductionData() async {
    final weekly = await EggProductionService.getWeeklyProduction();
    final monthly = await EggProductionService.getMonthlyReport();
    final history = await EggProductionService.getHistory();
    return _ProductionData(weekly: weekly, monthly: monthly, history: history);
  }

  Future<void> _showAddProductionDialog() async {
    final dateController = TextEditingController(
      text: DateTime.now().toIso8601String().split('T').first,
    );
    final eggsController = TextEditingController();
    var errorText = '';

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Egg Production'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dateController,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  hintText: 'YYYY-MM-DD',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                keyboardType: TextInputType.number,
                controller: eggsController,
                decoration: const InputDecoration(labelText: 'Eggs Count'),
              ),
              if (errorText.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    errorText,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final date = DateTime.parse(dateController.text.trim());
                  final eggsCount = int.parse(eggsController.text.trim());
                  await EggProductionService.createProduction(date, eggsCount);
                  if (!mounted) return;
                  Navigator.of(this.context).pop();
                  setState(() {
                    _refreshProductionData();
                  });
                } catch (_) {
                  errorText = 'Please enter a valid date and eggs count.';
                  setState(() {});
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditProductionDialog(EggProduction production) async {
    final dateController = TextEditingController(
      text: production.date.toIso8601String().split('T').first,
    );
    final eggsController = TextEditingController(
      text: production.eggsCount.toString(),
    );
    var errorText = '';

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Egg Production'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dateController,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  hintText: 'YYYY-MM-DD',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                keyboardType: TextInputType.number,
                controller: eggsController,
                decoration: const InputDecoration(labelText: 'Eggs Count'),
              ),
              if (errorText.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    errorText,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final date = DateTime.parse(dateController.text.trim());
                  final eggsCount = int.parse(eggsController.text.trim());
                  await EggProductionService.updateProduction(
                    production.id,
                    date,
                    eggsCount,
                  );
                  if (!mounted) return;
                  Navigator.of(this.context).pop();
                  setState(() {
                    _refreshProductionData();
                  });
                } catch (_) {
                  errorText = 'Please enter a valid date and eggs count.';
                  setState(() {});
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDeleteProduction(EggProduction production) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Production Record'),
          content: Text(
            'Delete the production record for ${production.date.toIso8601String().split('T').first}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await EggProductionService.deleteProduction(production.id);
      if (!mounted) return;
      setState(() {
        _refreshProductionData();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_ProductionData>(
      future: _productionData,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Unable to load egg production data.',
              style: const TextStyle(color: AppColors.danger),
            ),
          );
        }

        final data = snapshot.data!;
        final monthlyTotals = data.monthly['total_eggs'] as int? ?? 0;
        final dailyRecords = data.history;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Egg Production Overview',
                    style: TextStyle(
                      color: AppColors.primaryGreen,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _showAddProductionDialog,
                  child: const Text('Add Daily Entry'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ProductionChart(),
            const SizedBox(height: 22),
            Row(
              children: [
                _SummaryCard(
                  label: 'Month total',
                  value: '$monthlyTotals eggs',
                ),
                const SizedBox(width: 16),
                _SummaryCard(
                  label: 'Weekly records',
                  value: '${data.weekly.length} days',
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Production History',
              style: TextStyle(
                color: AppColors.primaryGreen,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (dailyRecords.isEmpty)
              const Text(
                'No egg production history available yet.',
                style: TextStyle(color: AppColors.mutedText),
              )
            else
              SizedBox(
                height: 280,
                child: ListView.separated(
                  itemCount: dailyRecords.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 0),
                  itemBuilder: (context, index) {
                    final item = dailyRecords[index];
                    final dateLabel =
                        '${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')}';
                    return ListTile(
                      title: Text(dateLabel),
                      subtitle: Text('${item.eggsCount} eggs'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () => _showEditProductionDialog(item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            onPressed: () => _confirmDeleteProduction(item),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ProductionData {
  final List<EggProduction> weekly;
  final Map<String, dynamic> monthly;
  final List<EggProduction> history;

  _ProductionData({
    required this.weekly,
    required this.monthly,
    required this.history,
  });
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.primaryGreen,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
