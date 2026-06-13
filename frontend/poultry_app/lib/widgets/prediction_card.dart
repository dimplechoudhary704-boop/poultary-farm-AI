import 'package:flutter/material.dart';
import '../services/prediction_service.dart';
import '../theme/app_colors.dart';

class PredictionCard extends StatefulWidget {
  const PredictionCard({super.key});

  @override
  State<PredictionCard> createState() => _PredictionCardState();
}

class _PredictionCardState extends State<PredictionCard> {
  late Future<_PredictionData> _predictionData;

  @override
  void initState() {
    super.initState();
    _loadPredictions();
  }

  void _loadPredictions() {
    _predictionData = _fetchPredictions();
  }

  Future<_PredictionData> _fetchPredictions() async {
    try {
      final eggData = await PredictionService.getEggPredictions(days: 7);
      final feedData = await PredictionService.getFeedPredictions(days: 7);
      return _PredictionData(eggs: eggData, feed: feedData);
    } catch (e) {
      return _PredictionData.error(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_PredictionData>(
      future: _predictionData,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: AppColors.cardBackground,
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        if (snapshot.hasError || snapshot.data!.hasError) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: AppColors.cardBackground,
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Text(
                'Prediction unavailable',
                style: const TextStyle(color: AppColors.mutedText),
              ),
            ),
          );
        }

        final data = snapshot.data!;
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: AppColors.cardBackground,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'AI Predictions',
                    style: TextStyle(
                      color: AppColors.primaryGreen,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Chip(
                    label: const Text('7 Days'),
                    side: const BorderSide(color: AppColors.primaryGreen),
                    backgroundColor: AppColors.softGreen,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildPredictionSection(
                title: 'Egg Production',
                predictions: data.eggs['predictions'] as List<dynamic>? ?? [],
                icon: Icons.egg_alt_rounded,
                dataKey: 'predicted_eggs',
                unit: 'eggs',
              ),
              const SizedBox(height: 14),
              _buildPredictionSection(
                title: 'Feed Consumption',
                predictions: data.feed['predictions'] as List<dynamic>? ?? [],
                icon: Icons.grass_rounded,
                dataKey: 'predicted_kg',
                unit: 'kg',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPredictionSection({
    required String title,
    required List<dynamic> predictions,
    required IconData icon,
    required String dataKey,
    required String unit,
  }) {
    if (predictions.isEmpty) {
      return Text(
        'No predictions available for $title',
        style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
      );
    }

    final nextValue = predictions.isNotEmpty
        ? (predictions[0] as Map<String, dynamic>)[dataKey]
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primaryGreen, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedText,
                ),
              ),
            ),
            Text(
              '$nextValue $unit',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 24,
          child: Row(
            children: List.generate(
              (predictions.length > 7 ? 7 : predictions.length),
              (index) {
                final pred = predictions[index] as Map<String, dynamic>;
                final confidence = pred['confidence'] as double? ?? 0.5;

                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withValues(alpha: confidence),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _PredictionData {
  final Map<String, dynamic> eggs;
  final Map<String, dynamic> feed;
  final String? error;

  _PredictionData({
    required this.eggs,
    required this.feed,
    this.error,
  });

  factory _PredictionData.error(String message) {
    return _PredictionData(
      eggs: {},
      feed: {},
      error: message,
    );
  }

  bool get hasError => error != null;
}
