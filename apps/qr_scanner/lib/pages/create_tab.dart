import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../content.dart';
import '../history.dart';

enum CreateKind { link, wifi, phone, text }

class CreateTab extends StatefulWidget {
  const CreateTab({super.key, required this.history});
  final History history;

  @override
  State<CreateTab> createState() => _CreateTabState();
}

class _CreateTabState extends State<CreateTab> {
  CreateKind kind = CreateKind.link;
  final a = TextEditingController();
  final b = TextEditingController();
  final _key = GlobalKey();
  String? data;

  String? _build() {
    final x = a.text.trim(), y = b.text.trim();
    if (x.isEmpty) return null;
    return switch (kind) {
      CreateKind.link => x.contains('://') ? x : 'https://$x',
      CreateKind.wifi => wifiQr(x, y),
      CreateKind.phone => 'tel:${x.replaceAll(' ', '')}',
      CreateKind.text => x,
    };
  }

  Future<void> _share() async {
    final boundary = _key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null || data == null) return;
    final img = await boundary.toImage(pixelRatio: 3);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return;
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/qr_${DateTime.now().millisecondsSinceEpoch}.png');
    await f.writeAsBytes(bytes.buffer.asUint8List());
    await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'image/png')]));
    AdsService.instance.showInterstitialAtBreak();
  }

  @override
  void dispose() {
    a.dispose();
    b.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final (labelA, hintA, labelB) = switch (kind) {
      CreateKind.link => ('الرابط', 'example.com', null),
      CreateKind.wifi => ('اسم الشبكة', 'MyWiFi', 'كلمة المرور'),
      CreateKind.phone => ('رقم الهاتف', '+213 ...', null),
      CreateKind.text => ('النص', 'اكتب أي نص', null),
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        GlideSegmentedButton<CreateKind>(
          segments: const [
            ButtonSegment(value: CreateKind.link, icon: Icon(Icons.link_rounded), label: Text('رابط')),
            ButtonSegment(value: CreateKind.wifi, icon: Icon(Icons.wifi_rounded), label: Text('واي فاي')),
            ButtonSegment(value: CreateKind.phone, icon: Icon(Icons.call_rounded), label: Text('هاتف')),
            ButtonSegment(value: CreateKind.text, icon: Icon(Icons.notes_rounded), label: Text('نص')),
          ],
          selected: {kind},
          showSelectedIcon: false,
          onSelectionChanged: (v) => setState(() {
            kind = v.first;
            a.clear();
            b.clear();
            data = null;
          }),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: a,
          textDirection: kind == CreateKind.text ? null : TextDirection.ltr,
          keyboardType: kind == CreateKind.phone ? TextInputType.phone : (kind == CreateKind.link ? TextInputType.url : TextInputType.text),
          maxLines: kind == CreateKind.text ? 4 : 1,
          decoration: InputDecoration(labelText: labelA, hintText: hintA),
        ),
        if (labelB != null) ...[
          const SizedBox(height: 12),
          TextField(controller: b, textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: labelB, helperText: 'اتركها فارغة إن كانت الشبكة مفتوحة')),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            final d = _build();
            FocusScope.of(context).unfocus();
            setState(() => data = d);
            if (d != null) widget.history.add(Scan(raw: d, at: DateTime.now(), created: true));
          },
          icon: const Icon(Icons.qr_code_2_rounded),
          label: const Text('أنشئ الرمز'),
        ),
        if (data != null) ...[
          const SizedBox(height: 20),
          Center(
            child: RepaintBoundary(
              key: _key,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    QrImageView(data: data!, size: 220, backgroundColor: Colors.white, eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: Brand.greenDeep)),
                    const SizedBox(height: 6),
                    Text(ScanContent(data!).title, style: t.bodySmall, textDirection: TextDirection.ltr),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: _share, icon: const Icon(Icons.share_rounded), label: const Text('شارك الرمز صورة')),
        ],
      ],
    );
  }
}
