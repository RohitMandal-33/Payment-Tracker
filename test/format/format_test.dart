import 'package:business_payment_register/app/localization/generated/app_localizations.dart';
import 'package:business_payment_register/core/format/amount_words.dart';
import 'package:business_payment_register/core/format/bs_date.dart';
import 'package:business_payment_register/core/format/numerals.dart';
import 'package:business_payment_register/core/utils/date_ranges.dart';
import 'package:business_payment_register/core/utils/formatters.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  group('Bikram Sambat', () {
    test('known days convert both ways', () {
      // From the master prompt and Nepali calendars.
      final cases = {
        DateTime(2026, 12, 15): const BsDate(2083, 8, 29), // मंगलबार, २९ मंसिर २०८३
        DateTime(2026, 7, 17): const BsDate(2083, 4, 1), // Shrawan 1: fiscal year 2083/84
        DateTime(2026, 4, 14): const BsDate(2083, 1, 1), // Nepali new year 2083
        DateTime(2025, 4, 14): const BsDate(2082, 1, 1),
        DateTime(1913, 4, 13): const BsDate(1970, 1, 1), // table reference
      };
      cases.forEach((ad, bs) {
        expect(BsDate.fromAd(ad), bs, reason: '$ad');
        expect(bs.toAd(), ad, reason: '$bs');
      });
    });

    test('the time of day and the hour never change the day', () {
      expect(BsDate.fromAd(DateTime(2026, 12, 15, 0, 1)), const BsDate(2083, 8, 29));
      expect(BsDate.fromAd(DateTime(2026, 12, 15, 23, 59)), const BsDate(2083, 8, 29));
      expect(BsDate.fromAd(DateTime.utc(2026, 12, 15, 23, 59)), const BsDate(2083, 8, 29));
    });

    test('every day of 2083 maps to one AD day and back, months 29 to 32 days long', () {
      var ad = DateTime(2026, 4, 14);
      for (var m = 1; m <= 12; m++) {
        final len = BsDate.daysInMonth(2083, m);
        expect(len, inInclusiveRange(29, 32));
        for (var d = 1; d <= len; d++) {
          expect(BsDate.fromAd(ad), BsDate(2083, m, d));
          ad = DateTime(ad.year, ad.month, ad.day + 1);
        }
      }
      expect(BsDate.fromAd(ad), const BsDate(2084, 1, 1));
    });

    test('month, fiscal year and month shifting', () {
      final mangsir = DateRange.monthIn(DateTime(2026, 12, 15), CalendarSystem.bs);
      // Mangsir 2083 has 29 days: 17 November to 15 December 2026.
      expect(mangsir.start, DateTime(2026, 11, 17));
      expect(mangsir.end, DateTime(2026, 12, 16));
      expect(mangsir.days.length, 29);
      expect(DateRange.monthIn(DateTime(2026, 12, 15), CalendarSystem.ad), DateRange.month(DateTime(2026, 12, 15)));

      // The fiscal year 2083/84 runs from Shrawan 1, 2083 to the end of Asar 2084.
      final fy = DateRange.fiscalYear(DateTime(2026, 12, 15))!;
      expect(fy.start, DateTime(2026, 7, 17));
      expect(BsDate.fromAd(fy.lastDay), BsDate(2084, 3, BsDate.daysInMonth(2084, 3)));
      expect(BsDate.fromAd(DateTime(2026, 7, 16)).fiscalYearLabel, '2082/83');
      expect(BsDate.fromAd(DateTime(2026, 7, 17)).fiscalYearLabel, '2083/84');

      expect(shiftMonth(DateTime(2026, 12, 15), 1, CalendarSystem.bs), DateTime(2026, 12, 16)); // Poush 1
      expect(shiftMonth(DateTime(2026, 4, 20), -1, CalendarSystem.bs), BsDate(2082, 12, 1).toAd()); // Chaitra 1
      expect(shiftMonth(DateTime(2026, 12, 15), -1, CalendarSystem.ad), DateTime(2026, 11, 1));
    });
  });

  group('numerals', () {
    test('switch both ways and leave other text alone', () {
      expect(toNepaliDigits('Rs. 1,25,000.50'), 'Rs. १,२५,०००.५०');
      expect(toLatinDigits('रु. १,२५,०००'), 'रु. 1,25,000');
      expect(digitsIn('2083', NumeralSystem.international), '2083');
    });
  });

  group('amount in words', () {
    test('Nepali', () {
      expect(amountInWordsNe(12500000), 'एक लाख पच्चीस हजार रुपैयाँ');
      expect(amountInWordsNe(1234567800), 'एक करोड तेइस लाख पैँतालीस हजार छ सय अठहत्तर रुपैयाँ');
      expect(amountInWordsNe(9950), 'उनान्सय रुपैयाँ पचास पैसा');
      expect(amountInWordsNe(50), 'पचास पैसा');
      expect(amountInWordsNe(0), 'शून्य रुपैयाँ');
    });

    test('English', () {
      expect(amountInWordsEn(12500000), 'One lakh twenty-five thousand rupees');
      expect(amountInWordsEn(1234567800), 'One crore twenty-three lakh forty-five thousand six hundred seventy-eight rupees');
      expect(amountInWordsEn(100), 'One rupee');
      expect(amountInWordsEn(20050), 'Two hundred rupees and fifty paisa');
      expect(amountInWordsEn(5), 'Five paisa');
    });

    test('the largest allowed amount', () {
      expect(amountInWordsEn(99999999999), 'Ninety-nine crore ninety-nine lakh ninety-nine thousand nine hundred ninety-nine rupees and ninety-nine paisa');
    });
  });

  group('Fmt', () {
    Fmt fmt(String lang, {NumeralSystem numerals = NumeralSystem.international, CalendarSystem calendar = CalendarSystem.bs}) =>
        Fmt(lang, lookupAppLocalizations(Locale(lang)), numerals: numerals, calendar: calendar);

    final day = DateTime(2026, 12, 15, 19, 40);

    test('money with lakh grouping, prefix, digits and signs', () {
      expect(fmt('en').money(12500000), 'Rs.\u00a01,25,000');
      expect(fmt('ne').money(12500000), 'रु.\u00a01,25,000');
      expect(fmt('ne', numerals: NumeralSystem.nepali).money(12500000), 'रु.\u00a0१,२५,०००');
      expect(fmt('en').money(3628), 'Rs.\u00a036.28');
      expect(fmt('en').money(-50000), '−Rs.\u00a0500');
      expect(fmt('en').signedMoney(500000, incoming: true), '+\u00a0Rs.\u00a05,000');
      expect(fmt('en').signedMoney(500000, incoming: false), '−\u00a0Rs.\u00a05,000');
      expect(fmt('en').signedMoney(0, incoming: false), 'Rs.\u00a00');
    });

    test('Bikram Sambat dates first, AD second', () {
      final ne = fmt('ne', numerals: NumeralSystem.nepali);
      expect(ne.fullDate(day), 'मंगलबार, २९ मंसिर २०८३');
      expect(ne.shortDate(day), '२९ मंसिर');
      expect(ne.time(day), 'बेलुका ७:४०');
      expect(ne.monthYear(day), 'मंसिर २०८३');

      final en = fmt('en');
      expect(en.fullDate(day), 'Tuesday, 29 Mangsir 2083');
      expect(en.date(day), '29 Mangsir 2083');
      expect(en.secondaryDate(day), '15 Dec 2026');
      expect(en.time(day), '7:40 PM');

      final ad = fmt('en', calendar: CalendarSystem.ad);
      expect(ad.date(day), '15 Dec 2026');
      expect(ad.secondaryDate(day), '29 Mangsir 2083');
    });

    test('Nepali UI with international digits never shows Devanagari digits', () {
      final ne = fmt('ne', calendar: CalendarSystem.ad);
      expect(ne.date(day), isNot(matches(RegExp('[०-९]'))));
      expect(ne.time(day), 'बेलुका 7:40');
    });
  });
}
