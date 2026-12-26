import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../domain/barcode_scan.dart';

/// The camera view, handing over each trusted code it sees (the same one
/// several times a second). A provider so tests can stand in for the camera.
final scannerCameraProvider = Provider<Widget Function(ValueChanged<String> onCode)>(
  (ref) =>
      (onCode) => ScannerCamera(onCode: onCode),
);

class ScannerCamera extends StatefulWidget {
  const ScannerCamera({super.key, required this.onCode});

  final ValueChanged<String> onCode;

  @override
  State<ScannerCamera> createState() => _ScannerCameraState();
}

class _ScannerCameraState extends State<ScannerCamera> {
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.itf14,
      BarcodeFormat.code128,
    ],
    // Enough detail for the thin bars of a small pack.
    cameraResolution: const Size(1280, 720),
    detectionTimeoutMs: 150,
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Another app may need the camera while this one is hidden.
    _lifecycle = AppLifecycleListener(onHide: () => unawaited(_controller.stop()), onShow: _start);
  }

  Future<void> _start() async {
    try {
      await _controller.start();
    } on MobileScannerException {
      // Already starting, or shown by errorBuilder.
    }
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final code = normalizeScannedCode(barcode.rawValue ?? '');
      if (isTrustedCameraRead(code, isCode128: barcode.format == BarcodeFormat.code128)) {
        widget.onCode(code);
        return;
      }
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            // Only what is on screen: the camera sees more than it shows.
            scanWindow: Offset.zero & constraints.biggest,
            errorBuilder: (context, error) => _CameraProblem(error: error, onRetry: _start),
          ),
          const IgnorePointer(child: CustomPaint(painter: ScanFramePainter())),
          Positioned(
            right: 12,
            bottom: 12,
            child: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, state, _) {
                if (!state.isRunning || state.torchState == TorchState.unavailable) {
                  return const SizedBox.shrink();
                }
                final on = state.torchState == TorchState.on;
                return IconButton.filled(
                  tooltip: on ? 'Apagar linterna' : 'Encender linterna',
                  onPressed: _controller.toggleTorch,
                  style: IconButton.styleFrom(
                    backgroundColor: on ? Colors.white : Colors.black54,
                    foregroundColor: on ? Colors.black : Colors.white,
                    fixedSize: const Size.square(48),
                  ),
                  icon: Icon(on ? Icons.flashlight_on : Icons.flashlight_off),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraProblem extends StatelessWidget {
  const _CameraProblem({required this.error, required this.onRetry});

  final MobileScannerException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.no_photography_outlined, color: Colors.white, size: 36),
              const SizedBox(height: 10),
              Text(
                denied
                    ? 'Falta el permiso de la cámara. Si no aparece la pregunta, actívalo en Ajustes → Aplicaciones → NaveXpress → Permisos.'
                    : 'No se pudo abrir la cámara. Cierra otras apps que la usen.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Four corners in the middle, showing where to put the code.
class ScanFramePainter extends CustomPainter {
  const ScanFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * 0.74,
      height: size.height * 0.46,
    );
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    const arm = 26.0;
    for (final (corner, dx, dy) in [
      (frame.topLeft, arm, arm),
      (frame.topRight, -arm, arm),
      (frame.bottomLeft, arm, -arm),
      (frame.bottomRight, -arm, -arm),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx + dx, corner.dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(corner.dx, corner.dy + dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ScanFramePainter oldDelegate) => false;
}
