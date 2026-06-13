import 'package:flutter/material.dart';

import '../models/feed_stock.dart';
import '../services/feed_service.dart';
import '../theme/app_colors.dart';

class FeedMonitorScreen extends StatefulWidget {
  const FeedMonitorScreen({super.key});

  @override
  State<FeedMonitorScreen> createState() => _FeedMonitorScreenState();
}

class _FeedMonitorScreenState extends State<FeedMonitorScreen> {
  late Future<_FeedMonitorData> _feedData;

  @override
  void initState() {
    super.initState();
    _reloadData();
  }

  void _reloadData() {
    _feedData = _loadFeedData();
  }

  Future<_FeedMonitorData> _loadFeedData() async {
    final inventory = await FeedService.getInventory();
    final lowStock = await FeedService.getLowStock();
    return _FeedMonitorData(inventory: inventory, lowStock: lowStock);
  }

  Future<void> _showAddFeedDialog() async {
    final feedTypeController = TextEditingController();
    final quantityController = TextEditingController();
    final costController = TextEditingController();
    final purchaseDateController = TextEditingController(
      text: DateTime.now().toIso8601String().split('T').first,
    );
    var errorText = '';

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add Feed Stock'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: feedTypeController,
                    decoration: const InputDecoration(labelText: 'Feed Type'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: quantityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Quantity (kg)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: costController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Cost'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: purchaseDateController,
                    decoration: const InputDecoration(
                      labelText: 'Purchase Date',
                      hintText: 'YYYY-MM-DD',
                    ),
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
                      final feedType = feedTypeController.text.trim();
                      final quantity = double.parse(
                        quantityController.text.trim(),
                      );
                      final cost = costController.text.trim().isEmpty
                          ? null
                          : double.parse(costController.text.trim());
                      final purchaseDate = DateTime.parse(
                        purchaseDateController.text.trim(),
                      );

                      if (feedType.isEmpty) {
                        throw FormatException('Missing feed type');
                      }

                      await FeedService.addFeed(
                        feedType,
                        quantity,
                        purchaseDate,
                        cost,
                        null,
                      );
                      if (!mounted) return;
                      Navigator.of(this.context).pop();
                      setState(() {
                        _reloadData();
                      });
                    } catch (_) {
                      setState(() {
                        errorText = 'Enter valid feed details.';
                      });
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showConsumeDialog(FeedStock feed) async {
    final amountController = TextEditingController();
    var errorText = '';

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Consume ${feed.feedType}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Amount (kg)'),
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
                      final amount = double.parse(amountController.text.trim());
                      await FeedService.consumeFeed(feed.id, amount);
                      if (!mounted) return;
                      Navigator.of(this.context).pop();
                      setState(() {
                        _reloadData();
                      });
                    } catch (_) {
                      setState(() {
                        errorText = 'Enter a valid consumption amount.';
                      });
                    }
                  },
                  child: const Text('Consume'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showEditFeedDialog(FeedStock feed) async {
    final feedTypeController = TextEditingController(text: feed.feedType);
    final quantityController = TextEditingController(
      text: feed.quantityKg.toString(),
    );
    final costController = TextEditingController(
      text: feed.cost?.toString() ?? '',
    );
    final purchaseDateController = TextEditingController(
      text: feed.purchaseDate.toIso8601String().split('T').first,
    );
    final notesController = TextEditingController(text: feed.notes ?? '');
    var errorText = '';

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit Feed Stock'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: feedTypeController,
                    decoration: const InputDecoration(labelText: 'Feed Type'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: quantityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Quantity (kg)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: costController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Cost'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: purchaseDateController,
                    decoration: const InputDecoration(
                      labelText: 'Purchase Date',
                      hintText: 'YYYY-MM-DD',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(labelText: 'Notes'),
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
                      final feedType = feedTypeController.text.trim();
                      final quantity = double.parse(
                        quantityController.text.trim(),
                      );
                      final cost = costController.text.trim().isEmpty
                          ? null
                          : double.parse(costController.text.trim());
                      final purchaseDate = DateTime.parse(
                        purchaseDateController.text.trim(),
                      );
                      final notes = notesController.text.trim();

                      await FeedService.updateFeed(
                        feed.id,
                        feedType,
                        quantity,
                        purchaseDate,
                        cost,
                        notes.isEmpty ? null : notes,
                      );
                      if (!mounted) return;
                      Navigator.of(this.context).pop();
                      setState(() {
                        _reloadData();
                      });
                    } catch (_) {
                      setState(() {
                        errorText = 'Enter valid feed details.';
                      });
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDeleteFeed(FeedStock feed) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Feed Stock'),
          content: Text('Delete ${feed.feedType} inventory record?'),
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
      await FeedService.deleteFeed(feed.id);
      if (!mounted) return;
      setState(() {
        _reloadData();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_FeedMonitorData>(
      future: _feedData,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Unable to load feed inventory.',
              style: const TextStyle(color: AppColors.danger),
            ),
          );
        }

        final data = snapshot.data!;
        final totalFeed = data.inventory.fold<double>(
          0,
          (sum, item) => sum + item.quantityKg,
        );
        final lowStockCount = data.lowStock.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Feed Management',
                    style: TextStyle(
                      color: AppColors.primaryGreen,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _showAddFeedDialog,
                  child: const Text('Add Feed Stock'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _InfoCard(
                  label: 'Total Feed',
                  value: '${totalFeed.toStringAsFixed(1)} kg',
                ),
                const SizedBox(width: 16),
                _InfoCard(label: 'Low Stock Items', value: '$lowStockCount'),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Inventory',
              style: TextStyle(
                color: AppColors.primaryGreen,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            if (data.inventory.isEmpty)
              const Text(
                'No feed stock recorded yet.',
                style: TextStyle(color: AppColors.mutedText),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: data.inventory.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = data.inventory[index];
                  return _FeedTile(
                    feed: item,
                    onConsume: () => _showConsumeDialog(item),
                    onEdit: () => _showEditFeedDialog(item),
                    onDelete: () => _confirmDeleteFeed(item),
                  );
                },
              ),
            if (data.lowStock.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Low Stock Alerts',
                style: TextStyle(
                  color: AppColors.primaryGreen,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: data.lowStock.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = data.lowStock[index];
                  return _FeedTile(
                    feed: item,
                    onConsume: () => _showConsumeDialog(item),
                    onEdit: () => _showEditFeedDialog(item),
                    onDelete: () => _confirmDeleteFeed(item),
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }
}

class _FeedMonitorData {
  final List<FeedStock> inventory;
  final List<FeedStock> lowStock;

  _FeedMonitorData({required this.inventory, required this.lowStock});
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;

  const _InfoCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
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
            const SizedBox(height: 8),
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

class _FeedTile extends StatelessWidget {
  const _FeedTile({
    required this.feed,
    required this.onConsume,
    required this.onEdit,
    required this.onDelete,
  });

  final FeedStock feed;
  final VoidCallback onConsume;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feed.feedType,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Quantity: ${feed.quantityKg.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Purchased: ${feed.purchaseDate.year}-${feed.purchaseDate.month.toString().padLeft(2, '0')}-${feed.purchaseDate.day.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
                if (feed.notes != null && feed.notes!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      feed.notes!,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: feed.consumed ? null : onConsume,
                style: ElevatedButton.styleFrom(
                  backgroundColor: feed.consumed
                      ? AppColors.border
                      : AppColors.secondaryGreen,
                ),
                child: Text(feed.consumed ? 'Consumed' : 'Consume'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
