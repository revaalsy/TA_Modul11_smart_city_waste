
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/waste_model.dart';
import '../services/waste_service.dart';
import 'waste_form_screen.dart';

class WasteListScreen extends StatefulWidget {
  final int refreshKey;
  final VoidCallback onChanged;

  const WasteListScreen({
    super.key,
    required this.refreshKey,
    required this.onChanged,
  });

  @override
  State<WasteListScreen> createState() => _WasteListScreenState();
}

class _WasteListScreenState extends State<WasteListScreen> {
  final _service = WasteService();

  Future<void> _editWaste(WasteModel waste) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WasteFormScreen(waste: waste),
      ),
    );

    if (result == true && mounted) {
      widget.onChanged();
    }
  }

  Future<void> _deleteWaste(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Data'),
          content: const Text(
            'Apakah kamu yakin ingin menghapus data sampah ini?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _service.deleteWaste(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data berhasil dihapus'),
        ),
      );

      widget.onChanged();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus data: $e')),
      );
    }
  }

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
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Gagal mengambil data: ${snapshot.error}'),
            ),
          );
        }

        final wastes = snapshot.data ?? [];

        if (wastes.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.recycling,
                  size: 65,
                  color: Color(0xFF087A3C),
                ),
                SizedBox(height: 12),
                Text(
                  'Belum ada data sampah',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                Text('Tekan tombol + untuk menambahkan data.'),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: wastes.length,
          itemBuilder: (context, index) {
            final waste = wastes[index];

            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE4F3E6),
                        child: Icon(
                          waste.wasteType == 'Organik'
                              ? Icons.eco
                              : waste.wasteType == 'Anorganik'
                                  ? Icons.recycling
                                  : Icons.delete_outline,
                          color: const Color(0xFF087A3C),
                        ),
                      ),
                      title: Text(
                        waste.wasteType,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(waste.location),
                      trailing: Text(
                        '${waste.weight} kg',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF087A3C),
                        ),
                      ),
                    ),

                    const Divider(),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat('dd MMM yyyy').format(
                              waste.wasteDate,
                            ),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Text(
                          waste.depositStatus,
                          style: TextStyle(
                            fontSize: 12,
                            color: waste.depositStatus == 'Sudah Disetor'
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => _editWaste(waste),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                        ),
                        TextButton.icon(
                          onPressed: waste.id == null
                              ? null
                              : () => _deleteWaste(waste.id!),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          label: const Text(
                            'Hapus',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
