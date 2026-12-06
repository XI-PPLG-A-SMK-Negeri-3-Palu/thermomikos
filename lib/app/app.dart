import 'package:flutter/material.dart';

import '../domain/models/app_language.dart';
import '../state/converter_controller.dart';
import '../ui/screens/converter_screen.dart';
import 'theme/app_theme.dart';

class ThermomikosApp extends StatefulWidget {
  const ThermomikosApp({super.key, this.controller});

  final ConverterController? controller;

  @override
  State<ThermomikosApp> createState() => _ThermomikosAppState();
}

class _ThermomikosAppState extends State<ThermomikosApp> {
  late final ConverterController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ConverterController();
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
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final String title = _controller.language == AppLanguage.id
            ? 'Thermomikos â€” Konverter Suhu & Panjang'
            : 'Thermomikos â€” Temperature & Length Converter';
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
