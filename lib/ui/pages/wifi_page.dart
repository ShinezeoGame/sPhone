import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/phone.dart';
import '../../state/phone_controller.dart';
import '../../state/phone_scope.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/tiles.dart';
import 'page_scaffold.dart';

/// Connexion d'un téléphone en Wi-Fi : avec le câble (le plus simple), sans câble
/// (débogage sans fil d'Android 11+), ou par une adresse déjà connue. En bas, les
/// téléphones mémorisés, que l'on peut oublier.
class WifiPage extends StatefulWidget {
  const WifiPage({super.key});

  @override
  State<WifiPage> createState() => _WifiPageState();
}

class _WifiPageState extends State<WifiPage> {
  final _pairAddress = TextEditingController();
  final _pairCode = TextEditingController();
  final _address = TextEditingController();
  Timer? _timer;
  PhoneController? _controller;
  bool _connecting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final controller = _controller = PhoneScope.read(context);
    // Tant que la page est ouverte, on guette les téléphones qui s'annoncent sur le réseau.
    unawaited(controller.refreshNearby());
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => controller.refreshNearby());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pairAddress.dispose();
    _pairCode.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _pair() async {
    final ok = await _controller!.pair(_pairAddress.text, _pairCode.text);
    if (ok && mounted) _pairCode.clear();
  }

  Future<void> _connect() async {
    setState(() => _connecting = true);
    final ok = await _controller!.connectAddress(_address.text);
    if (!mounted) return;
    setState(() => _connecting = false);
    if (ok) _address.clear();
  }

  @override
  Widget build(BuildContext context) {
    final controller = PhoneScope.of(context);
    final t = context.text;
    final usbPhones = controller.phones.where((p) => p.hasUsb).toList();
    final pairing = controller.nearby.where((s) => s.pairing).toList();
    final connectable = controller.nearby.where((s) => !s.pairing).toList();
    final saved = controller.settings.wifi;

    // Le téléphone affiche l'écran d'association : son adresse est préremplie.
    if (pairing.isNotEmpty && _pairAddress.text.isEmpty) {
      _pairAddress.text = pairing.first.address;
    }

    return AppPage(
      header: const PageHeader(title: 'Connexion Wi-Fi'),
      children: [
        const NoticeArea(),
        Text('Le téléphone et le PC doivent être sur le même Wi-Fi.', style: t.secondary),

        const SectionTitle('Avec le câble'),
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (usbPhones.isEmpty)
                const AppButton(
                  label: 'Aucun téléphone branché en USB',
                  icon: Icons.usb_off_rounded,
                  expand: true,
                  onPressed: null,
                )
              else
                for (final (index, phone) in usbPhones.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
                    child: AppButton(
                      label: phone.hasWifi ? '${phone.name} : Wi-Fi déjà actif' : 'Activer le Wi-Fi sur ${phone.name}',
                      icon: Icons.wifi_rounded,
                      kind: phone.hasWifi ? ButtonKind.secondary : ButtonKind.primary,
                      expand: true,
                      busy: controller.isBusy('wifi:${phone.id}'),
                      onPressed: phone.hasWifi ? null : () => controller.enableWifi(phone),
                    ),
                  ),
              const SizedBox(height: 8),
              Text('Ensuite, débranchez le câble.', style: t.caption),
            ],
          ),
        ),

        const SectionTitle('Sans câble'),
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const StepList([
                'Sur le téléphone : Options de développement → Débogage sans fil → Associer avec un code.',
                'Recopiez ici l\'adresse et le code.',
              ]),
              const SizedBox(height: 14),
              TextField(
                controller: _pairAddress,
                style: t.body,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'Adresse', hintText: '192.168.1.20:37123'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pairCode,
                      style: t.body,
                      keyboardType: TextInputType.number,
                      onSubmitted: (_) => _pair(),
                      decoration: const InputDecoration(labelText: 'Code', hintText: '123456'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  AppButton(
                    label: 'Associer',
                    kind: ButtonKind.primary,
                    busy: controller.isBusy('pair'),
                    onPressed: _pair,
                  ),
                ],
              ),
              for (final service in connectable) _NearbyRow(service: service),
            ],
          ),
        ),

        const SectionTitle('Par son adresse'),
        Tile(
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _address,
                  style: t.body,
                  keyboardType: TextInputType.url,
                  onSubmitted: (_) => _connect(),
                  decoration: const InputDecoration(labelText: 'Adresse IP', hintText: '192.168.1.20'),
                ),
              ),
              const SizedBox(width: 10),
              AppButton(label: 'Connecter', busy: _connecting, onPressed: _connect),
            ],
          ),
        ),

        if (saved.isNotEmpty) ...[
          const SectionTitle('Mémorisés'),
          Tile(
            padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [for (final entry in saved) _SavedRow(entry: entry)],
            ),
          ),
        ],
      ],
    );
  }
}

/// Un téléphone détecté sur le réseau, prêt à être connecté.
class _NearbyRow extends StatelessWidget {
  const _NearbyRow({required this.service});

  final NearbyService service;

  @override
  Widget build(BuildContext context) {
    final controller = PhoneScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Icon(Icons.wifi_tethering_rounded, size: 20, color: context.colors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(service.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.body),
          ),
          AppButton(
            label: 'Connecter',
            compact: true,
            busy: controller.isBusy('connect:${service.address}'),
            onPressed: () => controller.connectAddress(service.address, remember: false),
          ),
        ],
      ),
    );
  }
}

/// Un téléphone mémorisé : son état, et le bouton pour l'oublier.
class _SavedRow extends StatelessWidget {
  const _SavedRow({required this.entry});

  final WifiAddress entry;

  @override
  Widget build(BuildContext context) {
    final controller = PhoneScope.of(context);
    final c = context.colors;
    final t = context.text;
    final connected = controller.isConnected(entry);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          StatusDot(color: connected ? c.success : c.textFaint),
          const SizedBox(width: 10),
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
                Text(entry.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.secondary),
              ],
            ),
          ),
          SquareButton(
            icon: Icons.delete_outline_rounded,
            tooltip: 'Oublier ce téléphone',
            onPressed: () => controller.forgetWifi(entry),
          ),
        ],
      ),
    );
  }
}
