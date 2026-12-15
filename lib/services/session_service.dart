import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static final SessionService instance = SessionService();

  static const String _userIdKey = 'connected_user_id';

  Future<void> saveSession(int userId) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setInt(_userIdKey, userId);

    if (!saved) {
      throw StateError('Impossible de sauvegarder la session.');
    }
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_userIdKey);
  }

  Future<bool> hasSession() async {
    return await getUserId() != null;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    final removed = await prefs.remove(_userIdKey);

    if (!removed) {
      throw StateError('Impossible de supprimer la session.');
    }
  }
}
