/// Raccourcis de la fenêtre du téléphone (ceux de scrcpy), dans l'ordre d'utilité.
const shortcuts = <(List<String> keys, String effect)>[
  (['Clic'], 'Toucher l\'écran'),
  (['Clic droit'], 'Retour'),
  (['Clic molette'], 'Accueil'),
  (['Alt', 'S'], 'Applications récentes'),
  (['Ctrl', 'C'], 'Copier vers le PC'),
  (['Ctrl', 'V'], 'Coller depuis le PC'),
  (['Alt', '↑'], 'Monter le son'),
  (['Alt', '↓'], 'Baisser le son'),
  (['Alt', 'N'], 'Notifications'),
  (['Alt', 'P'], 'Marche / veille'),
  (['Alt', 'R'], 'Pivoter'),
  (['Alt', 'F'], 'Plein écran'),
  (['Ctrl', 'Clic'], 'Zoomer'),
  (['Glisser'], 'Envoyer un fichier (un APK s\'installe)'),
];
