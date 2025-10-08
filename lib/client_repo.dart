// lib/repository/client_repository.dart
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ClientRepository {
  Future<void> addClient(String name);
  Future<void> removeClient(String id);
  Future<List<Map<String, dynamic>>> fetchClients();
}

class SupabaseClientRepository implements ClientRepository {
  final SupabaseClient client;

  SupabaseClientRepository(this.client);

  @override
  Future<void> addClient(String name) async {
    await client.from('clients').insert({'name': name});
  }

  @override
  Future<void> removeClient(String id) async {
    await client.from('clients').delete().match({'id': id});
  }

  @override
  Future<List<Map<String, dynamic>>> fetchClients() async {
    final response = await client.from('clients').select().order('created_at');
    return List<Map<String, dynamic>>.from(response);
  }
}
