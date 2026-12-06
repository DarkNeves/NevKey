import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nevkey/core/design_system/nev_icons.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/platform/vault_clipboard.dart';
import 'password_generator.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({
    super.key,
    required this.onFeedback,
    this.clipboardSeconds = 30,
    this.select = false,
  });
  final int clipboardSeconds;
  final bool select;
  final Future<void> Function() onFeedback;

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final _generator = PasswordGenerator();
  int _length = 16;
  int _revision = 0;
  bool _lowercase = true;
  bool _uppercase = true;
  bool _numbers = true;
  bool _symbols = true;
  late String _example = _newExample();

  String _newExample() => _generator.generate(
    _length,
    lowercase: _lowercase,
    uppercase: _uppercase,
    numbers: _numbers,
    symbols: _symbols,
  );

  void _change(VoidCallback update, {bool feedback = true}) {
    setState(() {
      update();
      _example = _newExample();
      _revision++;
    });
    if (feedback) unawaited(widget.onFeedback());
  }

  Future<void> _copy() async {
    final strings = AppLocalizations.of(context);
    try {
      await VaultClipboard(seconds: widget.clipboardSeconds).copy(_example);
      if (mounted) showNevNotice(context, strings.copied);
    } catch (_) {
      if (mounted) {
        showNevNotice(context, strings.copyFailed, kind: NevNoticeKind.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final spacing = context.tokens.spacing;
    return ScreenBody(
      children: [
        ScreenHeading(
          title: strings.generatorTitle,
          subtitle: strings.generatorSubtitle,
        ),
        SizedBox(height: spacing + 6),
        Panel(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(NevIcons.shuffle, size: 40),
              const SizedBox(height: 14),
              Text(
                strings.samplePassword,
                style: context.type.labelSmall?.copyWith(
                  color: context.palette.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(_revision),
                  tween: Tween(begin: .5, end: 1),
                  duration: context.motion,
                  curve: context.tokens.curve,
                  builder: (context, opacity, child) =>
                      Opacity(opacity: opacity, child: child),
                  child: Text(
                    String.fromCharCodes(
                      _example.runes.expand((character) => [character, 0x200B]),
                    ),
                    style: context.type.headlineSmall?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                      letterSpacing: .3,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (widget.select)
                FilledButton(
                  onPressed: () => Navigator.pop(context, _example),
                  child: Text(strings.generatorUse),
                )
              else
                OutlinedButton.icon(
                  onPressed: _copy,
                  icon: const NevIcon(NevIcons.copy, size: 18),
                  label: Text(strings.generatorCopy),
                ),
            ],
          ),
        ),
        SizedBox(height: spacing),
        Panel(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runAlignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text(strings.length, style: context.type.titleMedium),
                    Text(
                      strings.characters(_length),
                      style: context.type.labelLarge?.copyWith(
                        color: context.palette.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Slider(
                value: _length.toDouble(),
                min: PasswordGenerator.minLength.toDouble(),
                max: PasswordGenerator.maxLength.toDouble(),
                divisions:
                    PasswordGenerator.maxLength - PasswordGenerator.minLength,
                label: strings.characters(_length),
                semanticFormatterCallback: (value) =>
                    strings.characters(value.round()),
                onChanged: (value) =>
                    _change(() => _length = value.round(), feedback: false),
                onChangeEnd: (_) => unawaited(widget.onFeedback()),
              ),
              for (final (label, enabled, setter)
                  in <(String, bool, ValueChanged<bool>)>[
                    (
                      strings.lowercase,
                      _lowercase,
                      (value) => _lowercase = value,
                    ),
                    (
                      strings.uppercase,
                      _uppercase,
                      (value) => _uppercase = value,
                    ),
                    (strings.numbers, _numbers, (value) => _numbers = value),
                    (strings.symbols, _symbols, (value) => _symbols = value),
                  ])
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  title: Text(label),
                  value: enabled,
                  onChanged:
                      enabled &&
                          [
                                _lowercase,
                                _uppercase,
                                _numbers,
                                _symbols,
                              ].where((active) => active).length ==
                              1
                      ? null
                      : (value) => _change(() => setter(value)),
                ),
            ],
          ),
        ),
        SizedBox(height: spacing),
        FilledButton.icon(
          onPressed: () => _change(() {}),
          icon: const NevIcon(NevIcons.refreshCw, size: 18),
          label: Text(strings.newExample),
          style: FilledButton.styleFrom(minimumSize: const Size(56, 52)),
        ),
      ],
    );
  }
}
