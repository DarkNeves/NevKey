import '../../core/design_system/nev_interaction.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nevkey/core/design_system/nev_icons.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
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
    return ScreenBody(
      edges: true,
      children: [
        ScreenHeading(
          title: strings.generatorTitle,
          subtitle: strings.generatorSubtitle,
        ),
        SizedBox(height: context.tokens.contentGap),
        Panel(
          padding: const EdgeInsets.all(NevSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const IconTile(NevIcons.keyRound),
                  const SizedBox(width: NevSpace.md),
                  Expanded(child: SectionTitle(strings.samplePassword)),
                ],
              ),
              const SizedBox(height: NevSpace.lg),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.palette.surface,
                  borderRadius: BorderRadius.circular(
                    context.tokens.controlRadius,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(NevSpace.lg),
                  child: Semantics(
                    label: _example,
                    excludeSemantics: true,
                    child: Text(
                      String.fromCharCodes(
                        _example.runes.expand(
                          (character) => [character, 0x200B],
                        ),
                      ),
                      style: context.type.titleLarge?.copyWith(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                        letterSpacing: .3,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: NevSpace.lg),
              NevActionStrip(
                actions: [
                  if (widget.select)
                    NevAction(
                      onTap: () => Navigator.pop(context, _example),
                      label: strings.generatorUse,
                    )
                  else
                    NevAction(
                      onTap: _copy,
                      icon: NevIcons.copy,
                      label: strings.generatorCopy,
                    ),
                  NevAction(
                    onTap: () => _change(() {}),
                    icon: NevIcons.refreshCw,
                    label: strings.newExample,
                    tone: NevActionTone.accent,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: context.tokens.contentGap),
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
              NevSlider(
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
                NevToggleRow(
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
      ],
    );
  }
}
