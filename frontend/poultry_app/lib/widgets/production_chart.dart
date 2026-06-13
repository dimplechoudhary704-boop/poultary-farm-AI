import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/egg_production.dart';
import '../services/egg_production_service.dart';
import '../theme/app_colors.dart';

class ProductionChart extends StatelessWidget {
  const ProductionChart({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EggProduction>>(
      future: EggProductionService.getWeeklyProduction(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _buildLoadingCard();
        }

        if (snapshot.hasError) {
          return _buildErrorCard(snapshot.error.toString());
        }

        final records = snapshot.data ?? [];
        if (records.isEmpty) {
          return _buildEmptyCard();
        }

        final spots = List.generate(
          records.length,
          (index) => FlSpot(index.toDouble(), records[index].eggsCount.toDouble()),
        );
        final maxEggs = records.map((r) => r.eggsCount).fold<int>(0, (a, b) => a > b ? a : b);
        final maxY = (maxEggs * 1.15).ceilToDouble().clamp(10.0, double.infinity);

        return Container(
          padding: const EdgeInsets.all(19),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ChartHeader(),
              const SizedBox(height: 22),
              SizedBox(
                height: 205,
                child: LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: (spots.length - 1).toDouble(),
                    minY: 0,
                    maxY: maxY,
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) =>
                          const FlLine(color: AppColors.border),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 26,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= records.length) {
                              return const SizedBox.shrink();
                            }
                            final dateLabel = records[index].date;
                            final formatted = '${dateLabel.month}/${dateLabel.day}';
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                formatted,
                                style: const TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 10,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: AppColors.secondaryGreen,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.softGreen.withAlpha(100),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: _cardDecoration(),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: _cardDecoration(),
      child: Center(
        child: Text(
          'Failed to load production: $message',
          style: const TextStyle(color: AppColors.danger),
        ),
      ),
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: _cardDecoration(),
      child: const Center(
        child: Text(
          'No egg production data found for the last 7 days.',
          style: TextStyle(color: AppColors.mutedText),
        ),
      ),
    );
  }
}

class _ChartHeader extends StatelessWidget {
  const _ChartHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Egg Production',
                style: TextStyle(
                  color: AppColors.primaryGreen,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Weekly production trend',
                style: TextStyle(color: AppColors.mutedText, fontSize: 11),
              ),
            ],
          ),
        ),
        Text(
          'Last 7 days',
          style: TextStyle(
            color: AppColors.secondaryGreen,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppColors.border),
    boxShadow: [
      BoxShadow(
        color: AppColors.primaryGreen.withValues(alpha: .05),
        blurRadius: 12,
        offset: const Offset(0, 5),
      ),
    ],
  );
}
