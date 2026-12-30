/// Modelo de película y catálogo semilla para Cloud Firestore.
class Pelicula {
  final String id;
  final String titulo;
  final String categoria;
  final String imagen;
  final String? banner;
  final String anio;
  final String duracion;
  final double calificacion;
  final String sinopsis;
  final String videoUrl;
  final String? trailerUrl;

  const Pelicula({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.imagen,
    this.banner,
    required this.anio,
    required this.duracion,
    required this.calificacion,
    required this.sinopsis,
    required this.videoUrl,
    this.trailerUrl,
  });

  /// Crea una instancia de [Pelicula] a partir de un documento de Firestore.
  factory Pelicula.fromMap(Map<String, dynamic> map, {required String id}) {
    return Pelicula(
      id: id,
      titulo: map['titulo'] as String? ?? 'Sin título',
      categoria: map['categoria'] as String? ?? '',
      imagen: map['imagen'] as String? ?? '',
      banner: map['banner'] as String?,
      anio: map['anio'] as String? ?? '',
      duracion: map['duracion'] as String? ?? '',
      calificacion: (map['calificacion'] as num?)?.toDouble() ?? 0.0,
      sinopsis: map['sinopsis'] as String? ?? '',
      videoUrl: map['videoUrl'] as String? ?? '',
      trailerUrl: map['trailerUrl'] as String?,
    );
  }

  /// Convierte la película a un mapa compatible con Firestore.
  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'categoria': categoria,
      'imagen': imagen,
      if (banner != null) 'banner': banner,
      'anio': anio,
      'duracion': duracion,
      'calificacion': calificacion,
      'sinopsis': sinopsis,
      'videoUrl': videoUrl,
      if (trailerUrl != null) 'trailerUrl': trailerUrl,
    };
  }
}

const List<String> categorias = [
  'Marvel',
  'Series',
  'Animación',
  'Ciencia ficción y terror',
  'Drama y romance',
];

/// URLs HTTPS `.mp4` públicas verificadas (HTTP 200) para pruebas en Android y Web.
const List<String> videosPruebaVerificados = [
  'https://media.w3.org/2010/05/sintel/trailer.mp4',
  'https://media.w3.org/2010/05/bunny/trailer.mp4',
  'https://storage.googleapis.com/exoplayer-test-media-0/BigBuckBunny_320x180.mp4',
  'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
];

/// Catálogo semilla basado en los títulos originales del proyecto.
/// Se utiliza únicamente para cargar datos iniciales en Firestore sin duplicados.
const List<Pelicula> peliculasSemilla = [
  Pelicula(
    id: 'spider-man-brand-new-day',
    titulo: 'Spider-Man: Brand New Day',
    categoria: 'Marvel',
    imagen:
        'https://m.media-amazon.com/images/M/MV5BOWNjYWM3NWItOGE0ZS00MWRjLThiZWEtYjc4ZmNmMmU5ZTVmXkEyXkFqcGc@._V1_.jpg',
    anio: '2026',
    duracion: '2h 15m',
    calificacion: 4.7,
    sinopsis:
        'Peter Parker comienza una nueva etapa en solitario, protegiendo Nueva York mientras nadie recuerda quién es en realidad.',
    videoUrl: 'https://media.w3.org/2010/05/sintel/trailer.mp4',
  ),
  Pelicula(
    id: 'iron-man',
    titulo: 'Iron Man',
    categoria: 'Marvel',
    imagen: 'https://artworks.thetvdb.com/banners/movies/108/posters/108.jpg',
    anio: '2008',
    duracion: '2h 06m',
    calificacion: 4.6,
    sinopsis:
        'Tras ser secuestrado, el millonario Tony Stark construye una armadura de alta tecnología y decide usarla para proteger al mundo.',
    videoUrl: 'https://media.w3.org/2010/05/bunny/trailer.mp4',
  ),
  Pelicula(
    id: 'black-widow',
    titulo: 'Black Widow',
    categoria: 'Marvel',
    imagen:
        'https://artworks.thetvdb.com/banners/v4/movie/27759/posters/60e0d3f98fa90.jpg',
    anio: '2021',
    duracion: '2h 14m',
    calificacion: 4.1,
    sinopsis:
        'Natasha Romanoff enfrenta su pasado como espía cuando surge una conspiración ligada a la Habitación Roja.',
    videoUrl:
        'https://storage.googleapis.com/exoplayer-test-media-0/BigBuckBunny_320x180.mp4',
  ),
  Pelicula(
    id: 'guardianes-de-la-galaxia',
    titulo: 'Guardianes de la Galaxia',
    categoria: 'Marvel',
    imagen:
        'https://artworks.thetvdb.com/banners/v4/list/unknown/posters/62ed457b76162.jpg',
    anio: '2014',
    duracion: 'Colección',
    calificacion: 4.7,
    sinopsis:
        'Un grupo de inadaptados galácticos se une para salvar el universo una y otra vez, al ritmo de su mixtape.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  ),
  Pelicula(
    id: 'capitana-marvel',
    titulo: 'Capitana Marvel',
    categoria: 'Marvel',
    imagen:
        'https://artworks.thetvdb.com/banners/movies/10/posters/5f0b792fb2a15.jpg',
    anio: '2019',
    duracion: '2h 03m',
    calificacion: 4.2,
    sinopsis:
        'Carol Danvers descubre el origen de sus poderes mientras la Tierra queda en medio de una guerra entre dos razas alienígenas.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  ),
  Pelicula(
    id: 'avengers-doomsday',
    titulo: 'Avengers: Doomsday',
    categoria: 'Marvel',
    imagen: 'https://i.scdn.co/image/ab67616d0000b273c441c79ee3bbf1aeb9c40a8e',
    anio: '2026',
    duracion: '2h 30m',
    calificacion: 4.8,
    sinopsis:
        'Los Vengadores se reúnen para enfrentar a Doctor Doom, la mayor amenaza que el multiverso haya conocido.',
    videoUrl:
        'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
  ),
  Pelicula(
    id: 'the-big-bang-theory',
    titulo: 'The Big Bang Theory',
    categoria: 'Series',
    imagen: 'https://artworks.thetvdb.com/banners/posters/80379-18.jpg',
    anio: '2007',
    duracion: '12 temporadas',
    calificacion: 4.5,
    sinopsis:
        'Dos físicos brillantes pero torpes socialmente ven su rutina cambiar cuando Penny se muda al departamento de enfrente.',
    videoUrl: 'https://media.w3.org/2010/05/sintel/trailer.mp4',
  ),
  Pelicula(
    id: 'game-of-thrones',
    titulo: 'Game of Thrones',
    categoria: 'Series',
    imagen: 'https://artworks.thetvdb.com/banners/posters/121361-4.jpg',
    anio: '2011',
    duracion: '8 temporadas',
    calificacion: 4.8,
    sinopsis:
        'Nobles familias luchan por el control del Trono de Hierro mientras una antigua amenaza despierta más allá del Muro.',
    videoUrl: 'https://media.w3.org/2010/05/bunny/trailer.mp4',
  ),
  Pelicula(
    id: 'house-md',
    titulo: 'House M.D.',
    categoria: 'Series',
    imagen:
        'https://artworks.thetvdb.com/banners/series/73255/posters/230801.jpg',
    anio: '2004',
    duracion: '8 temporadas',
    calificacion: 4.7,
    sinopsis:
        'El doctor Gregory House, un genio del diagnóstico tan brillante como sarcástico, resuelve los casos médicos más difíciles.',
    videoUrl:
        'https://storage.googleapis.com/exoplayer-test-media-0/BigBuckBunny_320x180.mp4',
  ),
  Pelicula(
    id: 'the-punisher',
    titulo: 'The Punisher',
    categoria: 'Series',
    imagen:
        'https://artworks.thetvdb.com/banners/v4/list/unknown/posters/69fba11a98c1d.jpg',
    anio: '2017',
    duracion: '2 temporadas',
    calificacion: 4.4,
    sinopsis:
        'Frank Castle busca venganza contra los responsables de la muerte de su familia y destapa una conspiración militar.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  ),
  Pelicula(
    id: 'mar-salgado',
    titulo: 'Mar Salgado',
    categoria: 'Series',
    imagen: 'https://artworks.thetvdb.com/banners/posters/5bff5bc57d5be.jpg',
    anio: '2014',
    duracion: '1 temporada',
    calificacion: 3.9,
    sinopsis:
        'Una mujer regresa a su tierra natal en busca del hijo que le arrebataron al nacer, enfrentando secretos de familia.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  ),
  Pelicula(
    id: 'sabuesos',
    titulo: 'Sabuesos',
    categoria: 'Series',
    imagen:
        'https://image.tmdb.org/t/p/original/wQm6h3UkpN7oawGqoRxwoUPGfmg.jpg',
    anio: '2023',
    duracion: '2 temporadas',
    calificacion: 4.4,
    sinopsis:
        'Dos jóvenes boxeadores se enfrentan a una peligrosa red de prestamistas que se aprovecha de los más vulnerables.',
    videoUrl:
        'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
  ),
  Pelicula(
    id: 'la-casa-de-papel',
    titulo: 'La Casa de Papel',
    categoria: 'Series',
    imagen:
        'https://images.justwatch.com/poster/250564709/s718/la-casa-de-papel.jpg',
    anio: '2017',
    duracion: '5 partes',
    calificacion: 4.6,
    sinopsis:
        'El Profesor reúne a ocho criminales para ejecutar el atraco perfecto a la Fábrica Nacional de Moneda y Timbre.',
    videoUrl: 'https://media.w3.org/2010/05/sintel/trailer.mp4',
  ),
  Pelicula(
    id: 'los-simpson',
    titulo: 'Los Simpson',
    categoria: 'Animación',
    imagen: 'https://artworks.thetvdb.com/banners/posters/71663-15.jpg',
    anio: '1989',
    duracion: '+35 temporadas',
    calificacion: 4.6,
    sinopsis:
        'Homero, Marge, Bart, Lisa y Maggie viven las aventuras más absurdas en la ciudad de Springfield.',
    videoUrl: 'https://media.w3.org/2010/05/bunny/trailer.mp4',
  ),
  Pelicula(
    id: 'los-simpson-coleccion',
    titulo: 'Los Simpson: Colección',
    categoria: 'Animación',
    imagen:
        'https://artworks.thetvdb.com/banners/v4/list/unknown/posters/634e796b740ab.jpg',
    anio: '2007',
    duracion: 'Colección',
    calificacion: 4.3,
    sinopsis:
        'La película y los especiales de la familia amarilla más famosa de la televisión, reunidos en un solo lugar.',
    videoUrl:
        'https://storage.googleapis.com/exoplayer-test-media-0/BigBuckBunny_320x180.mp4',
  ),
  Pelicula(
    id: 'intensa-mente',
    titulo: 'Intensa-Mente',
    categoria: 'Animación',
    imagen:
        'https://artworks.thetvdb.com/banners/v4/list/unknown/posters/66ce885f02af8.jpg',
    anio: '2015',
    duracion: 'Colección',
    calificacion: 4.7,
    sinopsis:
        'Alegría, Tristeza, Furia, Temor y Desagrado guían a Riley desde el centro de control de su mente.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  ),
  Pelicula(
    id: 'el-rey-leon',
    titulo: 'El Rey León',
    categoria: 'Animación',
    imagen:
        'https://es.web.img2.acsta.net/c_310_420/medias/nmedia/18/68/20/31/19785394.jpg?coixp=47&coiyp=41',
    anio: '1994',
    duracion: '1h 28m',
    calificacion: 4.9,
    sinopsis:
        'El joven Simba huye de su reino tras la muerte de su padre y debe regresar para reclamar su lugar como rey.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  ),
  Pelicula(
    id: 'el-lorax',
    titulo: 'El Lorax',
    categoria: 'Animación',
    imagen:
        'https://m.media-amazon.com/images/M/MV5BMTU1MTAwMjk1NF5BMl5BanBnXkFtZTcwMDI5NDc4Ng@@._V1_.jpg',
    anio: '2012',
    duracion: '1h 26m',
    calificacion: 4.0,
    sinopsis:
        'Ted busca un árbol de verdad en una ciudad de plástico y descubre la historia del Lorax, guardián del bosque.',
    videoUrl:
        'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
  ),
  Pelicula(
    id: 'encanto',
    titulo: 'Encanto',
    categoria: 'Animación',
    imagen:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTk2w9R8XHYR4CSMT11qB-LFg8foMS4oEd3ANSzvfudqFAzLqW6t6ovn8Hup63CcAGp0zHz76ScZxQD5EG_O02aCEpYoBsX3BDSbCydmbs&s=10',
    anio: '2021',
    duracion: '1h 42m',
    calificacion: 4.5,
    sinopsis:
        'Mirabel, la única Madrigal sin un don mágico, podría ser la última esperanza de su familia en Colombia.',
    videoUrl: 'https://media.w3.org/2010/05/sintel/trailer.mp4',
  ),
  Pelicula(
    id: 'pocahontas',
    titulo: 'Pocahontas',
    categoria: 'Animación',
    imagen:
        'https://lumiere-a.akamaihd.net/v1/images/p_pocahontas_19873_d84f7162.jpeg',
    anio: '1995',
    duracion: '1h 21m',
    calificacion: 4.1,
    sinopsis:
        'Una joven nativa americana se enamora de un explorador inglés mientras su pueblo y los colonos están al borde de la guerra.',
    videoUrl: 'https://media.w3.org/2010/05/bunny/trailer.mp4',
  ),
  Pelicula(
    id: 'wish-el-poder-de-los-deseos',
    titulo: 'Wish: El poder de los deseos',
    categoria: 'Animación',
    imagen:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSwd0Cc_-BDBIHNQYKHpShBFQ3Ey7gYt0OI6fHPqsv4MTIgzTp4HglcaQeC&s=10',
    anio: '2023',
    duracion: '1h 35m',
    calificacion: 3.9,
    sinopsis:
        'Asha pide un deseo a las estrellas y recibe la ayuda de una pequeña estrella para enfrentar al rey Magnífico.',
    videoUrl:
        'https://storage.googleapis.com/exoplayer-test-media-0/BigBuckBunny_320x180.mp4',
  ),
  Pelicula(
    id: 'matrix',
    titulo: 'Matrix',
    categoria: 'Ciencia ficción y terror',
    imagen:
        'https://artworks.thetvdb.com/banners/movies/169/posters/5f274c00c85c1.jpg',
    anio: '1999',
    duracion: '2h 16m',
    calificacion: 4.9,
    sinopsis:
        'Neo descubre que el mundo es una simulación creada por máquinas y se une a la resistencia para liberar a la humanidad.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  ),
  Pelicula(
    id: 'mara',
    titulo: 'Mara',
    categoria: 'Ciencia ficción y terror',
    imagen: 'https://artworks.thetvdb.com/banners/movies/1714/posters/1714.jpg',
    anio: '2018',
    duracion: '1h 38m',
    calificacion: 3.6,
    sinopsis:
        'Una psicóloga criminal investiga un asesinato y descubre a un demonio que ataca a sus víctimas mientras duermen.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  ),
  Pelicula(
    id: 'resident-evil-noche-cero',
    titulo: 'Resident Evil: Noche Cero',
    categoria: 'Ciencia ficción y terror',
    imagen:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR8jABm2THdGExiOnQFiHkA5gjZHFMbD9eI37C6X6TT7z8BNzhH0pimxsUk&s=10',
    anio: '2026',
    duracion: '1h 50m',
    calificacion: 4.0,
    sinopsis:
        'Un mensajero queda atrapado en Raccoon City durante la noche en que el brote se sale de control.',
    videoUrl:
        'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
  ),
  Pelicula(
    id: 'alien-romulus',
    titulo: 'Alien: Romulus',
    categoria: 'Ciencia ficción y terror',
    imagen:
        'https://lumiere-a.akamaihd.net/v1/images/romulus_payoff_poster_las_bc34960b.jpeg?region=0,0,770,1100',
    anio: '2024',
    duracion: '1h 59m',
    calificacion: 4.3,
    sinopsis:
        'Un grupo de jóvenes colonos explora una estación espacial abandonada y se enfrenta a la forma de vida más aterradora del universo.',
    videoUrl: 'https://media.w3.org/2010/05/sintel/trailer.mp4',
  ),
  Pelicula(
    id: 'descendent',
    titulo: 'Descendent',
    categoria: 'Ciencia ficción y terror',
    imagen:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSNkdKsUk50MbU68IA18uP7KIuaM0qLx2BwMm6Y2cda-DY_q466DS9aUrk&s=10',
    anio: '2025',
    duracion: '1h 40m',
    calificacion: 3.7,
    sinopsis:
        'Tras un encuentro inexplicable en el muelle, un hombre empieza a sospechar que algo de otro mundo lo eligió.',
    videoUrl: 'https://media.w3.org/2010/05/bunny/trailer.mp4',
  ),
  Pelicula(
    id: 'sputnik',
    titulo: 'Sputnik',
    categoria: 'Ciencia ficción y terror',
    imagen:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTcrzdjeNCXk3MGWDILo944P19Q5YoiHXkRgWl4mgVoUj_d-W_C4y5ugMc&s=10',
    anio: '2020',
    duracion: '1h 53m',
    calificacion: 3.9,
    sinopsis:
        'Un cosmonauta regresa a la Tierra con un ser alienígena dentro de su cuerpo, y una doctora intenta separarlos.',
    videoUrl:
        'https://storage.googleapis.com/exoplayer-test-media-0/BigBuckBunny_320x180.mp4',
  ),
  Pelicula(
    id: 'el-planeta-de-los-simios',
    titulo: 'El planeta de los simios',
    categoria: 'Ciencia ficción y terror',
    imagen:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ0VwOUXD2LpQGnbeyKaNuZTX2tUIN41rmZwCEYjd_XvxxwwglBVMbhvrg&s=10',
    anio: '1968',
    duracion: '1h 52m',
    calificacion: 4.5,
    sinopsis:
        'Un astronauta aterriza en un planeta gobernado por simios inteligentes donde los humanos son esclavos.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  ),
  Pelicula(
    id: 'a-traves-del-mar',
    titulo: 'A través del mar',
    categoria: 'Drama y romance',
    imagen:
        'https://artworks.thetvdb.com/banners/v4/movie/340031/posters/6475dcb9dd7b7.jpg',
    anio: '2023',
    duracion: '1h 49m',
    calificacion: 4.0,
    sinopsis:
        'Raquel y Ares viven un verano a distancia que pondrá a prueba lo que sienten el uno por el otro.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  ),
  Pelicula(
    id: 'marabou',
    titulo: 'Marabou',
    categoria: 'Drama y romance',
    imagen:
        'https://artworks.thetvdb.com/banners/movies/310168/posters/kmfZpcHhFxZlQRGjOev4RuvbydE.jpg',
    anio: '2018',
    duracion: '15m',
    calificacion: 3.8,
    sinopsis:
        'Un cortometraje íntimo sobre identidad y amor, ambientado entre luces de neón y espejos.',
    videoUrl:
        'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
  ),
  Pelicula(
    id: 'titanic',
    titulo: 'Titanic',
    categoria: 'Drama y romance',
    imagen:
        'https://es.web.img3.acsta.net/c_310_420/medias/nmedia/18/86/91/41/19870073.jpg',
    anio: '1997',
    duracion: '3h 14m',
    calificacion: 4.8,
    sinopsis:
        'Jack y Rose, de mundos opuestos, se enamoran a bordo del barco que nadie creía que podía hundirse.',
    videoUrl: 'https://media.w3.org/2010/05/sintel/trailer.mp4',
  ),
  Pelicula(
    id: 'after-para-siempre',
    titulo: 'After: Para siempre',
    categoria: 'Drama y romance',
    imagen:
        'https://m.media-amazon.com/images/I/61DoD8JaAyL._AC_UF894,1000_QL80_.jpg',
    anio: '2023',
    duracion: '1h 33m',
    calificacion: 3.6,
    sinopsis:
        'Hardin viaja a Portugal para reencontrarse consigo mismo y cerrar para siempre su historia con Tessa.',
    videoUrl: 'https://media.w3.org/2010/05/bunny/trailer.mp4',
  ),
  Pelicula(
    id: 'bajo-la-misma-estrella',
    titulo: 'Bajo la misma estrella',
    categoria: 'Drama y romance',
    imagen:
        'https://m.media-amazon.com/images/M/MV5BYzJkNTQ1MmUtZjliYi00OGQwLTgyY2UtOTk3MTM1Mzk4NmRjXkEyXkFqcGc@._V1_.jpg',
    anio: '2014',
    duracion: '2h 06m',
    calificacion: 4.4,
    sinopsis:
        'Hazel y Gus se conocen en un grupo de apoyo para pacientes con cáncer y viven una historia de amor inolvidable.',
    videoUrl:
        'https://storage.googleapis.com/exoplayer-test-media-0/BigBuckBunny_320x180.mp4',
  ),
  Pelicula(
    id: 'tu-corazon-sera-destrozado',
    titulo: 'Tu corazón será destrozado',
    categoria: 'Drama y romance',
    imagen:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSjiqaMgIjGiROJK0e3gVJC_gPzyglgSVCj3ENANYktgAIli6GnBO0IFVo&s=10',
    anio: '2025',
    duracion: '1h 50m',
    calificacion: 3.8,
    sinopsis:
        'Basada en el bestseller de Anna Jane: una apuesta entre estudiantes se convierte en un romance tan intenso como peligroso.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  ),
  Pelicula(
    id: 'ingredientes-para-una-buena-peli-romantica',
    titulo: 'Ingredientes para una buena peli romántica',
    categoria: 'Drama y romance',
    imagen:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTjlt_QsMxz97YmzWGzrm2_zMUF1-5TeKq-mLDjeKeidRLNk1XFqkDjxV5o&s=10',
    anio: '2025',
    duracion: '1h 45m',
    calificacion: 4.0,
    sinopsis:
        'Dos jóvenes descubren que el amor no sigue ninguna receta: entre encuentros inesperados, dudas y segundas oportunidades, aprenden cuáles son los verdaderos ingredientes de una historia romántica.',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  ),
];

/// Filtra películas por categoría usando la lista recibida o la semilla local.
List<Pelicula> peliculasPorCategoria(
  String categoria, [
  List<Pelicula>? fuente,
]) {
  final lista = fuente ?? peliculasSemilla;
  return lista.where((p) => p.categoria == categoria).toList();
}
