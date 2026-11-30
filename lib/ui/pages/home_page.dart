import 'package:flutter/material.dart';

import '../../models/phone.dart';
import '../../state/phone_controller.dart';
import '../../state/phone_scope.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/tiles.dart';
import 'help_page.dart';
import 'page_scaffold.dart';
import 'settings_page.dart';
import 'wifi_page.dart';

void _open(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

/// Page d'accueil : les téléphones, et pour chacun le bouton qui affiche son écran. Rien d'autre :
/// le mode d'emploi, les raccourcis et les réglages sont derrière les deux boutons de l'en-tête.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PhoneScope.of(context);
    final phones = controller.phones;
    // Les téléphones mémorisés en Wi-Fi mais absents : un clic pour les reconnecter.
    final away = controller.settings.wifi.where((w) => !controller.isConnected(w)).toList();
    final searching = controller.service == ServiceState.starting && controller.tools.complete;

    return AppPage(
      header: const _HomeHeader(),
      children: [
        const NoticeArea(),
        if (!controller.tools.complete)
          const _Banner(error: true, message: 'Programmes scrcpy et adb introuvables : réinstallez sPhone.')
        else if (controller.service == ServiceState.failed)
          _Banner(error: true, busy: true, message: '${controller.serviceError} Nouvel essai…'),
        if (phones.isEmpty && away.isEmpty)
          searching
              ? const MessageBanner(busy: true, message: 'Recherche des téléphones…')
              : EmptyHint(
                  icon: Icons.smartphone_rounded,
                  title: 'Aucun téléphone',
                  text: 'Branchez-le au PC avec un câble USB.',
                  action: AppButton(
                    label: 'Mode d\'emploi',
                    icon: Icons.help_outline_rounded,
                    onPressed: () => _open(context, const HelpPage()),
                  ),
                ),
        for (final phone in phones)
          Padding(
            padding: const EdgeInsets.only(bottom: Dim.gap),
            child: _PhoneTile(phone: phone),
          ),
        for (final entry in away)
          Padding(
            padding: const EdgeInsets.only(bottom: Dim.gap),
            child: _AwayTile(entry: entry),
          ),
        const SizedBox(height: Dim.gap),
        AppButton(
          label: 'Connecter en Wi-Fi',
          icon: Icons.wifi_rounded,
          expand: true,
          onPressed: () => _open(context, const WifiPage()),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message, this.error = false, this.busy = false});

  final String message;
  final bool error;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dim.gap),
      child: MessageBanner(error: error, busy: busy, message: message),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset('assets/branding/logo.png', height: 44, filterQuality: FilterQuality.medium),
        const SizedBox(width: 10),
        Expanded(child: Text('sPhone', style: context.text.pageTitle)),
        SquareButton(
          icon: Icons.help_outline_rounded,
          tooltip: 'Mode d\'emploi et raccourcis',
          onPressed: () => _open(context, const HelpPage()),
        ),
        const SizedBox(width: 8),
        SquareButton(
          icon: Icons.tune_rounded,
          tooltip: 'Réglages',
          onPressed: () => _open(context, const SettingsPage()),
        ),
      ],
    );
  }
}

/// Un téléphone : son état, et les actions possibles. Ambré quand son écran est affiché.
class _PhoneTile extends StatelessWidget {
  const _PhoneTile({required this.phone});

  final Phone phone;

  String _status(bool mirroring, LinkKind? mirrorKind) {
    if (mirroring) return 'Écran affiché · ${mirrorKind == LinkKind.wifi ? 'Wi-Fi' : 'USB'}';
    if (phone.hasUsb && phone.hasWifi) return 'USB et Wi-Fi';
    if (phone.hasUsb) return 'Branché en USB';
    if (phone.hasWifi) return 'Connecté en Wi-Fi';
    if (phone.needsAuthorization) return 'À autoriser sur le téléphone';
    if (phone.links.any((l) => l.state == LinkState.connecting)) return 'Connexion…';
    return 'Ne répond pas';
  }

  @override
  Widget build(BuildContext context) {
    final controller = PhoneScope.of(context);
    final c = context.colors;
    final t = context.text;
    final mirroring = controller.isMirroring(phone);
    final wifiOnly = phone.linkOf(LinkKind.usb) == null;

    return Tile(
      active: mirroring,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconBadge(
                icon: wifiOnly ? Icons.wifi_rounded : Icons.usb_rounded,
                tone: mirroring ? BadgeTone.onActive : BadgeTone.neutral,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      phone.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.itemTitle.copyWith(color: mirroring ? c.onActive : c.text),
                    ),
                    Text(
                      _status(mirroring, controller.session?.kind),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.secondary.copyWith(color: mirroring ? c.onActive.withValues(alpha: 0.8) : c.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (phone.ready) ...[
            if (mirroring)
              AppButton(
                label: 'Arrêter l\'affichage',
                icon: Icons.stop_rounded,
                expand: true,
                onPressed: controller.stopMirror,
              )
            else
              AppButton(
                label: 'Afficher l\'écran',
                icon: Icons.play_arrow_rounded,
                kind: ButtonKind.primary,
                expand: true,
                onPressed: controller.tools.complete ? () => controller.startMirror(phone) : null,
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (phone.hasUsb && !phone.hasWifi) ...[
                  Expanded(
                    child: AppButton(
                      label: 'Passer en Wi-Fi',
                      icon: Icons.wifi_rounded,
                      compact: true,
                      expand: true,
                      busy: controller.isBusy('wifi:${phone.id}'),
                      onPressed: () => controller.enableWifi(phone),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: AppButton(
                    label: 'Capture',
                    icon: Icons.photo_camera_outlined,
                    compact: true,
                    expand: true,
                    busy: controller.isBusy('shot:${phone.id}'),
                    onPressed: () => controller.takeScreenshot(phone),
                  ),
                ),
              ],
            ),
          ] else
            Text(
              phone.needsAuthorization
                  ? 'Sur le téléphone : cochez « Toujours autoriser », puis touchez « Autoriser ».'
                  : 'Déverrouillez le téléphone ou rebranchez le câble.',
              style: t.secondary,
            ),
        ],
      ),
    );
  }
}

/// Un téléphone mémorisé en Wi-Fi mais pas connecté : reconnexion en un clic.
class _AwayTile extends StatelessWidget {
  const _AwayTile({required this.entry});

  final WifiAddress entry;

  @override
  Widget build(BuildContext context) {
    final controller = PhoneScope.of(context);
    final t = context.text;
    return Tile(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Row(
        children: [
          const IconBadge(icon: Icons.wifi_off_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  entry.name.isEmpty ? entry.address : entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.itemTitle,
                ),
                Text('Wi-Fi · non connecté', maxLines: 1, overflow: TextOverflow.ellipsis, style: t.secondary),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppButton(
            label: 'Connecter',
            compact: true,
            busy: controller.isBusy('connect:${entry.address}'),
            onPressed: () => controller.connectAddress(entry.address, name: entry.name),
          ),
        ],
      ),
    );
  }
}
