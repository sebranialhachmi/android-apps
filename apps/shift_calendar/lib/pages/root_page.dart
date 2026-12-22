import 'package:flutter/material.dart';

import '../store.dart';
import 'home_page.dart';
import 'setup_page.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key, required this.store});
  final ShiftStore store;

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  @override
  Widget build(BuildContext context) => widget.store.isSetUp
      ? HomePage(store: widget.store)
      : SetupPage(store: widget.store, first: true, onDone: () => setState(() {}));
}
