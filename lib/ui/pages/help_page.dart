import 'package:flutter/material.dart';

import '../shortcuts.dart';
import '../theme.dart';
import '../widgets/tiles.dart';
import 'page_scaffold.dart';

/// Mode d'emploi : préparer le téléphone (une seule fois), les solutions aux soucis
/// courants, puis les raccourcis de la fenêtre du téléphone.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      header: const PageHeader(title: 'Mode d\'emploi'),
      children: [
        const SectionTitle('Première connexion'),
        const Tile(
          child: StepList([
            'Sur le téléphone : Paramètres → À propos du téléphone → Informations sur le logiciel. Touchez 7 fois '
                '« Numéro de version ».',
            'Paramètres → Options de développement : activez « Débogage USB ».',
            'Branchez le téléphone au PC.',
            'Sur le téléphone : cochez « Toujours autoriser », puis touchez « Autoriser ».',
          ]),
        ),

        const SectionTitle('En cas de souci'),
        const Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _Tip('« Débogage USB » est grisé', 'Désactivez Paramètres → Sécurité et confidentialité → Blocage auto.'),
              _Tip(
                'Le téléphone n\'apparaît pas',
                'Changez de câble ou de prise USB. Sinon, installez le pilote « Samsung USB Driver ».',
              ),
              _Tip('L\'image saccade', 'Réglages → Qualité : « Fluide ».', last: true),
            ],
          ),
        ),

        const SectionTitle('Raccourcis'),
        Tile(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Column(
            children: [for (final (keys, effect) in shortcuts) ShortcutRow(keys: keys, effect: effect)],
          ),
        ),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.problem, this.solution, {this.last = false});

  final String problem;
  final String solution;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(problem, style: t.body.copyWith(fontWeight: FontWeight.w600)),
          Text(solution, style: t.secondary),
        ],
      ),
    );
  }
}
