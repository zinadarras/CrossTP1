// test/queue_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waiting_room_app/client_repo.dart';
import 'package:waiting_room_app/queue_provider.dart';
import 'package:waiting_room_app/models/client.dart';

class MockClientRepository extends Mock implements ClientRepository {}

void main() {
  late QueueProvider provider;
  late MockClientRepository mockRepository;

  setUp(() {
    mockRepository = MockClientRepository();
    provider = QueueProvider.testing(mockRepository);
  });

  test('addClient calls repository.addClient', () async {
    when(() => mockRepository.addClient('Alice')).thenAnswer((_) async => Future.value());

    await provider.addClient('Alice');

    verify(() => mockRepository.addClient('Alice')).called(1);
    expect(provider.clients.first.name, 'Alice');
  });

  test('addClient does not call repository if name is empty', () async {
    await provider.addClient('');

    verifyNever(() => mockRepository.addClient(any()));
    expect(provider.clients, isEmpty);
  });

  test('removeClient calls repository.removeClient and removes from list', () async {
    final client = Client(id: '1', name: 'Bob', createdAt: DateTime.now());
    provider.clients.add(client);

    when(() => mockRepository.removeClient('1')).thenAnswer((_) async => Future.value());

    await provider.removeClient('1');

    verify(() => mockRepository.removeClient('1')).called(1);
    expect(provider.clients, isEmpty);
  });

  test('nextClient removes the first client', () async {
    final client1 = Client(id: '1', name: 'Bob', createdAt: DateTime.now());
    final client2 = Client(id: '2', name: 'Alice', createdAt: DateTime.now());
    provider.clients.addAll([client1, client2]);

    when(() => mockRepository.removeClient('1')).thenAnswer((_) async => Future.value());

    await provider.nextClient();

    verify(() => mockRepository.removeClient('1')).called(1);
    expect(provider.clients.length, 1);
    expect(provider.clients.first.id, '2');
  });
}
