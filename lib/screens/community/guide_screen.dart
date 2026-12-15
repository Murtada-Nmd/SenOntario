import 'package:flutter/material.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});
  static const _topics = [
    (
      'Carte Santé (OHIP)',
      'Démarches et documents requis',
      'Consultez ServiceOntario pour vérifier votre admissibilité et les documents nécessaires avant de faire une demande.',
      Icons.health_and_safety,
    ),
    (
      'Logement et colocation',
      'Conseils et droits des locataires',
      'Vérifiez le bail, le budget et les règles de location. Consultez les ressources officielles de l’Ontario avant de signer.',
      Icons.home,
    ),
    (
      'Éducation et études',
      'Collèges, universités et équivalences',
      'Contactez le registrariat de votre établissement pour les exigences, les frais et les possibilités de reconnaissance des études.',
      Icons.school,
    ),
    (
      'Numéro d’assurance sociale (NAS)',
      'Démarches auprès de Service Canada',
      'Consultez Service Canada pour vérifier les documents requis et les conditions applicables à votre statut.',
      Icons.badge,
    ),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Guide du nouvel arrivant')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: const Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenue en Ontario !',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Les premières démarches pour préparer votre installation.',
                ),
              ],
            ),
          ),
        ),
        ..._topics.map(
          (t) => Card(
            child: ListTile(
              leading: Icon(t.$4),
              title: Text(t.$1),
              subtitle: Text(t.$2),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => GuideDetailsScreen(title: t.$1, body: t.$3),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class GuideDetailsScreen extends StatelessWidget {
  final String title, body;
  const GuideDetailsScreen({
    super.key,
    required this.title,
    required this.body,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Guide')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        Text(body),
        const SizedBox(height: 20),
        const Text(
          'Information générale : vérifiez toujours les conditions auprès des organismes officiels.',
        ),
      ],
    ),
  );
}
