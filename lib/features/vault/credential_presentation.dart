import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'service_templates.dart';

enum CredentialFormat { unchanged, cpf, phone, email, emailIfPresent }

CredentialFormat credentialFormatOf(VaultField field) => switch (field) {
  VaultField.cpf => CredentialFormat.cpf,
  VaultField.phone => CredentialFormat.phone,
  VaultField.email || VaultField.recoveryEmail => CredentialFormat.email,
  VaultField.login => CredentialFormat.emailIfPresent,
  _ => CredentialFormat.unchanged,
};

CredentialFormat customCredentialFormat(String label) {
  final words = RegExp(r'[a-zá-ú0-9]+')
      .allMatches(label.toLowerCase())
      .map((match) => match.group(0)!)
      .toSet();
  if (words.contains('cpf') && !words.contains('cnpj')) {
    return CredentialFormat.cpf;
  }
  if (words.intersection({
        'telefone',
        'celular',
        'fone',
        'whatsapp',
      }).isNotEmpty &&
      words.intersection({'código', 'codigo', 'senha', 'pin'}).isEmpty) {
    return CredentialFormat.phone;
  }
  if (words.contains('email') ||
      (words.contains('e') && words.contains('mail'))) {
    return CredentialFormat.email;
  }
  return CredentialFormat.unchanged;
}

final _digit = RegExp(r'[0-9]');
final _cpfAlphabet = RegExp(r'^[0-9.\- ]*$');
final _phoneAlphabet = RegExp(r'^[0-9()\- ]*$');

extension CredentialPresentation on CredentialFormat {
  bool get numeric =>
      this == CredentialFormat.cpf || this == CredentialFormat.phone;

  int get _completeLength => this == CredentialFormat.cpf ? 11 : 10;

  String? _digits(String value) {
    final allowed = this == CredentialFormat.cpf
        ? _cpfAlphabet
        : _phoneAlphabet;
    if (!allowed.hasMatch(value)) return null;
    final digits = _digit
        .allMatches(value)
        .map((match) => match.group(0))
        .join();
    return digits.length <= 11 ? digits : null;
  }

  String _renderDigits(String digits) {
    if (digits.isEmpty) return '';
    final phone = this == CredentialFormat.phone;
    final lastGroup = digits.length > 10 ? 7 : 6;
    final result = StringBuffer(phone ? '(' : '');
    for (var i = 0; i < digits.length; i++) {
      if (phone) {
        if (i == 2) result.write(') ');
        if (i == lastGroup) result.write('-');
      } else {
        if (i == 3 || i == 6) result.write('.');
        if (i == 9) result.write('-');
      }
      result.write(digits[i]);
    }
    return result.toString();
  }

  String editorText(String value) {
    final digits = numeric ? _digits(value) : null;
    return digits != null && digits.length >= _completeLength
        ? _renderDigits(digits)
        : value;
  }

  String display(String value) {
    if (numeric) return editorText(value);
    if (this != CredentialFormat.email &&
        !(this == CredentialFormat.emailIfPresent && value.contains('@'))) {
      return value;
    }
    if (value.isEmpty) return value;
    final first = String.fromCharCode(value.runes.first);
    final upper = first == 'ß' ? 'ẞ' : first.toUpperCase();
    // Keep the displayed span aligned with UTF-16 editing and selection offsets.
    return upper.length == first.length
        ? upper + value.substring(first.length)
        : value;
  }

  TextInputType get keyboard => numeric
      ? TextInputType.phone
      : this == CredentialFormat.email
      ? TextInputType.emailAddress
      : TextInputType.text;

  List<TextInputFormatter>? get inputFormatters =>
      numeric ? [CredentialNumberFormatter(this)] : null;
}

class CredentialNumberFormatter extends TextInputFormatter {
  const CredentialNumberFormatter(this.format);

  final CredentialFormat format;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;
    var digits = format._digits(newValue.text);
    if (digits == null) {
      return newValue; // Retain legacy and international input.
    }
    var base = _rank(newValue.text, newValue.selection.baseOffset);
    var extent = _rank(newValue.text, newValue.selection.extentOffset);
    if (oldValue.selection.isValid &&
        oldValue.selection.isCollapsed &&
        newValue.selection.isCollapsed &&
        newValue.selection.isValid &&
        format._digits(oldValue.text) == digits &&
        oldValue.text.length == newValue.text.length + 1) {
      // Backspacing or deleting a generated separator should remove a digit.
      final backwards =
          newValue.selection.extentOffset < oldValue.selection.extentOffset;
      final removed = backwards ? extent - 1 : extent;
      if (removed >= 0 && removed < digits.length) {
        digits = digits.replaceRange(removed, removed + 1, '');
        base = extent = removed;
      }
    }
    final shown = format._renderDigits(digits);
    return newValue.copyWith(
      text: shown,
      selection: newValue.selection.isValid
          ? TextSelection(
              baseOffset: _offset(
                shown,
                base,
                newValue.selection.baseOffset == newValue.text.length,
              ),
              extentOffset: _offset(
                shown,
                extent,
                newValue.selection.extentOffset == newValue.text.length,
              ),
              affinity: newValue.selection.affinity,
              isDirectional: newValue.selection.isDirectional,
            )
          : TextSelection.collapsed(offset: shown.length),
      composing: TextRange.empty,
    );
  }

  int _rank(String text, int offset) =>
      _digit.allMatches(text.substring(0, offset.clamp(0, text.length))).length;

  int _offset(String text, int rank, bool atEnd) {
    if (atEnd) return text.length;
    if (rank == 0) return text.startsWith('(') ? 1 : 0;
    for (final (index, match) in _digit.allMatches(text).indexed) {
      if (index + 1 == rank) return match.end;
    }
    return text.length;
  }
}

/// The controller keeps the original credential. Only its painted span varies.
class CredentialTextController extends TextEditingController {
  CredentialTextController(String raw, this.format)
    : _original = raw,
      super(text: format.editorText(raw));

  final String _original;
  CredentialFormat format;

  String get storedText =>
      text == format.editorText(_original) ? _original : text;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (format.numeric ||
        format == CredentialFormat.unchanged ||
        (withComposing && !value.composing.isCollapsed)) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    return TextSpan(text: format.display(text), style: style);
  }
}
