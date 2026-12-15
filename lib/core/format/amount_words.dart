/// Amounts written in words, the way they are written on a cheque, in the
/// lakh/crore system: "एक लाख पच्चीस हजार रुपैयाँ" or
/// "One lakh twenty-five thousand rupees".
///
/// Seeing the amount in words under an amount field catches a missing or
/// extra zero in large sums.
library;

/// 0–99 in Nepali. Every number below a hundred has its own word.
const _neUnder100 = [
  'शून्य', 'एक', 'दुई', 'तीन', 'चार', 'पाँच', 'छ', 'सात', 'आठ', 'नौ',
  'दश', 'एघार', 'बाह्र', 'तेह्र', 'चौध', 'पन्ध्र', 'सोह्र', 'सत्र', 'अठार', 'उन्नाइस',
  'बीस', 'एक्काइस', 'बाइस', 'तेइस', 'चौबीस', 'पच्चीस', 'छब्बीस', 'सत्ताइस', 'अठ्ठाइस', 'उनन्तीस',
  'तीस', 'एकतीस', 'बत्तीस', 'तेत्तीस', 'चौँतीस', 'पैँतीस', 'छत्तीस', 'सैँतीस', 'अठतीस', 'उनन्चालीस',
  'चालीस', 'एकचालीस', 'बयालीस', 'त्रिचालीस', 'चवालीस', 'पैँतालीस', 'छयालीस', 'सतचालीस', 'अठचालीस', 'उनन्चास',
  'पचास', 'एकाउन्न', 'बाउन्न', 'त्रिपन्न', 'चवन्न', 'पचपन्न', 'छपन्न', 'सन्ताउन्न', 'अन्ठाउन्न', 'उनन्साठी',
  'साठी', 'एकसट्ठी', 'बयसट्ठी', 'त्रिसट्ठी', 'चौँसट्ठी', 'पैँसट्ठी', 'छयसट्ठी', 'सतसट्ठी', 'अठसट्ठी', 'उनन्सत्तरी',
  'सत्तरी', 'एकहत्तर', 'बहत्तर', 'त्रिहत्तर', 'चौहत्तर', 'पचहत्तर', 'छयहत्तर', 'सतहत्तर', 'अठहत्तर', 'उनासी',
  'असी', 'एकासी', 'बयासी', 'त्रियासी', 'चौरासी', 'पचासी', 'छयासी', 'सतासी', 'अठासी', 'उनान्नब्बे',
  'नब्बे', 'एकानब्बे', 'बयानब्बे', 'त्रियानब्बे', 'चौरानब्बे', 'पन्चानब्बे', 'छयानब्बे', 'सन्तानब्बे', 'अन्ठानब्बे', 'उनान्सय',
];

const _enUnder20 = [
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine',
  'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen',
];

const _enTens = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];

String _enUnder100(int n) {
  if (n < 20) return _enUnder20[n];
  final tens = _enTens[n ~/ 10];
  final ones = n % 10;
  return ones == 0 ? tens : '$tens-${_enUnder20[ones]}';
}

/// Splits [n] into arab (10^9), crore, lakh, thousand, hundred and the rest.
List<(int, int)> _groups(int n) {
  const sizes = [1000000000, 10000000, 100000, 1000, 100, 1];
  final out = <(int, int)>[];
  var rest = n;
  for (final size in sizes) {
    final count = rest ~/ size;
    rest %= size;
    if (count > 0) out.add((size, count));
  }
  return out;
}

String _wholeNe(int n) {
  if (n == 0) return _neUnder100[0];
  const units = {1000000000: 'अर्ब', 10000000: 'करोड', 100000: 'लाख', 1000: 'हजार', 100: 'सय', 1: ''};
  final parts = <String>[];
  for (final (size, count) in _groups(n)) {
    // Above an arab the count itself can exceed 99 ("एक सय एक अर्ब").
    final words = count < 100 ? _neUnder100[count] : _wholeNe(count);
    parts.add(units[size]!.isEmpty ? words : '$words ${units[size]}');
  }
  return parts.join(' ');
}

String _wholeEn(int n) {
  if (n == 0) return _enUnder20[0];
  const units = {1000000000: 'arab', 10000000: 'crore', 100000: 'lakh', 1000: 'thousand', 100: 'hundred', 1: ''};
  final parts = <String>[];
  for (final (size, count) in _groups(n)) {
    final words = count < 100 ? _enUnder100(count) : _wholeEn(count);
    parts.add(units[size]!.isEmpty ? words : '$words ${units[size]}');
  }
  return parts.join(' ');
}

/// "एक लाख पच्चीस हजार रुपैयाँ", "पचास पैसा", "दुई सय रुपैयाँ पचास पैसा".
String amountInWordsNe(int paisa) {
  final abs = paisa.abs();
  final rupees = abs ~/ 100;
  final cents = abs % 100;
  final parts = <String>[
    if (rupees > 0 || cents == 0) '${_wholeNe(rupees)} रुपैयाँ',
    if (cents > 0) '${_neUnder100[cents]} पैसा',
  ];
  return '${paisa < 0 ? 'ऋण ' : ''}${parts.join(' ')}';
}

/// "One lakh twenty-five thousand rupees", "Two hundred rupees and fifty paisa".
String amountInWordsEn(int paisa) {
  final abs = paisa.abs();
  final rupees = abs ~/ 100;
  final cents = abs % 100;
  final rupeeText = '${_wholeEn(rupees)} ${rupees == 1 ? 'rupee' : 'rupees'}';
  final centText = '${_enUnder100(cents)} paisa';
  final text = switch ((rupees > 0, cents > 0)) {
    (true, true) => '$rupeeText and $centText',
    (false, true) => centText,
    _ => rupeeText,
  };
  final signed = paisa < 0 ? 'minus $text' : text;
  return signed[0].toUpperCase() + signed.substring(1);
}
