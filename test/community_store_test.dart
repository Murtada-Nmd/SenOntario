import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:senontario/models/community_post.dart';
import 'package:senontario/services/community_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CommunityStore store;
  final post = CommunityPost(
    id: 'test',
    authorId: 1,
    author: 'Test',
    title: 'Annonce',
    description: 'Description',
    category: 'Entraide',
    city: 'Toronto',
    createdAt: DateTime(2026),
  );
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = CommunityStore();
    await store.load();
  });
  tearDown(() => store.dispose());
  test('Create and restore a publication', () async {
    await store.add(post);
    final restored = CommunityStore();
    await restored.load();
    expect(restored.find('test')?.title, 'Annonce');
    restored.dispose();
  });
  test('Update and comment', () async {
    await store.add(post);
    await store.update(post.copyWith(title: 'Modifié'), 1);
    await store.comment('test', 'Bonjour');
    expect(store.find('test')?.title, 'Modifié');
    expect(store.find('test')?.comments, ['Bonjour']);
  });
  test('Reject modification by another user', () async {
    await store.add(post);
    await expectLater(
      store.update(post.copyWith(title: 'Autre'), 2),
      throwsStateError,
    );
    await expectLater(store.delete('test', 2), throwsStateError);
  });
  test('Delete publication', () async {
    await store.add(post);
    await store.delete('test', 1);
    expect(store.find('test'), isNull);
  });
}
