import '../domain/models.dart';
import '../domain/repositories.dart';

/// Pretends to upload the photos.
class MockIdentityRepository implements IdentityRepository {
  MockIdentityRepository({this.delay = const Duration(milliseconds: 1500)});

  final Duration delay;

  @override
  Future<void> submit({
    required DocumentType documentType,
    required List<int> document,
    required List<int> selfie,
  }) => Future<void>.delayed(delay);
}
