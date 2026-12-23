import 'package:bicimad_social/app/providers.dart';
import 'package:bicimad_social/features/trips/domain/trip.dart';
import 'package:bicimad_social/features/wrapped/data/simpsons_episodes.dart';
import 'package:bicimad_social/features/wrapped/domain/wrapped_report.dart';
import 'package:bicimad_social/features/wrapped/domain/wrapped_summary.dart';
import 'package:bicimad_social/features/wrapped/presentation/wrapped_distance_city.dart';
import 'package:bicimad_social/features/wrapped/presentation/wrapped_entry.dart';
import 'package:bicimad_social/features/wrapped/presentation/wrapped_screen.dart';
import 'package:bicimad_social/features/wrapped/presentation/wrapped_texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  test(
    'el maratón empieza pasado el umbral y vuelve al primer episodio en cada vuelta',
    () {
      const threshold = trilogySeconds * 5 ~/ 2;
      expect(wrappedSimpsonsComparison(threshold), isNull);
      final first = wrappedSimpsonsComparison(threshold + 1)!;
      expect(first.text, contains('63 capítulos'));
      expect(first.footer, startsWith('Irías por «'));
      expect(first.image, simpsonsEpisodes[63].image);
      final cycle = simpsonsEpisodes.length * 22 * 60;
      expect(
        wrappedSimpsonsComparison(cycle - 1)!.image,
        simpsonsEpisodes.last.image,
      );
      expect(
        wrappedSimpsonsComparison(cycle)!.image,
        simpsonsEpisodes.first.image,
      );
      expect(
        wrappedSimpsonsComparison(2 * cycle + 1320)!.footer,
        contains('vuelta 3'),
      );
      expect(
        wrappedSimpsonsComparison(2 * cycle + 1320)!.title,
        'Bart the Genius',
      );
    },
  );
  test('el Wrapped se ofrece en diciembre y enero', () {
    expect(wrappedYearOffered(DateTime(2026, 12, 1)), 2026);
    expect(wrappedYearOffered(DateTime(2027, 1, 31)), 2026);
    expect(wrappedYearOffered(DateTime(2026, 11, 30)), isNull);
  });

  test(
    'la distancia selecciona el nuevo destino desde el límite del rango',
    () {
      final destinations = {
        0: 'lavapies',
        1999.9: 'lavapies',
        2000: 'cuatro-caminos',
        49999.9: 'alcala-de-henares',
        50000: 'toledo',
        100000: 'valladolid',
        599999.9: 'oporto',
        600000: 'barcelona',
        9999999.9: 'nueva-delhi',
        10000000: 'katmandu',
        15000000: 'katmandu',
      };
      for (final entry in destinations.entries) {
        final city = WrappedDistanceCity.forMeters(entry.key.toDouble());
        expect(city.id, entry.value, reason: '${entry.key} m');
        expect(city.assetPath, 'assets/cities/images/${entry.value}.jpg');
      }
    },
  );

  test(
    'la frecuencia cuenta el año completo o solo los días transcurridos',
    () {
      expect(
        wrappedTripDaysText(
          activeDays: 196,
          year: 2026,
          now: DateTime(2027, 1, 1),
        ),
        '196 días · Usaste BiciMAD el 54 % de los días.',
      );
      expect(
        wrappedTripDaysText(
          activeDays: 183,
          year: 2024,
          now: DateTime(2025, 1, 1),
        ),
        '183 días · Usaste BiciMAD el 50 % de los días.',
      );
      expect(
        wrappedTripDaysText(
          activeDays: 2,
          year: 2026,
          now: DateTime(2026, 1, 3),
        ),
        '2 días · Usaste BiciMAD el 67 % de los días.',
      );
      expect(
        wrappedTripDaysText(
          activeDays: 1,
          year: 2026,
          now: DateTime(2026, 1, 10),
        ),
        '1 día · Usaste BiciMAD el 10 % de los días.',
      );
      expect(
        wrappedTripDaysText(
          activeDays: 1,
          year: 2026,
          now: DateTime(2026, 1, 1),
        ),
        '1 día · Usaste BiciMAD el 100 % de los días.',
      );
    },
  );

  test('el tiempo en bici se compara con las duraciones de la trilogía', () {
    expect(wrappedTimeComparison(89 * 60), contains('el 50 % de la primera'));
    expect(
      wrappedTimeComparison(178 * 60 - 1),
      contains('el 99 % de la primera'),
    );
    expect(wrappedTimeComparison(178 * 60), contains('la primera película'));
    expect(
      wrappedTimeComparison(357 * 60 - 1),
      contains('la primera película'),
    );
    expect(wrappedTimeComparison(357 * 60), contains('las dos primeras'));
    expect(wrappedTimeComparison(558 * 60 - 1), contains('las dos primeras'));
    expect(wrappedTimeComparison(558 * 60), contains('una vez la trilogía'));
    expect(
      wrappedTimeComparison(2 * 558 * 60),
      contains('2 veces la trilogía'),
    );
  });

  testWidgets('la bienvenida abre el Wrapped y se recuerda por año', (
    tester,
  ) async {
    final storage = InMemorySecureKeyValueStore();
    int? openedYear;

    Future<void> startApp(int year) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [secureKeyValueStoreProvider.overrideWithValue(storage)],
          child: MaterialApp(
            home: Scaffold(
              body: WrappedWelcome(
                year: year,
                onOpen: (year) => openedYear = year,
                child: const Text('Mi Perfil'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await startApp(2026);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tap(find.text('Ver mi Wrapped'));
    await tester.pumpAndSettle();
    expect(openedYear, 2026);
    expect(find.byType(BottomSheet), findsNothing);

    await startApp(2026);
    expect(find.byType(BottomSheet), findsNothing);

    await startApp(2027);
    expect(find.text('Tu 2027\nen BiciMAD'), findsOneWidget);
  });

  testWidgets('recorre la historia hasta la tarjeta para compartir', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 760);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final report = WrappedReport.build(
      summary: WrappedSummary.fromJourneys(
        year: 2026,
        journeys: [
          for (var day = 1; day <= 25; day++)
            Trip(
              id: '$day',
              externalId: '$day',
              userId: 'me',
              originStationId: 'S1',
              originStationName: '1 - Metro Sol',
              destinationStationId: 'S2',
              destinationStationName: '2 - Metro Callao',
              startedAt: DateTime(2026, 3, day, 23),
              durationSeconds: 300,
              isShared: false,
              directDistanceMeters: 1500,
              netElevationMeters: day == 1 ? 12 : null,
            ),
        ],
      ),
    );
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedStory(
            report: report,
            displayName: 'Carolina',
            onClose: () => closed = true,
            autoAdvance: null,
            now: DateTime(2027, 1, 1),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Tu 2026 en BiciMAD'), findsOneWidget);
    final quizPhoto = find.image(const AssetImage('assets/images/rajoy.png'));
    final quizPhotoYes = find.image(
      const AssetImage('assets/images/rajoy_yes.png'),
    );
    final quizPhotoNo = find.image(
      const AssetImage('assets/images/rajoy_no.png'),
    );
    expect(quizPhoto, findsNothing);
    Future<void> next() async {
      await tester.tapAt(
        tester.getCenter(find.byType(WrappedStory)) + const Offset(150, 0),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
    }

    await next();
    expect(
      find.text('¿Cuántos viajes crees que hiciste este año?'),
      findsOneWidget,
    );
    expect(quizPhoto, findsOneWidget);
    expect(
      tester.getTopLeft(quizPhoto).dy,
      greaterThan(tester.getBottomLeft(find.byType(FilledButton).last).dy),
    );
    await tester.tap(find.text('15'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Casi. Fueron 25.'), findsOneWidget);
    expect(find.text('25 ✓'), findsOneWidget);
    expect(quizPhoto, findsNothing);
    expect(quizPhotoNo, findsOneWidget);
    expect(quizPhotoYes, findsNothing);

    await next();
    expect(quizPhoto, findsNothing);
    expect(find.text('25'), findsOneWidget);
    expect(find.textContaining('Sigue a más gente'), findsOneWidget);
    expect(
      find.text('25 días · Usaste BiciMAD el 6,8 % de los días.'),
      findsOneWidget,
    );
    await next();
    expect(find.text('37,5 km'), findsOneWidget);
    expect(find.textContaining('desnivel subidos'), findsNothing);
    final distanceTitle = find.text('Hasta Alcalá de Henares');
    final cityPhoto = find.image(
      const AssetImage('assets/cities/images/alcala-de-henares.jpg'),
    );
    expect(distanceTitle, findsOneWidget);
    expect(cityPhoto, findsOneWidget);
    final distanceCaption = find.textContaining(
      'Sales de la Puerta del Sol y te plantas aquí.',
    );
    expect(
      tester.getTopLeft(cityPhoto).dy -
          tester.getBottomLeft(distanceCaption).dy,
      closeTo(18, 1),
    );
    final photoCredit = find.textContaining('José Luis Filpo Cabana');
    expect(photoCredit, findsNothing);
    await tester.tap(find.byTooltip('Créditos de la foto'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(photoCredit, findsOneWidget);
    expect(find.text('Ver original'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(photoCredit, findsNothing);
    await next();
    expect(find.text('2,1 h'), findsOneWidget);
    expect(find.textContaining('Viaje medio'), findsNothing);
    expect(find.textContaining('El más largo'), findsNothing);
    expect(
      find.textContaining('el 70 % de la primera película'),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/images/el-senor-de-los-anillos.png')),
      findsOneWidget,
    );
    await next();
    expect(find.text('Tu mes fuerte: marzo'), findsOneWidget);
    await next();
    expect(find.text('1 - Metro Sol'), findsOneWidget);
    await next();
    expect(find.text('Fiel a su ruta nocturno'), findsOneWidget);
    final riderStatistic = find.text('Hiciste 25 viajes por tu ruta favorita.');
    final riderPhoto = find.image(
      const AssetImage('assets/images/fiel_a_su_ruta.png'),
    );
    expect(riderStatistic, findsOneWidget);
    expect(riderPhoto, findsOneWidget);
    expect(
      tester.getTopLeft(riderPhoto).dy,
      greaterThan(tester.getBottomLeft(riderStatistic).dy),
    );
    await next();
    expect(find.text('Ave nocturna'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await next();
    }
    expect(find.text('Compartir'), findsOneWidget);
    expect(find.text('MI 2026 EN BICIMAD'), findsOneWidget);
    expect(find.text('Ver otra vez'), findsOneWidget);
    await tester.tap(find.text('Ver otra vez'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Tu 2026 en BiciMAD'), findsOneWidget);

    await next();
    expect(quizPhoto, findsOneWidget);
    await tester.tap(find.text('25'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('¡Exacto! Te conoces bien.'), findsOneWidget);
    expect(quizPhoto, findsNothing);
    expect(quizPhotoYes, findsOneWidget);
    expect(quizPhotoNo, findsNothing);

    await tester.tap(find.byTooltip('Cerrar'));
    expect(closed, isTrue);
  });

  testWidgets('un año sin viajes muestra un aviso', (tester) async {
    final report = WrappedReport.build(
      summary: WrappedSummary.fromJourneys(year: 2026, journeys: const []),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedStory(report: report, displayName: 'X', onClose: () {}),
        ),
      ),
    );
    expect(find.text('Aún no hay viajes'), findsOneWidget);
  });

  testWidgets('avanza sola y se detiene en la tarjeta final', (tester) async {
    final report = WrappedReport.build(
      summary: WrappedSummary.fromJourneys(
        year: 2026,
        journeys: [
          Trip(
            id: '1',
            externalId: '1',
            userId: 'me',
            originStationId: 'S1',
            originStationName: 'A',
            destinationStationId: 'S2',
            destinationStationName: 'B',
            startedAt: DateTime(2026, 3, 1, 12),
            durationSeconds: 300,
            isShared: false,
            directDistanceMeters: 1000,
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedStory(
            report: report,
            displayName: 'X',
            onClose: () {},
            autoAdvance: const Duration(seconds: 1),
          ),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 1100));
    }
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Compartir'), findsOneWidget);
  });
}
