import 'package:flutter/material.dart';

import '../domain/models/app_language.dart';
import '../state/converter_controller.dart';
import '../ui/screens/converter_screen.dart';
import 'theme/app_theme.dart';

/// Root Material application configuring theme, locale, and home converter.
class ThermomikosApp extends StatefulWidget {
  const ThermomikosApp({super.key, this.controller});

  /// Optional controller injection for testing.
  final ConverterController? controller;

  @override
  State<ThermomikosApp> createState() => _ThermomikosAppState();
}

class _ThermomikosAppState extends State<ThermomikosApp> {
  late final ConverterController _controller;
  late final bool _ownsController;
  late final Listenable _appShellListenable;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ConverterController();
    _appShellListenable = Listenable.merge([
      _controller.categoryListenable,
      _controller.languageListenable,
    ]);
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget homeScreen = ConverterScreen(controller: _controller);

    return ListenableBuilder(
      listenable: _appShellListenable,
      builder: (BuildContext context, Widget? child) {
        final String title = _controller.language == AppLanguage.id
            ? 'Thermomikos — Konverter Suhu & Panjang'
            : 'Thermomikos — Temperature & Length Converter';
        return MaterialApp(
          title: title,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.forCategory(_controller.category),
          home: child,
        );
      },
      child: homeScreen,
    );
  }
}
