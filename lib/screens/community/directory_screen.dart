import 'package:flutter/material.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});
  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  static const _items = [
    (
      'Épicerie Teranga',
      'Épiceries',
      'Toronto',
      'Produits sénégalais et africains',
    ),
    ('Coiffure SunuStyle', 'Services', 'Mississauga', 'Tresses et soins'),
    (
      'Cuisine Teranga',
      'Traiteurs',
      'Ottawa',
      'Cuisine sénégalaise et repas communautaires',
    ),
    (
      'Info Santé',
      'Santé',
      'Toronto',
      'Orientation vers des ressources de santé',
    ),
  ];
  String _category = 'Tous';
  String _search = '';
  @override
  Widget build(BuildContext context) {
    final items = _items.where(
      (b) =>
          (_category == 'Tous' || b.$2 == _category) &&
          '${b.$1} ${b.$3} ${b.$4}'.toLowerCase().contains(
            _search.toLowerCase(),
          ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Rechercher un service, commerce...',
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          children: ['Tous', 'Épiceries', 'Traiteurs', 'Santé', 'Services']
              .map(
                (c) => ChoiceChip(
                  label: Text(c),
                  selected: c == _category,
                  onSelected: (_) => setState(() => _category = c),
                ),
              )
              .toList(),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Text('Annuaire de démonstration — fiches fictives.'),
        ),
        if (items.isEmpty) const Center(child: Text('Aucun résultat.')),
        ...items.map(
          (b) => Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(child: Icon(Icons.storefront)),
                    title: Text(b.$1),
                    subtitle: Text('${b.$4}\n${b.$3}'),
                  ),
                  OutlinedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => BusinessDetailsScreen(
                          name: b.$1,
                          category: b.$2,
                          city: b.$3,
                          description: b.$4,
                        ),
                      ),
                    ),
                    child: const Text('Voir la fiche'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BusinessDetailsScreen extends StatelessWidget {
  final String name, category, city, description;
  const BusinessDetailsScreen({
    super.key,
    required this.name,
    required this.category,
    required this.city,
    required this.description,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Fiche du commerce')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.storefront, size: 80),
        const SizedBox(height: 16),
        Text(name, style: Theme.of(context).textTheme.headlineSmall),
        ListTile(leading: const Icon(Icons.category), title: Text(category)),
        ListTile(leading: const Icon(Icons.location_on), title: Text(city)),
        Text(description),
        const SizedBox(height: 20),
        const Text('Fiche fictive utilisée pour la démonstration du projet.'),
      ],
    ),
  );
}
