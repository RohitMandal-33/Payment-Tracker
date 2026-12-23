import 'package:flutter/material.dart';

import '../../../app/localization/l10n.dart';

/// Banks and financial institutions in Nepal that issue cheques, for the
/// "Issuing bank" drop-down. Names are kept in English, the way they print
/// on a cheque. Anything not listed can be typed with "Other bank".
class NepalBanks {
  NepalBanks._();

  static const commercial = <String>[
    'Nepal Bank',
    'Rastriya Banijya Bank',
    'Agricultural Development Bank',
    'Nabil Bank',
    'Nepal Investment Mega Bank',
    'Standard Chartered Bank Nepal',
    'Himalayan Bank',
    'Nepal SBI Bank',
    'Everest Bank',
    'NIC Asia Bank',
    'Machhapuchchhre Bank',
    'Kumari Bank',
    'Laxmi Sunrise Bank',
    'Siddhartha Bank',
    'Global IME Bank',
    'Citizens Bank International',
    'Prime Commercial Bank',
    'Sanima Bank',
    'NMB Bank',
    'Prabhu Bank',
  ];

  static const development = <String>[
    'Muktinath Bikas Bank',
    'Garima Bikas Bank',
    'Jyoti Bikas Bank',
    'Shine Resunga Development Bank',
    'Mahalaxmi Bikas Bank',
    'Lumbini Bikas Bank',
    'Kamana Sewa Bikas Bank',
    'Excel Development Bank',
    'Miteri Development Bank',
    'Salapa Bikas Bank',
    'Sindhu Bikas Bank',
    'Corporate Development Bank',
    'Green Development Bank',
    'Narayani Development Bank',
    'Karnali Development Bank',
    'Saptakoshi Development Bank',
  ];

  static const all = <String>[...commercial, ...development];
}

/// A drop-down of Nepali banks. The chosen bank name is written to
/// [controller]. "Other bank" shows a box to type a name that is not listed.
class BankField extends StatefulWidget {
  const BankField({super.key, required this.controller, this.onChanged});

  final TextEditingController controller;
  final VoidCallback? onChanged;

  @override
  State<BankField> createState() => _BankFieldState();
}

class _BankFieldState extends State<BankField> {
  static const _other = '\u0000other';
  String? _selected;

  @override
  void initState() {
    super.initState();
    final text = widget.controller.text.trim();
    if (text.isEmpty) {
      _selected = null;
    } else {
      // A bank that is not in the list (or an older record) stays editable.
      _selected = NepalBanks.all.contains(text) ? text : _other;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          key: const ValueKey('cheque-bank'),
          initialValue: _selected,
          isExpanded: true,
          menuMaxHeight: 420,
          decoration: InputDecoration(labelText: l.issuingBank),
          hint: Text(l.chooseBank),
          items: [
            for (final b in NepalBanks.all)
              DropdownMenuItem(
                value: b,
                child: Text(b, overflow: TextOverflow.ellipsis),
              ),
            DropdownMenuItem(value: _other, child: Text(l.otherBank)),
          ],
          validator: (v) => v == null ? l.bankRequired : null,
          onChanged: (v) {
            setState(() {
              _selected = v;
              widget.controller.text = (v == null || v == _other) ? '' : v;
            });
            widget.onChanged?.call();
          },
        ),
        if (_selected == _other) ...[
          const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('cheque-bank-other'),
            controller: widget.controller,
            textCapitalization: TextCapitalization.words,
            maxLength: 80,
            decoration: InputDecoration(labelText: l.otherBankName, counterText: ''),
            onChanged: (_) => widget.onChanged?.call(),
            validator: (v) => (v == null || v.trim().isEmpty) ? l.bankRequired : null,
          ),
        ],
      ],
    );
  }
}
