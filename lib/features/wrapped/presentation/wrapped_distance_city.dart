class WrappedDistanceCity {
  const WrappedDistanceCity({
    required this.id,
    required this.name,
    required this.minimumKm,
    required this.photoDescription,
    required this.photoAuthor,
    required this.photoLicense,
    required this.photoSource,
  });

  final String id;
  final String name;
  final int minimumKm;
  final String photoDescription;
  final String photoAuthor;
  final String photoLicense;
  final String photoSource;

  String get assetPath => 'assets/cities/images/$id.jpg';

  static WrappedDistanceCity forMeters(double meters) => _cities.lastWhere(
    (city) => meters >= city.minimumKm * 1000,
    orElse: () => _cities.first,
  );
}

// Ranges and photo credits from assets/cities/ciudades.md.
const _cities = [
  WrappedDistanceCity(
    id: 'lavapies',
    name: 'Lavapiés',
    minimumKm: 0,
    photoDescription: 'Plaza de Lavapiés',
    photoAuthor: 'Liberaler Humanist',
    photoLicense: 'CC BY-SA 3.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Plaza_Lavapies%2C_Madrid%2C_13.08.14.jpg',
  ),
  WrappedDistanceCity(
    id: 'cuatro-caminos',
    name: 'Cuatro Caminos',
    minimumKm: 2,
    photoDescription: 'Glorieta de Cuatro Caminos',
    photoAuthor: 'Malopez 21',
    photoLicense: 'CC BY-SA 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Glorieta_de_Cuatro_Caminos%2C_panor%C3%A1mica.JPG',
  ),
  WrappedDistanceCity(
    id: 'plaza-de-castilla',
    name: 'Plaza de Castilla',
    minimumKm: 5,
    photoDescription: 'Puerta de Europa (Torres KIO)',
    photoAuthor: 'Deensel',
    photoLicense: 'CC BY 2.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Torres_KIO_%2837719354701%29.jpg',
  ),
  WrappedDistanceCity(
    id: 'getafe',
    name: 'Getafe',
    minimumKm: 10,
    photoDescription: 'Catedral de la Magdalena',
    photoAuthor: 'Fernando',
    photoLicense: 'CC BY-SA 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Getafe_Cathedral_2021_-_West_Facade_Side.jpg',
  ),
  WrappedDistanceCity(
    id: 'alcala-de-henares',
    name: 'Alcalá de Henares',
    minimumKm: 25,
    photoDescription: 'Colegio Mayor de San Ildefonso (Universidad)',
    photoAuthor: 'José Luis Filpo Cabana',
    photoLicense: 'CC BY 3.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Universidad_de_Alcal%C3%A1_de_Henares._Fachada.jpg',
  ),
  WrappedDistanceCity(
    id: 'toledo',
    name: 'Toledo',
    minimumKm: 50,
    photoDescription: 'Alcázar de Toledo',
    photoAuthor: 'Fernando',
    photoLicense: 'CC BY-SA 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:FP_Toledo_Alcazar_2025_-_Views.jpg',
  ),
  WrappedDistanceCity(
    id: 'valladolid',
    name: 'Valladolid',
    minimumKm: 100,
    photoDescription: 'Plaza Mayor',
    photoAuthor: 'Ángel (Flickr)',
    photoLicense: 'CC BY 2.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Plaza_Mayor_Valladolid1.jpg',
  ),
  WrappedDistanceCity(
    id: 'albacete',
    name: 'Albacete',
    minimumKm: 200,
    photoDescription: 'Catedral de San Juan Bautista',
    photoAuthor: 'Diego Delso',
    photoLicense: 'CC BY-SA 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Catedral_de_San_Juan_Bautista%2C_Albacete%2C_Espa%C3%B1a%2C_2022-07-12%2C_DD_13.jpg',
  ),
  WrappedDistanceCity(
    id: 'valencia',
    name: 'Valencia',
    minimumKm: 300,
    photoDescription: 'Ciudad de las Artes y las Ciencias',
    photoAuthor: 'Javier Boadella',
    photoLicense: 'CC BY-SA 3.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Hemisferic_y_Palacio_de_las_Artes_Reina_Sofia%2C_Valencia.jpg',
  ),
  WrappedDistanceCity(
    id: 'granada',
    name: 'Granada',
    minimumKm: 400,
    photoDescription: 'La Alhambra',
    photoAuthor: 'Diego Delso',
    photoLicense: 'CC BY-SA 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Granada_-_View_from_Mirador_de_San_Nicol%C3%A1s_-_02.jpg',
  ),
  WrappedDistanceCity(
    id: 'oporto',
    name: 'Oporto',
    minimumKm: 500,
    photoDescription: 'Puente Don Luis I',
    photoAuthor: 'Diego Delso',
    photoLicense: 'CC BY-SA 3.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Puente_Don_Luis_I%2C_Oporto%2C_Portugal%2C_2012-05-09%2C_DD_02.JPG',
  ),
  WrappedDistanceCity(
    id: 'barcelona',
    name: 'Barcelona',
    minimumKm: 600,
    photoDescription: 'Sagrada Família',
    photoAuthor: 'ProtoplasmaKid',
    photoLicense: 'CC BY 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Fachada_de_la_Sagrada_Familia_-_2026_-_a.jpg',
  ),
  WrappedDistanceCity(
    id: 'toulouse',
    name: 'Toulouse',
    minimumKm: 700,
    photoDescription: 'Capitolio',
    photoAuthor: 'Benh LIEU SONG',
    photoLicense: 'CC BY-SA 3.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Toulouse_Capitole_Night_Wikimedia_Commons.jpg',
  ),
  WrappedDistanceCity(
    id: 'narbona',
    name: 'Narbona',
    minimumKm: 800,
    photoDescription: 'Catedral de San Justo y San Pastor',
    photoAuthor: 'Benh LIEU SONG',
    photoLicense: 'CC BY-SA 3.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Narbonne_Cathedrale_Saint_Just_et_Saint_Pasteur.jpg',
  ),
  WrappedDistanceCity(
    id: 'montpellier',
    name: 'Montpellier',
    minimumKm: 900,
    photoDescription: 'Place de la Comédie',
    photoAuthor: 'Fritz Geller-Grimm',
    photoLicense: 'CC BY-SA 2.5',
    photoSource: 'https://commons.wikimedia.org/wiki/File:Montpellier_fg02.jpg',
  ),
  WrappedDistanceCity(
    id: 'marsella',
    name: 'Marsella',
    minimumKm: 1000,
    photoDescription: 'Notre-Dame de la Garde',
    photoAuthor: 'Benh LIEU SONG',
    photoLicense: 'CC BY-SA 3.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Notre_Dame_de_la_Garde.jpg',
  ),
  WrappedDistanceCity(
    id: 'paris',
    name: 'París',
    minimumKm: 1200,
    photoDescription: 'Torre Eiffel',
    photoAuthor: 'Benh LIEU SONG',
    photoLicense: 'Dominio público',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Tour_Eiffel_Wikimedia_Commons_%28cropped%29.jpg',
  ),
  WrappedDistanceCity(
    id: 'roma',
    name: 'Roma',
    minimumKm: 1500,
    photoDescription: 'Coliseo',
    photoAuthor: 'FeaturedPics',
    photoLicense: 'CC BY-SA 4.0',
    photoSource: 'https://commons.wikimedia.org/wiki/File:Colosseo_2020.jpg',
  ),
  WrappedDistanceCity(
    id: 'berlin',
    name: 'Berlín',
    minimumKm: 2000,
    photoDescription: 'Puerta de Brandeburgo',
    photoAuthor: 'Thomas Wolf, www.foto-tw.de',
    photoLicense: 'CC BY-SA 3.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Brandenburger_Tor_abends.jpg',
  ),
  WrappedDistanceCity(
    id: 'budapest',
    name: 'Budapest',
    minimumKm: 2500,
    photoDescription: 'Parlamento',
    photoAuthor: 'Kilyann Le Hen',
    photoLicense: 'CC BY 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Hungarian_Parliament_Building_from_across_the_Danube%2C_2025-01-11.jpg',
  ),
  WrappedDistanceCity(
    id: 'atenas',
    name: 'Atenas',
    minimumKm: 3000,
    photoDescription: 'Acrópolis',
    photoAuthor: 'Giles Laurent',
    photoLicense: 'CC BY-SA 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:1029_Acropolis_of_Athens_in_Greece_at_night_Photo_by_Giles_Laurent.jpg',
  ),
  WrappedDistanceCity(
    id: 'moscu',
    name: 'Moscú',
    minimumKm: 4000,
    photoDescription: 'Catedral de San Basilio',
    photoAuthor: 'Tsy1980',
    photoLicense: 'CC BY-SA 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Saint_Basil%27s_Cathedral_in_Moscow.jpg',
  ),
  WrappedDistanceCity(
    id: 'teheran',
    name: 'Teherán',
    minimumKm: 5000,
    photoDescription: 'Torre Azadi',
    photoAuthor: 'Blondinrikard Fröberg',
    photoLicense: 'CC BY 2.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Azadi_Tower_%2829358497718%29.jpg',
  ),
  WrappedDistanceCity(
    id: 'nueva-delhi',
    name: 'Nueva Delhi',
    minimumKm: 7000,
    photoDescription: 'Puerta de la India',
    photoAuthor: 'AKS.9955',
    photoLicense: 'CC BY-SA 4.0',
    photoSource: 'https://commons.wikimedia.org/wiki/File:India_Gate_front.jpg',
  ),
  WrappedDistanceCity(
    id: 'katmandu',
    name: 'Katmandú',
    minimumKm: 10000,
    photoDescription: 'Estupa de Swayambhunath',
    photoAuthor: 'Nabin K. Sapkota',
    photoLicense: 'CC BY-SA 4.0',
    photoSource:
        'https://commons.wikimedia.org/wiki/File:Swayambhunath_2018.jpg',
  ),
];
