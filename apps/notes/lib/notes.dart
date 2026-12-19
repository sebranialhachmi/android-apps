import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:flutter/material.dart';

/// ألوان الملاحظات (خلفيات فاتحة تُقرأ عليها الكتابة السوداء).
const noteColors = <Color>[
  Color(0xFFFFFFFF),
  Color(0xFFFFF3BF),
  Color(0xFFFFE3E3),
  Color(0xFFD3F9D8),
  Color(0xFFD0EBFF),
  Color(0xFFE5DBFF),
  Color(0xFFFFE8CC),
  Color(0xFFC5F6FA),
];

class CheckItem {
  CheckItem(this.text, {this.done = false});
  String text;
  bool done;
  Map<String, dynamic> toJson() => {'t': text, 'd': done};
  static CheckItem fromJson(Map<String, dynamic> j) => CheckItem(j['t'] as String? ?? '', done: j['d'] as bool? ?? false);
}

class Note {
  Note({
    required this.id,
    this.title = '',
    this.body = '',
    this.color = 0,
    this.pinned = false,
    this.isList = false,
    List<CheckItem>? items,
    DateTime? updated,
  })  : items = items ?? [],
        updated = updated ?? DateTime.now();
  final String id;
  String title;
  String body;
  int color;
  bool pinned;
  bool isList;
  List<CheckItem> items;
  DateTime updated;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty && items.every((e) => e.text.trim().isEmpty);

  int get doneCount => items.where((e) => e.done).length;

  /// نص الملاحظة كاملًا للمشاركة والبحث.
  String get plain {
    final b = StringBuffer();
    if (title.trim().isNotEmpty) b.writeln(title.trim());
    if (isList) {
      for (final i in items.where((e) => e.text.trim().isNotEmpty)) {
        b.writeln('${i.done ? '☑' : '☐'} ${i.text.trim()}');
      }
    } else if (body.trim().isNotEmpty) {
      b.writeln(body.trim());
    }
    return b.toString().trim();
  }

  bool matches(String q) => q.isEmpty || plain.toLowerCase().contains(q.toLowerCase());

  Map<String, dynamic> toJson() => {
        'i': id,
        't': title,
        'b': body,
        'c': color,
        'p': pinned,
        'l': isList,
        'it': items.map((e) => e.toJson()).toList(),
        'u': updated.millisecondsSinceEpoch,
      };

  static Note fromJson(Map<String, dynamic> j) => Note(
        id: j['i'] as String? ?? '${DateTime.now().microsecondsSinceEpoch}',
        title: j['t'] as String? ?? '',
        body: j['b'] as String? ?? '',
        color: (j['c'] as int? ?? 0).clamp(0, noteColors.length - 1),
        pinned: j['p'] as bool? ?? false,
        isList: j['l'] as bool? ?? false,
        items: (j['it'] as List? ?? []).whereType<Map>().map((e) => CheckItem.fromJson(Map<String, dynamic>.from(e))).toList(),
        updated: DateTime.fromMillisecondsSinceEpoch(j['u'] as int? ?? 0),
      );
}

class NotesStore extends ChangeNotifier {
  NotesStore(this.store) {
    notes = store.readList('notes').map(Note.fromJson).toList();
  }
  final LocalStore store;
  late List<Note> notes;

  Future<void> _save() async {
    await store.writeList('notes', notes.map((e) => e.toJson()).toList());
    notifyListeners();
    syncWidget();
  }

  /// يرسل أول أربع ملاحظات إلى ودجت الشاشة الرئيسية.
  Future<void> syncWidget() async {
    if (kIsWeb) return;
    try {
      final rows = [
        for (final n in sorted().take(4))
          {
            't': '${n.pinned ? '📌 ' : ''}${n.title.trim().isEmpty ? (n.isList ? 'قائمة' : 'ملاحظة') : n.title.trim()}',
            'b': n.isList
                ? n.items.where((e) => e.text.trim().isNotEmpty).take(3).map((e) => '${e.done ? '☑' : '☐'} ${e.text.trim()}').join('  ')
                : n.body.trim().replaceAll('\n', ' '),
          },
      ];
      await HomeWidget.saveWidgetData<String>('notes', jsonEncode(rows));
      await HomeWidget.updateWidget(qualifiedAndroidName: 'com.bilalapps.notes.NotesWidget');
    } catch (_) {
      // الودجت إضافة، ولا نوقف التطبيق إن لم يكن مضافًا.
    }
  }

  /// المثبّتة أولًا، ثم الأحدث.
  List<Note> sorted({String query = ''}) {
    final l = notes.where((n) => n.matches(query)).toList();
    l.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updated.compareTo(a.updated);
    });
    return l;
  }

  Note create({bool isList = false}) => Note(id: '${DateTime.now().microsecondsSinceEpoch}', isList: isList, items: isList ? [CheckItem('')] : null);

  /// يحفظ الملاحظة، ويحذفها إن كانت فارغة.
  void upsert(Note n) {
    notes.removeWhere((x) => x.id == n.id);
    if (!n.isEmpty) {
      n.updated = DateTime.now();
      notes.add(n);
    }
    _save();
  }

  void remove(Note n) {
    notes.removeWhere((x) => x.id == n.id);
    _save();
  }

  void restore(Note n) {
    notes.add(n);
    _save();
  }

  void togglePin(Note n) {
    n.pinned = !n.pinned;
    _save();
  }

  void toggleItem(Note n, CheckItem i) {
    i.done = !i.done;
    _save();
  }
}
