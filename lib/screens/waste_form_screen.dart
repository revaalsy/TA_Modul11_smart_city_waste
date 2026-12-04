
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/waste_model.dart';
import '../services/waste_service.dart';

class WasteFormScreen extends StatefulWidget {
  final WasteModel? waste;

  const WasteFormScreen({
    super.key,
    this.waste,
  });

  @override
  State<WasteFormScreen> createState() => _WasteFormScreenState();
}

class _WasteFormScreenState extends State<WasteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _locationController = TextEditingController();

  final _service = WasteService();

  String _wasteType = 'Organik';
  String _depositStatus = 'Belum Disetor';
  DateTime _wasteDate = DateTime.now();
  bool _loading = false;

  bool get _isEditing => widget.waste != null;

  @override
  void initState() {
    super.initState();

    final waste = widget.waste;

    if (waste != null) {
      _wasteType = waste.wasteType;
      _depositStatus = waste.depositStatus;
      _weightController.text = waste.weight.toString();
      _locationController.text = waste.location;
      _wasteDate = waste.wasteDate;
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _wasteDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (selected != null) {
      setState(() => _wasteDate = selected);
    }
  }

  Future<void> _saveWaste() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final waste = WasteModel(
        id: widget.waste?.id,
        wasteType: _wasteType,
        weight: double.parse(_weightController.text.trim()),
        location: _locationController.text.trim(),
        wasteDate: _wasteDate,
        depositStatus: _depositStatus,
      );

      if (_isEditing) {
        await _service.updateWaste(waste);
      } else {
        await _service.addWaste(waste);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Data berhasil diperbarui'
                : 'Data berhasil ditambahkan',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan data: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Data Sampah' : 'Catat Sampah',
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Form Pengelolaan Sampah',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Lengkapi informasi sampah yang ingin dicatat.',
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 25),

              const Text(
                'Jenis Sampah',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: _wasteType,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.recycling),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Organik',
                    child: Text('Organik'),
                  ),
                  DropdownMenuItem(
                    value: 'Anorganik',
                    child: Text('Anorganik'),
                  ),
                  DropdownMenuItem(
                    value: 'Residu',
                    child: Text('Residu'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _wasteType = value);
                  }
                },
              ),

              const SizedBox(height: 18),

              const Text(
                'Berat Sampah (kg)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: 'Contoh: 2.5',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale_outlined),
                  suffixText: 'kg',
                ),
                validator: (value) {
                  final weight = double.tryParse(
                    (value ?? '').trim(),
                  );

                  if (weight == null || weight <= 0) {
                    return 'Masukkan berat yang valid';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 18),

              const Text(
                'Lokasi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  hintText: 'Masukkan lokasi pengelolaan sampah',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Lokasi wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              const Text(
                'Tanggal Pencatatan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_month),
                  ),
                  child: Text(
                    DateFormat('dd MMMM yyyy').format(_wasteDate),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Status Penyetoran',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: _depositStatus,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.assignment_turned_in_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Belum Disetor',
                    child: Text('Belum Disetor'),
                  ),
                  DropdownMenuItem(
                    value: 'Sudah Disetor',
                    child: Text('Sudah Disetor'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _depositStatus = value);
                  }
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveWaste,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF087A3C),
                    foregroundColor: Colors.white,
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : Text(
                          _isEditing ? 'Simpan Perubahan' : 'Simpan Data',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
