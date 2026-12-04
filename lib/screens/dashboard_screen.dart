
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/waste_service.dart';
import '../models/waste_model.dart';

class DashboardScreen extends StatefulWidget {
  final int refreshKey;
  final VoidCallback onAdd;

  const DashboardScreen({
    super.key,
    required this.refreshKey,
    required this.onAdd,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = WasteService();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<WasteModel>>(
      key: ValueKey(widget.refreshKey),
      future: _service.getWastes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Gagal memuat data: ${snapshot.error}'),
          );
        }

        final wastes = snapshot.data ?? [];

        double total(String type) {
          return wastes
              .where((w) => w.wasteType == type)
              .fold(0.0, (sum, item) => sum + item.weight);
        }

        final totalWeight = wastes.fold<double>(
          0,
          (sum, item) => sum + item.weight,
        );

        final totalDeposited = wastes
            .where((w) => w.depositStatus == 'Sudah Disetor')
            .length;

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Hai, Pengguna!',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 23,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Mari kelola sampah untuk lingkungan yang lebih baik.',
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: widget.onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Catat Sampah Hari Ini'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF202B2D),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF087A3C),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ayo Mulai Peduli Lingkungan!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Pisahkan sampah organik dan anorganik '
                      'untuk mendukung lingkungan yang bersih.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Ringkasan Pengelolaan Sampah',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      'Organik',
                      total('Organik'),
                      Icons.eco,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _summaryCard(
                      'Anorganik',
                      total('Anorganik'),
                      Icons.recycling,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _summaryCard(
                      'Residu',
                      total('Residu'),
                      Icons.delete_outline,
                      Colors.blueGrey,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Sampah Tercatat',
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${totalWeight.toStringAsFixed(2)} kg',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF087A3C),
                      ),
                    ),
                    const Divider(height: 25),
                    Text('Jumlah pencatatan: ${wastes.length}'),
                    Text('Sudah disetor: $totalDeposited'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Aktivitas Pengelolaan Sampah',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (wastes.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: Column(
                      children: [
                        Icon(
                          Icons.delete_sweep_outlined,
                          size: 45,
                          color: Color(0xFF087A3C),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Belum ada aktivitas',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Mulai catat pengelolaan sampahmu.',
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...wastes.take(3).map(
                  (waste) => Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(
                        Icons.recycling,
                        color: Color(0xFF087A3C),
                      ),
                      title: Text(waste.wasteType),
                      subtitle: Text(
                        '${waste.location} • '
                        '${DateFormat('dd/MM/yyyy').format(waste.wasteDate)}',
                      ),
                      trailing: Text(
                        '${waste.weight} kg',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryCard(
    String title,
    double amount,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 11),
          ),
          const SizedBox(height: 5),
          Text(
            '${amount.toStringAsFixed(1)} kg',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
