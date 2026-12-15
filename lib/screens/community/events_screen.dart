import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EventsScreen extends StatelessWidget {
  final int userId;
  const EventsScreen({super.key, required this.userId});
  @override
  Widget build(BuildContext context) {
    const items = [
      (
        'gala',
        'Gala de la Fête de l’Indépendance',
        '4 avril',
        'Toronto Downtown',
        Icons.celebration,
      ),
      (
        'network',
        'Rencontre Réseau & Intégration',
        '15 novembre',
        'Ottawa',
        Icons.groups,
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'À venir',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const Text('Événements fictifs de démonstration'),
        const SizedBox(height: 12),
        ...items.map(
          (e) => Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 100,
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(e.$5, size: 50),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e.$3} • ${e.$4}'),
                      const SizedBox(height: 8),
                      Text(e.$2, style: Theme.of(context).textTheme.titleLarge),
                      const Text('Organisé par SenOntario'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => EventDetailsScreen(
                              userId: userId,
                              eventId: e.$1,
                              title: e.$2,
                              date: e.$3,
                              location: e.$4,
                            ),
                          ),
                        ),
                        child: const Text('Voir / Je participe'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class EventDetailsScreen extends StatefulWidget {
  final int userId;
  final String eventId, title, date, location;
  const EventDetailsScreen({
    super.key,
    required this.userId,
    required this.eventId,
    required this.title,
    required this.date,
    required this.location,
  });
  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  bool _registered = false;
  bool _busy = true;
  String get _key => 'event_${widget.userId}_${widget.eventId}';
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (mounted) setState(() => _registered = p.getBool(_key) ?? false);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggle() async {
    setState(() => _busy = true);
    try {
      final p = await SharedPreferences.getInstance();
      final next = !_registered;
      if (!await p.setBool(_key, next)) throw StateError('Échec');
      if (!mounted) return;
      setState(() => _registered = next);
      if (next) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Inscription confirmée !'),
            content: Text(
              '${widget.title}\n${widget.date}\n${widget.location}\nRéservation locale de démonstration.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Fermer'),
              ),
            ],
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de modifier la participation.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Événement')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.event, size: 80),
        const SizedBox(height: 20),
        Text(widget.title, style: Theme.of(context).textTheme.headlineSmall),
        ListTile(
          leading: const Icon(Icons.calendar_month),
          title: Text(widget.date),
        ),
        ListTile(
          leading: const Icon(Icons.location_on),
          title: Text(widget.location),
        ),
        const Text('Rencontre communautaire — données fictives du prototype.'),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _busy ? null : _toggle,
          child: Text(
            _registered ? 'Annuler ma participation' : 'Je participe',
          ),
        ),
        if (_registered)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Participation enregistrée sur cet appareil.'),
          ),
      ],
    ),
  );
}
