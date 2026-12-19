import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../history.dart';
import 'result_sheet.dart';

class ScanTab extends StatefulWidget {
  const ScanTab({super.key, required this.history});
  final History history;

  @override
  State<ScanTab> createState() => _ScanTabState();
}

class _ScanTabState extends State<ScanTab> {
  final controller = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates, autoStart: !isRunningTests);
  bool showing = false;

  Future<void> _handle(String raw, String format) async {
    if (showing || raw.isEmpty) return;
    showing = true;
    widget.history.add(Scan(raw: raw, at: DateTime.now(), format: format));
    await controller.stop();
    if (!mounted) return;
    await showResult(context, raw, format: format);
    showing = false;
    AdsService.instance.showInterstitialAtBreak();
    if (mounted) await controller.start();
  }

  static String fmt(BarcodeFormat f) => switch (f) {
        BarcodeFormat.qrCode => 'QR',
        BarcodeFormat.ean13 => 'EAN-13',
        BarcodeFormat.ean8 => 'EAN-8',
        BarcodeFormat.upcA => 'UPC-A',
        BarcodeFormat.upcE => 'UPC-E',
        BarcodeFormat.code128 => 'Code 128',
        BarcodeFormat.code39 => 'Code 39',
        BarcodeFormat.dataMatrix => 'Data Matrix',
        BarcodeFormat.pdf417 => 'PDF417',
        BarcodeFormat.aztec => 'Aztec',
        _ => 'باركود',
      };

  Future<void> _fromGallery() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;
    try {
      final cap = await controller.analyzeImage(file.path);
      final b = cap?.barcodes.firstOrNull;
      if (b?.rawValue == null) {
        if (mounted) showSnack(context, 'لم نجد رمزًا في هذه الصورة');
        return;
      }
      await _handle(b!.rawValue!, fmt(b.format));
    } catch (_) {
      if (mounted) showSnack(context, 'تعذرت قراءة الصورة');
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isRunningTests)
                    const ColoredBox(color: Colors.black)
                  else
                    MobileScanner(
                      controller: controller,
                      onDetect: (cap) {
                        final b = cap.barcodes.firstOrNull;
                        if (b?.rawValue != null) _handle(b!.rawValue!, fmt(b.format));
                      },
                      errorBuilder: (context, e) => ColoredBox(
                        color: Colors.black,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              e.errorCode == MobileScannerErrorCode.permissionDenied
                                  ? 'اسمح للتطبيق باستعمال الكاميرا من إعدادات الهاتف، أو امسح من صورة.'
                                  : 'تعذر تشغيل الكاميرا. يمكنك المسح من صورة.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  const Center(child: _Frame()),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: ValueListenableBuilder(
                      valueListenable: controller,
                      builder: (context, st, _) => IconButton.filled(
                        style: IconButton.styleFrom(backgroundColor: Colors.black45),
                        tooltip: 'الفلاش',
                        onPressed: st.torchState == TorchState.unavailable ? null : controller.toggleTorch,
                        icon: Icon(st.torchState == TorchState.on ? Icons.flash_on_rounded : Icons.flash_off_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Text('وجّه الكاميرا نحو الرمز', textAlign: TextAlign.center, style: t.titleSmall?.copyWith(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: OutlinedButton.icon(onPressed: _fromGallery, icon: const Icon(Icons.photo_library_rounded), label: const Text('امسح من صورة')),
        ),
      ],
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame();

  @override
  Widget build(BuildContext context) => Container(
        width: 230,
        height: 230,
        decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 3), borderRadius: BorderRadius.circular(22)),
      );
}
