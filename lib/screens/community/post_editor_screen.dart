import 'package:flutter/material.dart';

import '../../models/community_post.dart';
import '../../models/user.dart';
import '../../services/community_store.dart';

class PostEditorScreen extends StatefulWidget {
  final CommunityStore store;
  final User user;
  final CommunityPost? post;
  const PostEditorScreen({
    super.key,
    required this.store,
    required this.user,
    this.post,
  });
  @override
  State<PostEditorScreen> createState() => _PostEditorScreenState();
}

class _PostEditorScreenState extends State<PostEditorScreen> {
  final _form = GlobalKey<FormState>();
  static const _categories = [
    'Annonces',
    'Événements',
    'Bons plans',
    'Entraide',
  ];
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _city;
  late String _category;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.post?.title);
    _description = TextEditingController(text: widget.post?.description);
    _city = TextEditingController(
      text:
          widget.post?.city ??
          (widget.user.city.isEmpty ? 'Toronto, ON' : widget.user.city),
    );
    _category = widget.post?.category ?? 'Annonces';
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _city.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Champ obligatoire' : null;
  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final previous = widget.post;
      final post = previous == null
          ? CommunityPost(
              id: '${widget.user.id}-${DateTime.now().microsecondsSinceEpoch}',
              authorId: widget.user.id!,
              author: widget.user.name,
              title: _title.text.trim(),
              description: _description.text.trim(),
              category: _category,
              city: _city.text.trim(),
              createdAt: DateTime.now(),
            )
          : previous.copyWith(
              title: _title.text.trim(),
              description: _description.text.trim(),
              category: _category,
              city: _city.text.trim(),
            );
      if (previous == null) {
        await widget.store.add(post);
      } else {
        await widget.store.update(post, widget.user.id!);
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de sauvegarder la publication.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.post == null
            ? 'Créer une publication'
            : 'Modifier la publication',
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Choix de la catégorie',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: _categories
                .map(
                  (c) => ChoiceChip(
                    label: Text(c),
                    selected: c == _category,
                    onSelected: (_) => setState(() => _category = c),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Titre de la publication',
            ),
            validator: _required,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _city,
            decoration: const InputDecoration(labelText: 'Ville'),
            validator: _required,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description,
            decoration: const InputDecoration(
              labelText: 'Description',
              alignLabelWithHint: true,
            ),
            minLines: 5,
            maxLines: 8,
            validator: _required,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _busy ? null : _save,
            child: Text(
              _busy
                  ? 'Enregistrement...'
                  : widget.post == null
                  ? 'Publier dans la communauté'
                  : 'Enregistrer les modifications',
            ),
          ),
        ],
      ),
    ),
  );
}
