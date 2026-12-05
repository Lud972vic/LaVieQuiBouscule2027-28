/// Vérifie le catalogue des visites guidées (D-63).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lavie_quibouscule/features/tours/guided_tour.dart';

void main() {
  test('chaque page connue a une visite avec au moins deux étapes', () {
    for (final page in TourCatalog.pages) {
      expect(page.steps.length, greaterThanOrEqualTo(2));
      expect(page.label, isNotEmpty);
    }
  });

  test('les routes principales trouvent la bonne visite', () {
    expect(TourCatalog.forPath('/')?.key, 'home');
    expect(TourCatalog.forPath('/circles')?.key, 'circles');
    expect(TourCatalog.forPath('/circles/abc')?.key, 'circles');
    expect(TourCatalog.forPath('/circles/abc/albums')?.key, 'albums');
    expect(TourCatalog.forPath('/circles/abc/story')?.key, 'story');
    expect(TourCatalog.forPath('/chat/abc')?.key, 'chat');
    expect(TourCatalog.forPath('/transmission/mots')?.key, 'transmission');
    expect(
      TourCatalog.forPath('/transmission/mots/recus')?.key,
      'inbox',
    );
    expect(TourCatalog.forPath('/premium')?.key, 'premium');
    expect(TourCatalog.forPath('/profile')?.key, 'profile');
    expect(TourCatalog.forPath('/admin/deaths')?.key, 'admin');
  });

  test('une route inconnue ne déclenche pas de visite', () {
    expect(TourCatalog.forPath('/inconnu'), isNull);
  });
}
