import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/app_header.dart';
import '../../outbox/presentation/outbox_controller.dart';
import '../../stock/presentation/catalog_controller.dart';

/// The signed-in app: header, the open tab and the bottom bar. While it is
/// on screen it keeps the phone's copy of the catalog fresh.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  static const _refreshEvery = Duration(minutes: 1);

  /// Costs nothing while there is nothing to send.
  static const _sendEvery = Duration(seconds: 15);

  late final AppLifecycleListener _lifecycle;
  Timer? _refreshTimer;
  Timer? _sendTimer;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _start, onPause: _stop);
    // Providers can't change while widgets are being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _start();
    });
  }

  void _start() {
    _stop();
    unawaited(_refresh());
    _refreshTimer = Timer.periodic(_refreshEvery, (_) => unawaited(_refresh()));
    _sendTimer = Timer.periodic(_sendEvery, (_) => unawaited(_send()));
  }

  void _stop() {
    _refreshTimer?.cancel();
    _sendTimer?.cancel();
  }

  Future<void> _send() => ref.read(outboxSenderProvider.notifier).flush();

  // First send, so the stock that comes back already counts it.
  Future<void> _refresh() async {
    await _send();
    if (mounted) await ref.read(catalogSyncProvider.notifier).sync();
  }

  @override
  void dispose() {
    _stop();
    _lifecycle.dispose();
    super.dispose();
  }

  // Tapping the open tab again goes back to its first screen.
  void _open(int index) =>
      widget.shell.goBranch(index, initialLocation: index == widget.shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final current = widget.shell.currentIndex;
    final unsent = ref.watch(outboxCountProvider);
    Widget tab(int index, IconData icon, IconData activeIcon, String label, {int badge = 0}) =>
        Expanded(
          child: _BarItem(
            icon: current == index ? activeIcon : icon,
            label: label,
            badge: badge,
            selected: current == index,
            onTap: () => _open(index),
          ),
        );

    return Scaffold(
      appBar: const AppHeader(),
      body: widget.shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tab(0, Icons.inventory_2_outlined, Icons.inventory_2, 'Stock'),
                tab(1, Icons.move_to_inbox_outlined, Icons.move_to_inbox, 'Entrada'),
                const Expanded(child: _ScanButton()),
                tab(2, Icons.local_shipping_outlined, Icons.local_shipping, 'Salida'),
                tab(
                  3,
                  Icons.cloud_upload_outlined,
                  Icons.cloud_upload,
                  'Pendientes',
                  badge: unsent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.navy : AppColors.mutedForeground;
    return Semantics(
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge.count(
              count: badge,
              isLabelVisible: badge > 0,
              backgroundColor: AppColors.danger,
              child: Icon(icon, color: color, size: 25),
            ),
            const SizedBox(height: 3),
            _BarLabel(label, color: color, bold: selected),
          ],
        ),
      ),
    );
  }
}

/// The main action: centred, larger and raised over the bar.
class _ScanButton extends StatelessWidget {
  const _ScanButton();

  @override
  Widget build(BuildContext context) {
    void open() => context.push(AppRoutes.scan);
    return Semantics(
      button: true,
      label: 'Escanear',
      excludeSemantics: true,
      onTap: open,
      child: GestureDetector(
        key: const Key('open-scanner'),
        behavior: HitTestBehavior.opaque,
        onTap: open,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: -18,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: const [
                    BoxShadow(color: Color(0x4013274F), blurRadius: 12, offset: Offset(0, 4)),
                  ],
                ),
                child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 28),
              ),
            ),
            const Positioned(
              top: 46,
              child: _BarLabel('Escanear', color: AppColors.navy, bold: true),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarLabel extends StatelessWidget {
  const _BarLabel(this.text, {required this.color, required this.bold});

  final String text;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    // The five labels share the width of the phone.
    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
    style: TextStyle(
      fontSize: 11.5,
      color: color,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
    ),
  );
}
