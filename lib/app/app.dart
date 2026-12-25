import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme.dart';

class JawalingoApp extends StatefulWidget {
  const JawalingoApp({super.key});

  @override
  State<JawalingoApp> createState() => _JawalingoAppState();
}

class _JawalingoAppState extends State<JawalingoApp> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      MaterialApp.router(title: 'Jawalingo', theme: buildTheme(), routerConfig: _router);
}
