
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/waste_model.dart';

class WasteService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<WasteModel>> getWastes() async {
    final response = await _client
        .from('wastes')
        .select()
        .order('waste_date', ascending: false);

    return (response as List)
        .map((item) => WasteModel.fromMap(item))
        .toList();
  }

  Future<void> addWaste(WasteModel waste) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    await _client.from('wastes').insert({
      ...waste.toMap(),
      'user_id': user.id,
    });
  }

  Future<void> updateWaste(WasteModel waste) async {
    if (waste.id == null) {
      throw Exception('ID data tidak ditemukan.');
    }

    await _client
        .from('wastes')
        .update(waste.toMap())
        .eq('id', waste.id!);
  }

  Future<void> deleteWaste(String id) async {
    await _client
        .from('wastes')
        .delete()
        .eq('id', id);
  }
}