import 'package:flutter/material.dart';

import '../domain/models/app_language.dart';
import '../domain/models/conversion_category.dart';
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
  late ConversionCategory _category;
  late AppLanguage _language;
  late final Widget _homeScreen;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ConverterController();
    _category = _controller.category;
    _language = _controller.language;
    _homeScreen = ConverterScreen(controller: _controller);
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (_category == _controller.category && _language == _controller.language) {
      return;
    }
    setState(() {
      _category = _controller.category;
      _language = _controller.language;
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String title = _language == AppLanguage.id
        ? 'Thermomikos — Konverter Suhu & Panjang'
        : 'Thermomikos — Temperature & Length Converter';
    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.forCategory(_category),
      home: _homeScreen,
    );
  }
}
