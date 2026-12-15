import 'package:flutter/material.dart';

import '../../models/user.dart';
import '../../services/community_store.dart';
import 'post_editor_screen.dart';

class PostDetailsScreen extends StatefulWidget {
  final CommunityStore store;
  final User user;
  final String postId;
  const PostDetailsScreen({
    super.key,
    required this.store,
    required this.user,
    required this.postId,
  });
  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final _comment = TextEditingController();
  bool _busy = false;
  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || _comment.text.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      await widget.store.comment(
        widget.postId,
        '${widget.user.name} : ${_comment.text.trim()}',
      );
      _comment.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commentaire non enregistré.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la publication ?'),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.store.delete(widget.postId, widget.user.id!);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, _) {
      final post = widget.store.find(widget.postId);
      if (post == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Publication')),
          body: const Center(child: Text('Publication introuvable.')),
        );
      }
      final own = post.authorId == widget.user.id;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Publication'),
          actions: [
            if (own)
              IconButton(
                tooltip: 'Modifier',
                icon: const Icon(Icons.edit),
                onPressed: _busy
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => PostEditorScreen(
                            store: widget.store,
                            user: widget.user,
                            post: post,
                          ),
                        ),
                      ),
              ),
            if (own)
              IconButton(
                tooltip: 'Supprimer',
                icon: const Icon(Icons.delete_outline),
                onPressed: _busy ? null : _delete,
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(post.author),
              subtitle: Text(post.city),
            ),
            Text(
              post.title,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(post.description),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(label: Text(post.category)),
            ),
            const Divider(),
            Text(
              'Commentaires (${post.comments.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (post.comments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Soyez le premier à commenter.'),
              ),
            ...post.comments.map(
              (c) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.chat_bubble_outline),
                title: Text(c),
              ),
            ),
            TextField(
              controller: _comment,
              decoration: const InputDecoration(
                labelText: 'Écrire un commentaire...',
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _busy ? null : _send,
              child: const Text('Envoyer le commentaire'),
            ),
          ],
        ),
      );
    },
  );
}
