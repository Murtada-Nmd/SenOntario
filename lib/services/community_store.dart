import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/community_post.dart';

class CommunityStore extends ChangeNotifier {
  static const _key = 'community_posts_v1';
  List<CommunityPost> _posts = [];
  List<CommunityPost> get posts => List.unmodifiable(_posts);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      _posts = [
        CommunityPost(
          id: 'demo-1',
          authorId: -1,
          author: 'SenOntario',
          title: 'Bienvenue dans la communauté',
          description: 'Partagez vos conseils, annonces et bons plans pour faciliter l’intégration en Ontario.',
          category: 'Entraide',
          city: 'Toronto, ON',
          createdAt: DateTime.now(),
        ),
      ];
      await _save(_posts);
    } else {
      _posts = (jsonDecode(raw) as List)
          .map(
            (e) => CommunityPost.fromMap(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    }
    notifyListeners();
  }

  Future<void> _save(List<CommunityPost> next) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(
      _key,
      jsonEncode(next.map((p) => p.toMap()).toList()),
    )) {
      throw StateError('Enregistrement impossible.');
    }
  }

  Future<void> _replace(List<CommunityPost> next) async {
    await _save(next);
    _posts = next;
    notifyListeners();
  }

  Future<void> add(CommunityPost post) => _replace([post, ..._posts]);
  Future<void> update(CommunityPost post, int userId) async {
    final current = find(post.id);
    if (current == null || current.authorId != userId) {
      throw StateError('Modification non autorisée.');
    }
    await _replace(_posts.map((p) => p.id == post.id ? post : p).toList());
  }

  Future<void> delete(String id, int userId) async {
    if (find(id)?.authorId != userId) {
      throw StateError('Suppression non autorisée.');
    }
    await _replace(_posts.where((p) => p.id != id).toList());
  }

  CommunityPost? find(String id) {
    for (final post in _posts) {
      if (post.id == id) return post;
    }
    return null;
  }

  Future<void> comment(String id, String text) async {
    final post = find(id);
    if (post == null) throw StateError('Publication introuvable.');
    if (text.trim().isEmpty) return;
    await _replace(
      _posts
          .map(
            (p) => p.id == id
                ? p.copyWith(comments: [...p.comments, text.trim()])
                : p,
          )
          .toList(),
    );
  }
}
