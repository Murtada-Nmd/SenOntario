import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../models/user.dart';
import '../services/community_store.dart';
import '../utils/app_colors.dart';
import 'community/directory_screen.dart';
import 'community/events_screen.dart';
import 'community/guide_screen.dart';
import 'community/post_details_screen.dart';
import 'community/post_editor_screen.dart';
import 'community/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _store = CommunityStore();
  late Future<void> _loading;
  int _tab = 0;
  @override
  void initState() {
    super.initState();
    _loading = _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _publish(User user) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PostEditorScreen(store: _store, user: user),
      ),
    );
  }

  void _guide() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    if (user == null || user.id == null) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (_) => false,
            ),
            child: const Text('Se connecter'),
          ),
        ),
      );
    }
    return FutureBuilder<void>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => setState(() => _loading = _store.load()),
                child: const Text('Chargement impossible. Réessayer'),
              ),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(
              [
                'SenOntario',
                'Annuaire SenOntario',
                'Événements',
                'Mon profil',
              ][_tab],
            ),
            actions: [
              if (_tab == 0)
                IconButton(
                  tooltip: 'Guide',
                  onPressed: _guide,
                  icon: const Icon(Icons.menu_book),
                ),
            ],
          ),
          body: IndexedStack(
            index: _tab,
            children: [
              _Feed(
                user: user,
                store: _store,
                onGuide: _guide,
                onPublish: () => _publish(user),
                onEvents: () => setState(() => _tab = 2),
                onDirectory: () => setState(() => _tab = 1),
              ),
              const DirectoryScreen(),
              EventsScreen(userId: user.id!),
              const ProfileScreen(),
            ],
          ),
          floatingActionButton: _tab == 0
              ? FloatingActionButton(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  tooltip: 'Publier',
                  onPressed: () => _publish(user),
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _tab,
            type: BottomNavigationBarType.fixed,
            onTap: (i) => setState(() => _tab = i),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                label: 'Accueil',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.storefront),
                label: 'Annuaire',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_month),
                label: 'Événements',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: 'Profil',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Feed extends StatelessWidget {
  final User user;
  final CommunityStore store;
  final VoidCallback onGuide, onPublish, onEvents, onDirectory;
  const _Feed({
    required this.user,
    required this.store,
    required this.onGuide,
    required this.onPublish,
    required this.onEvents,
    required this.onDirectory,
  });
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      children: [
        Text(
          'Bienvenue, ${user.name} !',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Guide du nouvel arrivant en Ontario',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: onGuide,
                  child: const Text('Découvrir le guide'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Raccourcis',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.campaign),
              label: const Text('Annonces'),
              onPressed: onPublish,
            ),
            ActionChip(
              avatar: const Icon(Icons.event),
              label: const Text('Événements'),
              onPressed: onEvents,
            ),
            ActionChip(
              avatar: const Icon(Icons.menu_book),
              label: const Text('Guide'),
              onPressed: onGuide,
            ),
            ActionChip(
              avatar: const Icon(Icons.store),
              label: const Text('Annuaire'),
              onPressed: onDirectory,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Fil d’actualité',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(onPressed: onPublish, child: const Text('Publier')),
          ],
        ),
        if (store.posts.isEmpty) const Text('Aucune publication.'),
        ...store.posts.map(
          (p) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(p.author),
                    subtitle: Text(p.city),
                  ),
                  Text(
                    p.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Chip(label: Text(p.category)),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => PostDetailsScreen(
                                store: store,
                                user: user,
                                postId: p.id,
                              ),
                            ),
                          ),
                          child: const Text('Voir le détail'),
                        ),
                      ),
                      Text('${p.comments.length} commentaires'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
