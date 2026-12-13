import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../games.dart';
import '../store.dart';
import 'round_sheet.dart';

/// شاشة الصكة: المجموع، الجولات، إضافة جولة، تراجع، مشاركة.
class MatchPage extends StatefulWidget {
  const MatchPage({
    super.key,
    required this.store,
    required this.match,
    this.readOnly = false,
  });

  final MatchStore store;
  final Match match;

  /// عرض صكة من السجل دون تعديل.
  final bool readOnly;

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  late Match _m = widget.match;
  final _boardKey = GlobalKey();

  Future<void> _persist() async {
    if (widget.readOnly) return;
    await widget.store.saveCurrent(_m);
  }

  Future<void> _addRound() async {
    final values = await showRoundSheet(context, match: _m);
    if (values == null) return;
    setState(() => _m.rounds.add(values));
    await _afterChange();
  }

  Future<void> _editRound(int index) async {
    final values = await showRoundSheet(context, match: _m, initial: _m.rounds[index]);
    if (values == null) return;
    setState(() => _m.rounds[index] = values);
    await _afterChange();
  }

  Future<void> _deleteRound(int index) async {
    final ok = await confirmDialog(context,
        title: 'حذف الجولة ${index + 1}؟', confirmText: 'حذف', destructive: true);
    if (!ok) return;
    setState(() => _m.rounds.removeAt(index));
    await _afterChange();
  }

  Future<void> _undo() async {
    if (_m.rounds.isEmpty) return;
    final removed = _m.rounds.removeLast();
    setState(() {});
    await _persist();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('حُذفت آخر جولة'),
        action: SnackBarAction(
          label: 'إرجاع',
          onPressed: () async {
            setState(() => _m.rounds.add(removed));
            await _afterChange();
          },
        ),
      ));
  }

  Future<void> _afterChange() async {
    await _persist();
    if (!mounted) return;
    if (_m.isFinished) {
      await _onFinished();
    } else if (_m.isTieBreakNeeded) {
      showSnack(context, 'تعادل في الصدارة، العبوا جولة فاصلة');
    }
  }

  Future<void> _onFinished() async {
    _m.finishedAt = DateTime.now();
    await widget.store.addToHistory(_m);
    await widget.store.saveCurrent(_m);
    if (!mounted) return;
    final choice = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final w = _m.winner!;
        return AlertDialog(
          icon: const Icon(Icons.emoji_events, size: 48, color: Color(0xFFFFB300)),
          title: Text('مبروك ${_m.names[w]}'),
          content: Text(
            'فاز بالصكة بمجموع ${_m.totals[w]}.\n'
            'النتيجة: ${[for (var i = 0; i < _m.sides; i++) '${_m.names[i]} ${_m.totals[i]}'].join(' • ')}',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, 'share'), child: const Text('مشاركة')),
            TextButton(onPressed: () => Navigator.pop(ctx, 'close'), child: const Text('إغلاق')),
            FilledButton(onPressed: () => Navigator.pop(ctx, 'again'), child: const Text('صكة جديدة')),
          ],
        );
      },
    );
    if (!mounted) return;
    switch (choice) {
      case 'share':
        await _share();
      case 'again':
        _rematch();
      default:
        break;
    }
  }

  void _rematch() {
    // نقطة توقف طبيعية بين صكتين: هنا فقط يظهر الإعلان البيني (مع حد زمني).
    AdsService.instance.showInterstitialAtBreak();
    setState(() => _m = _m.rematch(newId()));
    _persist();
  }

  Future<void> _share() async {
    try {
      final boundary =
          _boardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      final bytes = data.buffer.asUint8List();
      await SharePlus.instance.share(ShareParams(
        text: 'نتيجة صكة ${presetById(_m.presetId).name} من تطبيق ${appConfig.appName}\n${appConfig.playStoreUrl}',
        files: [XFile.fromData(bytes, mimeType: 'image/png', name: 'sakka.png')],
        fileNameOverrides: const ['sakka.png'],
      ));
    } catch (_) {
      if (mounted) showSnack(context, 'تعذرت المشاركة');
    }
  }

  @override
  Widget build(BuildContext context) {
    final preset = presetById(_m.presetId);
    final finished = _m.isFinished;
    return AdScaffold(
      appBar: AppBar(
        title: Text('صكة ${preset.name}'),
        actions: [
          if (!widget.readOnly)
            IconButton(
              tooltip: 'تراجع عن آخر جولة',
              onPressed: _m.rounds.isEmpty ? null : _undo,
              icon: const Icon(Icons.undo),
            ),
          IconButton(
            tooltip: 'مشاركة النتيجة كصورة',
            onPressed: _share,
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      floatingActionButton: widget.readOnly
          ? null
          : finished
              ? FloatingActionButton.extended(
                  onPressed: _rematch,
                  icon: const Icon(Icons.replay),
                  label: const Text('صكة جديدة'),
                )
              : FloatingActionButton.extended(
                  onPressed: _addRound,
                  icon: const Icon(Icons.add),
                  label: const Text('جولة جديدة'),
                ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          RepaintBoundary(
            key: _boardKey,
            child: _ScoreBoard(match: _m, presetName: preset.name),
          ),
          if (_m.rounds.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: EmptyState(
                icon: Icons.style,
                title: 'لا توجد جولات بعد',
                subtitle: 'اضغط "جولة جديدة" بعد كل جولة لإدخال النتيجة.',
              ),
            )
          else
            _RoundsTable(
              match: _m,
              onTap: widget.readOnly ? null : _editRound,
              onLongPress: widget.readOnly ? null : _deleteRound,
            ),
        ],
      ),
    );
  }
}

class _ScoreBoard extends StatelessWidget {
  const _ScoreBoard({required this.match, required this.presetName});
  final Match match;
  final String presetName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totals = match.totals;
    final winner = match.winner;
    final out = match.eliminated;
    final leader = match.rounds.isEmpty ? null : match.ranking.first;
    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text('$presetName • ${ruleLabel(match.rule, match.limit)} • ${match.progressLabel()}',
              style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < match.sides; i++)
                SizedBox(
                  width: match.sides <= 2 ? 160 : 104,
                  child: Card(
                    color: i == winner
                        ? const Color(0xFFFFE082)
                        : i == leader
                            ? theme.colorScheme.primaryContainer
                            : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                      child: Column(
                        children: [
                          Text(match.names[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                  color: i == winner ? Colors.black : null)),
                          Text('${totals[i]}',
                              textDirection: TextDirection.ltr,
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: i == winner
                                    ? Colors.black
                                    : out.contains(i)
                                        ? theme.colorScheme.error
                                        : null,
                                decoration: out.contains(i) ? TextDecoration.lineThrough : null,
                              )),
                          if (match.seriesWins.any((w) => w > 0))
                            Text('صكات: ${match.seriesWins[i]}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: i == winner ? Colors.black87 : null)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundsTable extends StatelessWidget {
  const _RoundsTable({required this.match, this.onTap, this.onLongPress});
  final Match match;
  final void Function(int index)? onTap;
  final void Function(int index)? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget cell(String t, {bool bold = false, Color? color}) => Expanded(
          child: Text(t,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: bold ? FontWeight.bold : null, color: color)),
        );
    return Column(
      children: [
        Container(
          color: theme.colorScheme.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            const SizedBox(width: 40, child: Text('#', textAlign: TextAlign.center)),
            for (final n in match.names)
              Expanded(
                child: Text(n,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge),
              ),
          ]),
        ),
        for (var r = match.rounds.length - 1; r >= 0; r--)
          InkWell(
            onTap: onTap == null ? null : () => onTap!(r),
            onLongPress: onLongPress == null ? null : () => onLongPress!(r),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: theme.dividerColor)),
              ),
              child: Row(children: [
                SizedBox(
                  width: 40,
                  child: Text('${r + 1}',
                      textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                ),
                for (var i = 0; i < match.sides; i++)
                  cell(
                    i < match.rounds[r].length ? '${match.rounds[r][i]}' : '0',
                    color: i < match.rounds[r].length && match.rounds[r][i] < 0
                        ? theme.colorScheme.error
                        : null,
                  ),
              ]),
            ),
          ),
        if (onTap != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text('اضغط على جولة لتعديلها، واضغط مطولًا لحذفها.',
                style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}
