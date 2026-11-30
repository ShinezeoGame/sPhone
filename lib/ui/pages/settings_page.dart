import 'package:flutter/material.dart';

import '../../data/scrcpy.dart';
import '../../data/settings.dart';
import '../../state/phone_scope.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/tiles.dart';
import 'page_scaffold.dart';

/// Réglages : un intitulé clair par réglage, sans explication, sauf quand il faut agir sur
/// le téléphone (clavier physique).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PhoneScope.of(context);
    final s = controller.settings;
    final t = context.text;
    final readyPhone = controller.phones.where((p) => p.ready).firstOrNull;

    void set(Settings next) => controller.updateSettings(next);

    return AppPage(
      header: const PageHeader(title: 'Réglages'),
      children: [
        const NoticeArea(),
        if (controller.session != null) const MessageBanner(message: 'S\'applique au prochain affichage.'),

        const SectionTitle('Fenêtre'),
        Tile(
          child: Column(
            children: [
              SettingBlock(
                title: 'Taille',
                child: Segmented<WindowSize>(
                  values: WindowSize.values,
                  selected: s.windowSize,
                  labelOf: (v) => switch (v) {
                    WindowSize.compact => 'Petite',
                    WindowSize.medium => 'Moyenne',
                    WindowSize.large => 'Grande',
                    WindowSize.auto => 'Maximale',
                  },
                  onSelected: (v) => set(s.copyWith(windowSize: v)),
                ),
              ),
              SettingRow(
                title: 'Toujours au premier plan',
                trailing: AppSwitch(
                  value: s.alwaysOnTop,
                  onChanged: (v) => set(s.copyWith(alwaysOnTop: v)),
                ),
              ),
              SettingRow(
                title: 'Afficher dès la connexion',
                trailing: AppSwitch(
                  value: s.autoStart,
                  onChanged: (v) => set(s.copyWith(autoStart: v)),
                ),
              ),
              SettingRow(
                title: 'Réduire sPhone pendant l\'affichage',
                trailing: AppSwitch(
                  value: s.minimize,
                  onChanged: (v) => set(s.copyWith(minimize: v)),
                ),
              ),
            ],
          ),
        ),

        const SectionTitle('Image et son'),
        Tile(
          child: Column(
            children: [
              SettingBlock(
                title: 'Qualité',
                child: Segmented<Quality>(
                  values: Quality.values,
                  selected: s.quality,
                  labelOf: (v) => switch (v) {
                    Quality.smooth => 'Fluide',
                    Quality.balanced => 'Équilibrée',
                    Quality.sharp => 'Nette',
                  },
                  onSelected: (v) => set(s.copyWith(quality: v)),
                ),
              ),
              SettingRow(
                title: 'Son sur le PC',
                trailing: AppSwitch(
                  value: s.audio,
                  onChanged: (v) => set(s.copyWith(audio: v)),
                ),
              ),
            ],
          ),
        ),

        const SectionTitle('Téléphone'),
        Tile(
          child: Column(
            children: [
              SettingRow(
                title: 'Éteindre son écran pendant l\'affichage',
                trailing: AppSwitch(
                  value: s.screenOff,
                  onChanged: (v) => set(s.copyWith(screenOff: v)),
                ),
              ),
              SettingRow(
                title: 'Le verrouiller à la fermeture',
                trailing: AppSwitch(
                  value: s.lockOnClose,
                  onChanged: (v) => set(s.copyWith(lockOnClose: v)),
                ),
              ),
            ],
          ),
        ),

        const SectionTitle('Clavier'),
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingBlock(
                title: 'Saisie',
                subtitle: s.keyboard == KeyboardMode.physical
                    ? 'Sur le téléphone, choisissez la disposition « Français (AZERTY) ».'
                    : null,
                child: Segmented<KeyboardMode>(
                  values: KeyboardMode.values,
                  selected: s.keyboard,
                  labelOf: (v) => switch (v) {
                    KeyboardMode.simple => 'Simple',
                    KeyboardMode.physical => 'Clavier physique',
                  },
                  onSelected: (v) => set(s.copyWith(keyboard: v)),
                ),
              ),
              if (s.keyboard == KeyboardMode.physical) ...[
                const SizedBox(height: 4),
                AppButton(
                  label: 'Régler la disposition sur le téléphone',
                  icon: Icons.keyboard_alt_outlined,
                  expand: true,
                  onPressed: readyPhone == null ? null : () => controller.openKeyboardSettings(readyPhone),
                ),
                const SizedBox(height: 6),
              ],
            ],
          ),
        ),

        const SectionTitle('Thème'),
        Tile(
          child: Segmented<AppThemeMode>(
            values: AppThemeMode.values,
            selected: s.theme,
            labelOf: (v) => switch (v) {
              AppThemeMode.auto => 'Automatique',
              AppThemeMode.light => 'Clair',
              AppThemeMode.dark => 'Sombre',
            },
            onSelected: (v) => set(s.copyWith(theme: v)),
          ),
        ),

        const SizedBox(height: Dim.sectionGap),
        Text(
          'Avec scrcpy $scrcpyVersion et adb, logiciels libres sous licence Apache 2.0.',
          textAlign: TextAlign.center,
          style: t.caption,
        ),
      ],
    );
  }
}
