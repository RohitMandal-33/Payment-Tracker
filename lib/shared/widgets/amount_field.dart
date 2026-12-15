import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/localization/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/utils/amount_input_formatter.dart';
import '../../core/utils/money.dart';
import 'ledger.dart';

/// Large numeric amount entry in rupees, with the amount in words beneath
/// so a missing or extra zero is easy to catch. Use [AmountField.parse].
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.autofocus = false,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  static int? parse(String text) => Money.parse(text);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final field = TextFormField(
      controller: controller,
      autofocus: autofocus,
      onChanged: onChanged,
      textInputAction: textInputAction,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: const [AmountInputFormatter()],
      style: AppText.amountHero.copyWith(color: AppColors.text),
      decoration: InputDecoration(
        labelText: l.amount,
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 16, right: 8),
          child: Center(
            widthFactor: 1,
            child: Text(
              l.currencySymbol,
              style: AppText.amountTile.copyWith(color: AppColors.text),
            ),
          ),
        ),
      ),
      validator: (value) => Money.parse(value ?? '') == null ? l.invalidAmountError : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        field,
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => AmountInWords(Money.parse(value.text)),
        ),
      ],
    );
  }
}

/// Reads the text of a hardware-clipboard friendly numeric field safely.
extension AmountControllerX on TextEditingController {
  int? get amountPaisa => Money.parse(text);
}

/// Prevents the system "paste" from bringing in letters.
final amountFormatters = <TextInputFormatter>[const AmountInputFormatter()];
