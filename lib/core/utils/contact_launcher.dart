import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../format/numerals.dart';

/// Opens the phone's dialler or messaging app. Nothing is called or sent by
/// itself: the owner still presses the call or send button there, so no
/// Android permission is needed.
class ContactLauncher {
  const ContactLauncher();

  static const _channel = MethodChannel('business_payment_register/settings');

  /// The first number in [text], without spaces or dashes. Null when there
  /// is none. A field may hold two numbers, such as "9800000001, 041-520000".
  static String? firstNumber(String? text) {
    if (text == null) return null;
    for (final part in toLatinDigits(text).split(RegExp(r'[,;/|\n]'))) {
      final digits = part.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length >= 5) return '${part.trim().startsWith('+') ? '+' : ''}$digits';
    }
    return null;
  }

  Future<bool> dial(String number) => _open('dial', number);

  /// Opens a message to [number] with [body] already written.
  Future<bool> message(String number, String body) => _open('message', number, body);

  Future<bool> _open(String method, String number, [String? body]) async {
    try {
      return await _channel.invokeMethod<bool>(method, {'number': number, 'body': ?body}) ?? false;
    } on PlatformException catch (e) {
      debugPrint('Could not open $method: ${e.code}');
    } on MissingPluginException {
      debugPrint('Could not open $method on this device');
    }
    return false;
  }
}
