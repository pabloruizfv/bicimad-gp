import '../../../core/utils/metric_formatters.dart';
import '../../achievements/domain/achievement.dart';
import '../domain/wrapped_extras.dart';
import '../domain/wrapped_report.dart';
import '../domain/wrapped_summary.dart';
import '../data/simpsons_episodes.dart' show trilogySeconds;

class WrappedAwardText {
  const WrappedAwardText({
    required this.title,
    required this.description,
    required this.emoji,
  });

  final String title;
  final String description;
  final String emoji;
}

WrappedAwardText wrappedAwardText(WrappedAward award) {
  final network = award.scope == WrappedAwardScope.network;
  return switch (award.id) {
    WrappedAwardId.districtChampion => WrappedAwardText(
      title: 'Campeón del barrio',
      description:
          'Tienes el mejor tiempo de tu red en más rutas de '
          '${award.detail ?? 'tu distrito'} que nadie.',
      emoji: '🏆',
    ),
    WrappedAwardId.nightOwl => const WrappedAwardText(
      title: 'Ave nocturna',
      description: 'Hiciste más viajes de noche (21:00 a 07:00) que de día.',
      emoji: '🦉',
    ),
    WrappedAwardId.climber => WrappedAwardText(
      title: 'Escalador',
      description: network
          ? 'Nadie en tu red ha subido más metros que tú.'
          : 'Has subido más de 1.000 metros de desnivel este año.',
      emoji: '⛰️',
    ),
    WrappedAwardId.explorer => const WrappedAwardText(
      title: 'Explorador',
      description: 'Has usado más estaciones distintas que nadie en tu red.',
      emoji: '🧭',
    ),
    WrappedAwardId.lightning => const WrappedAwardText(
      title: 'Rayo',
      description: 'La mejor velocidad media equivalente de tu red.',
      emoji: '⚡',
    ),
    WrappedAwardId.unstoppable => const WrappedAwardText(
      title: 'Imparable',
      description: 'Dos semanas o más seguidas cogiendo la bici cada día.',
      emoji: '🔥',
    ),
    WrappedAwardId.districtHopper => const WrappedAwardText(
      title: 'Trotabarrios',
      description: 'Has pasado por al menos 10 distritos de Madrid.',
      emoji: '🗺️',
    ),
    WrappedAwardId.earlyBird => const WrappedAwardText(
      title: 'Madrugador',
      description: 'Casi la mitad de tus viajes empiezan antes de las 9:00.',
      emoji: '🌅',
    ),
    WrappedAwardId.winterWarrior => const WrappedAwardText(
      title: 'Guerrero del invierno',
      description: 'Pedaleaste más en invierno que en verano.',
      emoji: '❄️',
    ),
    WrappedAwardId.creatureOfHabit => const WrappedAwardText(
      title: 'Rutinario',
      description: 'Más de la mitad de tus viajes son tu ruta de siempre.',
      emoji: '🔁',
    ),
    WrappedAwardId.loyalBike => const WrappedAwardText(
      title: 'Fiel a su bici',
      description: 'Has repetido la misma bici 5 veces o más.',
      emoji: '🚲',
    ),
    WrappedAwardId.zenRider => const WrappedAwardText(
      title: 'Paseante zen',
      description: 'Sin prisa: disfrutas del paseo más que nadie.',
      emoji: '🧘',
    ),
  };
}

String wrappedRankText(WrappedRank? rank) {
  if (rank == null) {
    return 'Sigue a más gente para compararte con tu red.';
  }
  if (rank.position == 1) {
    return 'Número 1 de las ${rank.total} personas de tu red.';
  }
  return 'Puesto ${rank.position} de ${rank.total} en tu red: '
      'más que el ${rank.beatsPercent} %.';
}

const _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

const _weekdays = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábados',
  'domingos',
];

String wrappedMonthName(int month) => _months[month - 1];

String wrappedWeekdayName(int weekday) => _weekdays[weekday - 1];

String wrappedTripDaysText({
  required int activeDays,
  required int year,
  required DateTime now,
}) {
  final today = now.toLocal();
  final start = DateTime.utc(year);
  // Use calendar dates so daylight saving changes do not affect the count.
  final end = today.year == year
      ? DateTime.utc(year, today.month, today.day + 1)
      : DateTime.utc(year + 1);
  final periodDays = end.difference(start).inDays;
  final share = (activeDays / periodDays).clamp(0.0, 1.0).toDouble();
  final unit = activeDays == 1 ? 'día' : 'días';
  return '$activeDays $unit · Usaste BiciMAD el ${_wrappedShare(share)} de los días.';
}

String wrappedHours(int seconds) {
  final hours = seconds / 3600;
  if (hours < 1) {
    return '${(seconds / 60).round()} min';
  }
  return '${hours.toStringAsFixed(hours < 10 ? 1 : 0).replaceAll('.', ',')} h';
}

String wrappedKm(double meters) {
  final km = meters / 1000;
  return '${km.toStringAsFixed(km < 100 ? 1 : 0).replaceAll('.', ',')} km';
}

String wrappedTraitText(WrappedTrait trait) => switch (trait) {
  WrappedTrait.tripCount => 'el número de viajes',
  WrappedTrait.tripDistance => 'la distancia de cada viaje',
  WrappedTrait.tripDuration => 'lo que dura cada viaje',
  WrappedTrait.nightShare => 'cuánto pedaleáis de noche',
  WrappedTrait.climbing => 'las cuestas que subís',
  WrappedTrait.stationVariety => 'las ganas de probar estaciones',
  WrappedTrait.tripsPerDay => 'los viajes que hacéis cada día',
};

String wrappedSoulmateBody(WrappedSoulmate soulmate) {
  final traits = soulmate.sharedTraits.map(wrappedTraitText).toList();
  final joined = traits.length < 2
      ? traits.join()
      : '${traits.first} y ${traits.last}';
  return 'Es la persona de tu red que pedalea más como tú. '
      'Os parecéis sobre todo en $joined.';
}

/// Approximate running times of the theatrical cuts, in seconds.
String wrappedTimeComparison(int seconds) {
  const firstFilm = 178 * 60;
  const firstTwoFilms = firstFilm + 179 * 60;
  const trilogy = trilogySeconds;
  if (seconds >= trilogy) {
    final times = (seconds / trilogy).toStringAsFixed(1);
    final repetitions = times == '1.0'
        ? 'una vez'
        : '${times.replaceFirst(RegExp(r'\.0$'), '').replaceAll('.', ',')} veces';
    return 'Como ver $repetitions la trilogía de El Señor de los Anillos.';
  }
  if (seconds >= firstTwoFilms) {
    return 'Como ver las dos primeras películas de El Señor de los Anillos.';
  }
  if (seconds >= firstFilm) {
    return 'Te dio tiempo a ver la primera película de El Señor de los Anillos entera.';
  }
  final share = (seconds * 100 ~/ firstFilm).clamp(0, 99);
  return 'Eso es el $share % de la primera película de El Señor de los Anillos.';
}

String wrappedArchetypeTitle(WrappedArchetype archetype) {
  final noun = switch (archetype.style) {
    WrappedRiderStyle.routine => 'Fiel a su ruta',
    WrappedRiderStyle.explorer => 'Explorador',
    WrappedRiderStyle.climber => 'Cabra montesa',
    WrappedRiderStyle.speedster => 'Cohete',
    WrappedRiderStyle.urban => 'Ciclista urbano',
  };
  final time = switch (archetype.time) {
    WrappedRiderTime.night => 'nocturno',
    WrappedRiderTime.early => 'madrugador',
    WrappedRiderTime.weekend => 'de fin de semana',
    WrappedRiderTime.weekday => 'de diario',
  };
  return '$noun $time';
}

String wrappedArchetypeStatistic(
  WrappedRiderStyle style,
  WrappedSummary summary,
) {
  String trips(int count) => '$count ${count == 1 ? 'viaje' : 'viajes'}';
  final favoriteRouteTrips = (summary.roundTripRouteShare * summary.totalTrips)
      .round();
  return switch (style) {
    WrappedRiderStyle.routine =>
      'Hiciste ${trips(favoriteRouteTrips)} por tu ruta favorita.',
    WrappedRiderStyle.explorer =>
      'Pasaste por ${summary.distinctStations} estaciones distintas.',
    WrappedRiderStyle.climber =>
      'En ${trips(summary.climbingTrips)} '
          'subiste más de ${climbingTripElevationThresholdMeters.round()} metros.',
    WrappedRiderStyle.speedster =>
      'Pedaleaste a ${formatSpeedKmh(summary.equivalentAverageSpeedKmh).replaceFirst('.0 km/h', ' km/h').replaceAll('.', ',')} de media.',
    WrappedRiderStyle.urban =>
      'Hiciste ${trips(summary.totalTrips)} '
          'en ${summary.activeDays} ${summary.activeDays == 1 ? 'día' : 'días'}.',
  };
}

String _wrappedShare(double share) {
  final percentage = (share * 100).toStringAsFixed(share < 0.1 ? 1 : 0);
  return '${percentage.replaceFirst(RegExp(r'\.0$'), '').replaceAll('.', ',')} %';
}

String wrappedArchetypeBody(WrappedArchetype archetype) {
  final style = switch (archetype.style) {
    WrappedRiderStyle.routine =>
      'Tienes una ruta favorita a la que vuelves a menudo.',
    WrappedRiderStyle.explorer =>
      'Te gusta variar de estación y descubrir otros rincones de la ciudad.',
    WrappedRiderStyle.climber => 'Las cuestas de Madrid no te asustan.',
    WrappedRiderStyle.speedster =>
      'Tu ritmo sobre la bici destaca en tus viajes.',
    WrappedRiderStyle.urban => 'La bici es tu forma de moverte por la ciudad.',
  };
  final time = switch (archetype.time) {
    WrappedRiderTime.night => 'Y la noche es tuya.',
    WrappedRiderTime.early => 'Y madrugas más que nadie.',
    WrappedRiderTime.weekend => 'Sobre todo cuando llega el finde.',
    WrappedRiderTime.weekday => 'Sobre todo entre semana.',
  };
  return '$style $time';
}

String wrappedChallengeText(WrappedChallenge challenge) {
  final remaining = challenge.remaining;
  final what = switch (challenge.unit) {
    WrappedChallengeUnit.days =>
      '$remaining ${remaining == 1 ? 'día' : 'días'} más de racha',
    WrappedChallengeUnit.meters => '$remaining m más de desnivel',
    WrappedChallengeUnit.districts =>
      '$remaining ${remaining == 1 ? 'distrito' : 'distritos'} más',
    WrappedChallengeUnit.trips =>
      '$remaining ${remaining == 1 ? 'viaje' : 'viajes'} más con tu bici favorita',
  };
  final verb = remaining == 1 ? 'Te falta' : 'Te faltan';
  return '$verb $what para conseguirlo. ¿Lo logras el año que viene?';
}
