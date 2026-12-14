import '../domain/models.dart';
import '../domain/repositories.dart';

/// Test card number, not a real card.
class MockCardRepository implements CardRepository {
  MockCardRepository({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;

  @override
  Future<CardSecrets> revealDetails(String cardId) async {
    await Future<void>.delayed(delay);
    return const CardSecrets(number: '4000 1234 5678 4417', cvv: '381');
  }
}
