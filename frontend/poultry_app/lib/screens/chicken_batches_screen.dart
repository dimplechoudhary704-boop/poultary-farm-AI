import 'package:flutter/material.dart';

import '../models/chicken_batch.dart';
import '../services/chicken_batch_service.dart';
import '../theme/app_colors.dart';

class ChickenBatchesScreen extends StatefulWidget {
  const ChickenBatchesScreen({super.key});

  @override
  State<ChickenBatchesScreen> createState() => _ChickenBatchesScreenState();
}

class _ChickenBatchesScreenState extends State<ChickenBatchesScreen> {
  late Future<List<ChickenBatch>> _futureBatches;
  final TextEditingController _searchController = TextEditingController();
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    _futureBatches = ChickenBatchService.getBatches();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshBatches([String query = '']) async {
    setState(() {
      _searchTerm = query;
      _futureBatches = ChickenBatchService.getBatches(query: query);
    });
  }

  Future<void> _showBatchDialog({ChickenBatch? existing}) async {
    final batchIdController = TextEditingController(
      text: existing?.batchId ?? '',
    );
    final breedController = TextEditingController(text: existing?.breed ?? '');
    final quantityController = TextEditingController(
      text: existing?.quantity.toString() ?? '',
    );
    final ageController = TextEditingController(
      text: existing?.age.toString() ?? '',
    );
    final weightController = TextEditingController(
      text: existing?.weight.toString() ?? '',
    );
    final healthStatusController = TextEditingController(
      text: existing?.healthStatus ?? '',
    );
    final arrivalController = TextEditingController(
      text: existing?.arrivalDate.toIso8601String().split('T').first ?? '',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            existing == null ? 'Add Chicken Batch' : 'Edit Chicken Batch',
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: batchIdController,
                    readOnly: existing != null,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter batch id';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(labelText: 'Batch ID'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: breedController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter breed';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(labelText: 'Breed'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter quantity';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Enter a valid number';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(labelText: 'Quantity'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter age';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Enter a valid age';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(labelText: 'Age (days)'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter weight';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Enter a valid weight';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(labelText: 'Weight (kg)'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: healthStatusController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter health status';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Health Status',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: arrivalController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Arrival Date',
                    ),
                    onTap: () async {
                      final selected = await showDatePicker(
                        context: context,
                        initialDate: existing?.arrivalDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (selected != null) {
                        arrivalController.text = selected
                            .toIso8601String()
                            .split('T')
                            .first;
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter arrival date';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                final batch = ChickenBatch(
                  batchId: batchIdController.text.trim(),
                  breed: breedController.text.trim(),
                  quantity: int.parse(quantityController.text.trim()),
                  age: int.parse(ageController.text.trim()),
                  weight: double.parse(weightController.text.trim()),
                  healthStatus: healthStatusController.text.trim(),
                  arrivalDate: DateTime.parse(arrivalController.text.trim()),
                );

                final dialogNavigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  if (existing == null) {
                    await ChickenBatchService.createBatch(batch);
                  } else {
                    await ChickenBatchService.updateBatch(
                      existing.batchId,
                      batch,
                    );
                  }
                  if (!mounted) return;
                  dialogNavigator.pop();
                  _refreshBatches();
                } catch (error) {
                  if (!mounted) return;
                  messenger.showSnackBar(
                    SnackBar(content: Text(error.toString())),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(String batchId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Batch'),
          content: const Text('Are you sure you want to delete this batch?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        await ChickenBatchService.deleteBatch(batchId);
        if (!mounted) return;
        _refreshBatches();
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        title: const Text('Chicken Batch Manager'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: 'Search batches by ID, breed, or health status',
                suffixIcon: _searchTerm.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _refreshBatches('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) => _refreshBatches(value.trim()),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<ChickenBatch>>(
              future: _futureBatches,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Failed to load batches: ${snapshot.error}'),
                  );
                }

                final batches = snapshot.data ?? [];
                if (batches.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'No chicken batches found yet.',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Use the button below to add a new batch and manage your flock inventory.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: () => _showBatchDialog(),
                            child: const Text('Add First Batch'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refreshBatches,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: batches.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final batch = batches[index];
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      batch.batchId,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        _showBatchDialog(existing: batch),
                                    icon: const Icon(Icons.edit_rounded),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        _confirmDelete(batch.batchId),
                                    icon: const Icon(
                                      Icons.delete_rounded,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Breed: ${batch.breed}'),
                              Text('Quantity: ${batch.quantity}'),
                              Text('Age: ${batch.age} days'),
                              Text('Weight: ${batch.weight} kg'),
                              Text('Health: ${batch.healthStatus}'),
                              Text(
                                'Arrival: ${batch.arrivalDate.toIso8601String().split('T').first}',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        onPressed: () => _showBatchDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
