import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:composition_coach/guide.dart';

void main() {
  test('there are 12 guides with unique ids', () {
    expect(kGuides.length, 12);
    expect(kGuides.map((g) => g.id).toSet().length, 12);
  });

  test('every guide has a valid tier, full lesson text and three examples', () {
    for (final g in kGuides) {
      expect([1, 2, 3], contains(g.tier), reason: g.id);
      expect(g.spot, isNotEmpty, reason: g.id);
      expect(g.whatItIs, isNotEmpty, reason: g.id);
      expect(g.howToSpot, isNotEmpty, reason: g.id);
      expect(g.howToCreate, isNotEmpty, reason: g.id);
      expect(g.commonMistake, isNotEmpty, reason: g.id);
      expect(g.examples.length, 3, reason: g.id);
    }
  });

  test('every guide has its three bundled example images', () {
    for (final g in kGuides) {
      for (var i = 1; i <= 3; i++) {
        final path = 'assets/examples/${g.id}_$i.jpg';
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });
}
