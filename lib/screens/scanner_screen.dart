import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_scan_app_v2/models/escaneo_qr.dart';
import 'package:qr_scan_app_v2/services/qr_service.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:share_plus/share_plus.dart';

class ScannerScreen extends StatefulWidget {
  final QRService service;
  const ScannerScreen({super.key, required this.service});
  @override
  State<ScannerScreen> createState() => _ScannerState();
}

class _ScannerState extends State<ScannerScreen> {
  final _ctrl = MobileScannerController();
  String _ultimo = 'Sin escanear';
  bool _isHandling = false;

  Future<void> _mostrarAcciones(EscaneoQR e) async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copiar contenido'),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: e.contenido));
                if (mounted) Navigator.pop(ctx);
              },
            ),
            if (e.tipo == TipoQR.url)
              ListTile(
                leading: const Icon(Icons.open_in_browser),
                title: const Text('Abrir en navegador'),
                onTap: () async {
                  final ok = await launchUrlString(
                    e.contenido,
                    mode: LaunchMode.externalApplication,
                  );
                  // ignoramos resultado; cerramos sheet de todas formas
                  if (mounted) Navigator.pop(ctx);
                },
              ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Compartir'),
              onTap: () async {
                await Share.share(e.contenido);
                if (mounted) Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _detectar(BarcodeCapture cap) async {
    final raw = cap.barcodes.isNotEmpty ? cap.barcodes.first.rawValue : null;
    if (raw == null) return;
    if (_isHandling) return;
    _isHandling = true;
    await _ctrl.stop();
    final e = EscaneoQR.fromTexto(raw);
    widget.service.agregar(e);
    setState(() => _ultimo = raw);
    if (!mounted) return;
    await _mostrarAcciones(e);
    await _ctrl.start();
    _isHandling = false;
  }

  @override
  Widget build(BuildContext ctx) => Column(
    children: [
      Expanded(
        child: MobileScanner(controller: _ctrl, onDetect: _detectar),
      ),
      Text(_ultimo),
    ],
  );
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }
}
