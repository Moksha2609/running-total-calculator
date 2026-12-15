import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'calculator.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Running Total',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: CalculatorScreen(
        dark: _dark,
        onThemeChanged: (value) => setState(() => _dark = value),
      ),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xff007d78),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xfff3f5f2)
          : const Color(0xff111918),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    required this.dark,
    required this.onThemeChanged,
  });

  final bool dark;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final Calculator _calculator = Calculator();

  void _act(String key) {
    setState(() {
      switch (key) {
        case 'AC':
          _calculator.clear();
        case '=':
          _calculator.equals();
        case '+':
          _calculator.selectOperation(Operation.add);
        case '−':
          _calculator.selectOperation(Operation.subtract);
        case '×':
          _calculator.selectOperation(Operation.multiply);
        case '÷':
          _calculator.selectOperation(Operation.divide);
        default:
          _calculator.digit(int.parse(key));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final height = math.max(constraints.maxHeight, 480.0);
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: SizedBox(
                    height: height - 32,
                    child: Column(
                      children: [
                        _header(colors),
                        const SizedBox(height: 16),
                        Expanded(flex: 3, child: _display(colors)),
                        const SizedBox(height: 16),
                        Expanded(
                          flex: 8,
                          child: Column(
                            children: [
                              _row(['AC', '÷'], wideFirst: true),
                              _row(['7', '8', '9', '×']),
                              _row(['4', '5', '6', '−']),
                              _row(['1', '2', '3', '+']),
                              _row(['0', '='], wideFirst: true),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(ColorScheme colors) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(Icons.calculate_outlined, color: colors.onPrimary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Running Total',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.7),
          ),
        ),
        Icon(
          widget.dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
          size: 19,
          color: colors.onSurfaceVariant,
        ),
        Semantics(
          label: 'Dark theme',
          child: Switch(value: widget.dark, onChanged: widget.onThemeChanged),
        ),
      ],
    );
  }

  Widget _display(ColorScheme colors) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.primary.withValues(alpha: 0.25)),
      ),
      child: Semantics(
        liveRegion: true,
        label:
            _calculator.error ??
            'Display: ${_calculator.display}. ${_calculator.status}',
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.circle, size: 9, color: colors.primary),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      _calculator.status,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    _calculator.display,
                    style: TextStyle(
                      fontSize: 48,
                      height: 1.05,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1.5,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              if (_calculator.error != null)
                Flexible(
                  child: Text(
                    _calculator.error!,
                    textAlign: TextAlign.right,
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(List<String> keys, {bool wideFirst = false}) {
    return Expanded(
      child: Row(
        children: [
          for (var i = 0; i < keys.length; i++)
            Expanded(
              flex: wideFirst && i == 0 ? 3 : 1,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: _key(keys[i]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _key(String key) {
    final colors = Theme.of(context).colorScheme;
    final isOperation = ['+', '−', '×', '÷'].contains(key);
    final isEquals = key == '=';
    final isClear = key == 'AC';
    final background = isEquals
        ? colors.primary
        : isOperation
        ? colors.secondaryContainer
        : isClear
        ? colors.surfaceContainerHighest
        : colors.surface;
    final foreground = isEquals
        ? colors.onPrimary
        : isOperation
        ? colors.onSecondaryContainer
        : colors.onSurface;
    final label = switch (key) {
      'AC' => 'All clear',
      '+' => 'Add',
      '−' => 'Subtract',
      '×' => 'Multiply',
      '÷' => 'Divide',
      '=' => 'Equals',
      _ => key,
    };
    return Semantics(
      label: label,
      button: true,
      onTap: () => _act(key),
      child: ExcludeSemantics(
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(19),
            side: BorderSide(color: colors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _act(key),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  key,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
