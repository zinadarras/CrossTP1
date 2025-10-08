// lib/queue_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:waiting_room_app/client_repo.dart';
import 'package:waiting_room_app/models/client.dart';

class QueueProvider extends ChangeNotifier {
  final List<Client> _clients = [];
  final ClientRepository _repository;

  List<Client> get clients => _clients;

  late final StreamSubscription _subscription;

  // Default constructor (production)
  QueueProvider({ClientRepository? repository})
      : _repository = repository ?? SupabaseClientRepository(Supabase.instance.client) {
    _fetchInitialClients();
    _setupRealtimeSubscription();
  }

  // For testing
  QueueProvider.testing(this._repository);

  Future<void> _fetchInitialClients() async {
    try {
      final data = await _repository.fetchClients();
      _clients
        ..clear()
        ..addAll(data.map(Client.fromMap));
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching clients: $e');
    }
  }

  void _setupRealtimeSubscription() {
  }

  Future<void> addClient(String name) async {
  if (name.trim().isEmpty) return;

  try {
    final inserted = await _repository.addClient(name.trim());

    // Fetch the real UUID + created_at from Supabase response
    final client = Client.fromMap(inserted);
    _clients.add(client);

    notifyListeners();
  } catch (e) {
    debugPrint('Failed to add client: $e');
  }
}

  Future<void> removeClient(String id) async {
    try {
      await _repository.removeClient(id);
      _clients.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to remove client: $e');
    }
  }

  Future<void> nextClient() async {
    if (_clients.isEmpty) return;
    final firstClient = _clients.first;
    await removeClient(firstClient.id);
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
