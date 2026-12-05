import 'dart:async';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
  ));

  try {
    cameras = await availableCameras();
  } catch (_) {}

  runApp(const AstroSkyApp());
}

class AstroSkyApp extends StatelessWidget {
  const AstroSkyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AstroSky AR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF03060F),
        useMaterial3: true,
      ),
      home: const SkyViewScreen(),
    );
  }
}

enum CelestialKind { star, planet, deepSky }

class CelestialObject {
  final String id;
  final String name;
  final String constellation;
  final String type;
  final CelestialKind kind;
  final double raHours;
  final double decDeg;
  final double pmRaSecPerYr;
  final double pmDecArcsecPerYr;
  final double magnitude;
  final Color color;
  final String distance;
  final String description;
  final List<String> facts;

  const CelestialObject({
    required this.id,
    required this.name,
    required this.constellation,
    required this.type,
    required this.kind,
    required this.raHours,
    required this.decDeg,
    this.pmRaSecPerYr = 0.0,
    this.pmDecArcsecPerYr = 0.0,
    required this.magnitude,
    required this.color,
    required this.distance,
    required this.description,
    required this.facts,
  });
}

class ConstellationLine {
  final String constellation;
  final String fromId;
  final String toId;

  const ConstellationLine({
    required this.constellation,
    required this.fromId,
    required this.toId,
  });
}

const List<CelestialObject> skyCatalog = [
  // Планеты
  CelestialObject(
    id: 'mercury',
    name: 'Меркурий',
    constellation: 'Эклиптика',
    type: 'Планета земной группы',
    kind: CelestialKind.planet,
    raHours: 0,
    decDeg: 0,
    magnitude: -0.4,
    color: Color(0xFFC7C9D1),
    distance: '0.39–1.48 а.е.',
    description: 'Ближайшая к Солнцу планета, стремительно движущаяся по вытянутой орбите и видимая в сумерках недалеко от Солнца.',
    facts: [
      'Год на Меркурии длится 88 земных суток, а солнечные сутки — около 176 земных.',
      'Перепады температур достигают более 500 °C из-за отсутствия плотной атмосферы.',
      'Металлическое ядро занимает около 85% радиуса планеты.',
    ],
  ),
  CelestialObject(
    id: 'venus',
    name: 'Венера',
    constellation: 'Эклиптика',
    type: 'Планета земной группы',
    kind: CelestialKind.planet,
    raHours: 0,
    decDeg: 0,
    magnitude: -4.2,
    color: Color(0xFFFFE6A3),
    distance: '0.28–1.72 а.е.',
    description: 'Ярчайшая планета на ночном и сумеречном небе, сияющая сквозь плотные облака серной кислоты.',
    facts: [
      'Венера вращается вокруг своей оси в обратную сторону — Солнце там встаёт на западе.',
      'Давление у поверхности около 92 атмосфер, а средняя температура превышает 460 °C.',
      'Плотные облака отражают около 75% падающего солнечного света.',
    ],
  ),
  CelestialObject(
    id: 'mars',
    name: 'Марс',
    constellation: 'Эклиптика',
    type: 'Планета земной группы',
    kind: CelestialKind.planet,
    raHours: 0,
    decDeg: 0,
    magnitude: 0.5,
    color: Color(0xFFFF7A59),
    distance: '0.37–2.68 а.е.',
    description: 'Четвёртая планета от Солнца с характерным красноватым оттенком из-за оксида железа в грунте.',
    facts: [
      'На Марсе находится вулкан Олимп — высочайший известный в Солнечной системе (~21 км).',
      'Длительность марсианских суток (сол) составляет 24 ч 37 мин, а наклон оси близок к земному.',
      'У Марса два небольших спутника неправильной формы — Фобос и Деймос.',
    ],
  ),
  CelestialObject(
    id: 'jupiter',
    name: 'Юпитер',
    constellation: 'Эклиптика',
    type: 'Газовый гигант',
    kind: CelestialKind.planet,
    raHours: 0,
    decDeg: 0,
    magnitude: -2.4,
    color: Color(0xFFF3C892),
    distance: '3.95–6.46 а.е.',
    description: 'Крупнейшая планета Солнечной системы, масса которой более чем вдвое превышает массу всех остальных планет вместе взятых.',
    facts: [
      'Сутки на Юпитере длятся меньше 10 часов, из-за чего планета заметно сплюснута у полюсов.',
      'Большое Красное Пятно — гигантский устойчивый антициклон больше Земли.',
      'Четыре крупнейших спутника (Ио, Европа, Ганимед и Каллисто) открыл Галилео Галилей в 1610 году.',
    ],
  ),
  CelestialObject(
    id: 'saturn',
    name: 'Сатурн',
    constellation: 'Эклиптика',
    type: 'Газовый гигант',
    kind: CelestialKind.planet,
    raHours: 0,
    decDeg: 0,
    magnitude: 0.6,
    color: Color(0xFFE8D196),
    distance: '8.0–11.1 а.е.',
    description: 'Планета с широкой системой колец из льда и камня — один из самых впечатляющих объектов для наблюдений.',
    facts: [
      'Средняя плотность Сатурна ниже плотности воды (~0.69 г/см³).',
      'Кольца простираются на сотни тысяч километров при средней толщине в десятки метров.',
      'Крупнейший спутник Титан обладает плотной азотной атмосферой и озёрами жидких углеводородов.',
    ],
  ),
  CelestialObject(
    id: 'uranus',
    name: 'Уран',
    constellation: 'Эклиптика',
    type: 'Ледяной гигант',
    kind: CelestialKind.planet,
    raHours: 0,
    decDeg: 0,
    magnitude: 5.7,
    color: Color(0xFF9BE7F5),
    distance: '17.2–21.1 а.е.',
    description: 'Ледяной гигант с мягким бирюзовым оттенком, обусловленным метаном в верхних слоях атмосферы.',
    facts: [
      'Ось вращения Урана наклонена примерно на 98°, поэтому он будто «катится» по орбите на боку.',
      'Уран стал первой планетой, открытой в телескоп (Уильямом Гершелем в 1781 году).',
      'Вокруг планеты обращается система из 13 тонких и тёмных колец.',
    ],
  ),
  CelestialObject(
    id: 'neptune',
    name: 'Нептун',
    constellation: 'Эклиптика',
    type: 'Ледяной гигант',
    kind: CelestialKind.planet,
    raHours: 0,
    decDeg: 0,
    magnitude: 7.8,
    color: Color(0xFF5D8BFF),
    distance: '28.8–31.4 а.е.',
    description: 'Самая дальняя большая планета Солнечной системы, впервые вычисленная математически до прямого открытия.',
    facts: [
      'В атмосфере Нептуна дуют самые быстрые ветры в Солнечной системе — до 2 000 км/ч.',
      'Один оборот вокруг Солнца занимает около 165 земных лет.',
      'Крупнейший спутник Тритон движется по ретроградной орбите.',
    ],
  ),

  // Орион
  CelestialObject(
    id: 'betelgeuse',
    name: 'Бетельгейзе',
    constellation: 'Орион',
    type: 'Красный сверхгигант (α Ori)',
    kind: CelestialKind.star,
    raHours: 5.919529,
    decDeg: 7.407064,
    pmRaSecPerYr: 0.00176,
    pmDecArcsecPerYr: 0.0113,
    magnitude: 0.42,
    color: Color(0xFFFF8C5A),
    distance: '~548 св. лет',
    description: 'Яркий красный сверхгигант в плече Ориона и один из самых заметных звёздных ориентиров зимнего неба.',
    facts: [
      'Радиус Бетельгейзе в сотни раз больше солнечного.',
      'Её яркость медленно пульсирует из-за конвективных процессов и пылевых облаков.',
      'Находится на поздней стадии звёздной эволюции.',
    ],
  ),
  CelestialObject(
    id: 'rigel',
    name: 'Ригель',
    constellation: 'Орион',
    type: 'Голубой сверхгигант (β Ori)',
    kind: CelestialKind.star,
    raHours: 5.242298,
    decDeg: -8.201640,
    pmRaSecPerYr: 0.00012,
    pmDecArcsecPerYr: -0.0005,
    magnitude: 0.13,
    color: Color(0xFF9BC4FF),
    distance: '~863 св. года',
    description: 'Самая яркая звезда Ориона — мощный бело-голубой сверхгигант в «колене» фигуры.',
    facts: [
      'Светимость Ригеля примерно в 120 000 раз выше солнечной.',
      'Температура фотосферы около 12 000 K.',
      'Фактически представляет собой кратную звёздную систему.',
    ],
  ),
  CelestialObject(
    id: 'bellatrix',
    name: 'Беллатрикс',
    constellation: 'Орион',
    type: 'Гигант класса B (γ Ori)',
    kind: CelestialKind.star,
    raHours: 5.418850,
    decDeg: 6.349703,
    pmRaSecPerYr: -0.00081,
    pmDecArcsecPerYr: -0.0126,
    magnitude: 1.64,
    color: Color(0xFFB8D8FF),
    distance: '~245 св. лет',
    description: 'Горячая голубовато-белая звезда в верхнем правом плече Ориона.',
    facts: [
      'Название происходит от латинского слова, означающего «воительница».',
      'Температура поверхности превышает 21 000 K.',
      'Расположена заметно ближе к нам, чем большинство главных звёзд Ориона.',
    ],
  ),
  CelestialObject(
    id: 'alnilam',
    name: 'Альнилам',
    constellation: 'Орион',
    type: 'Голубой сверхгигант (ε Ori)',
    kind: CelestialKind.star,
    raHours: 5.603559,
    decDeg: -1.201918,
    pmRaSecPerYr: 0.00010,
    pmDecArcsecPerYr: -0.0006,
    magnitude: 1.69,
    color: Color(0xFFC4E0FF),
    distance: '~2 000 св. лет',
    description: 'Центральная звезда Пояса Ориона — чёткой линии из трёх звёзд в центре созвездия.',
    facts: [
      'Находится дальше других звёзд Пояса — около 2 000 световых лет.',
      'Интенсивный звёздный ветер уносит массу звезды в космос.',
      'Пояс Ориона помогает быстро находить Сириус и Альдебаран.',
    ],
  ),
  CelestialObject(
    id: 'saiph',
    name: 'Саиф',
    constellation: 'Орион',
    type: 'Голубой сверхгигант (κ Ori)',
    kind: CelestialKind.star,
    raHours: 5.795946,
    decDeg: -9.669605,
    pmRaSecPerYr: 0.00003,
    pmDecArcsecPerYr: -0.0009,
    magnitude: 2.07,
    color: Color(0xFFB3D4FF),
    distance: '~650 св. лет',
    description: 'Звезда в нижнем левом углу четырёхугольника Ориона.',
    facts: [
      'Значительную часть энергии излучает в ультрафиолетовом диапазоне.',
      'Название восходит к арабскому слову «меч».',
      'По светимости превосходит Солнце в десятки тысяч раз.',
    ],
  ),
  CelestialObject(
    id: 'm42',
    name: 'Туманность Ориона (M42)',
    constellation: 'Орион',
    type: 'Эмиссионная туманность',
    kind: CelestialKind.deepSky,
    raHours: 5.5881,
    decDeg: -5.3911,
    magnitude: 4.0,
    color: Color(0xFFE07BFF),
    distance: '~1 344 св. года',
    description: 'Ярчайшая область звездообразования вблизи Земли, видимая в Мече Ориона южнее Пояса.',
    facts: [
      'Внутри облаков газа и пыли формируются новые звёзды и планетные системы.',
      'В сердце туманности находится скопление молодых звёзд «Трапеция Ориона».',
      'Отлично просматривается в бинокль и телескоп и хорошо получается на астрофото.',
    ],
  ),

  // Большой Пёс
  CelestialObject(
    id: 'sirius',
    name: 'Сириус',
    constellation: 'Большой Пёс',
    type: 'Звезда + белый карлик (α CMa)',
    kind: CelestialKind.star,
    raHours: 6.752477,
    decDeg: -16.716116,
    pmRaSecPerYr: -0.0384,
    pmDecArcsecPerYr: -1.223,
    magnitude: -1.46,
    color: Color(0xFFAAD4FF),
    distance: '8.6 св. года',
    description: 'Самая яркая звезда ночного неба, выделяющаяся пронзительным бело-голубым блеском.',
    facts: [
      'Одна из ближайших к Земле звёздных систем — около 8.6 светового года.',
      'Имеет плотного компаньона — белый карлик Сириус B.',
      'Обладает заметным собственным движением по небесной сфере.',
    ],
  ),
  CelestialObject(
    id: 'mirzam',
    name: 'Мирцам',
    constellation: 'Большой Пёс',
    type: 'Гигант класса B (β CMa)',
    kind: CelestialKind.star,
    raHours: 6.378325,
    decDeg: -17.955919,
    pmRaSecPerYr: -0.0002,
    pmDecArcsecPerYr: -0.0032,
    magnitude: 1.98,
    color: Color(0xFFBFD9FF),
    distance: '~490 св. лет',
    description: 'Яркая звезда в передней части созвездия Большого Пса.',
    facts: [
      'Относится к пульсирующим переменным звёздам.',
      'Светимость превышает солнечную более чем в 30 000 раз.',
      'Расположена западнее Сириуса.',
    ],
  ),
  CelestialObject(
    id: 'wezen',
    name: 'Уэдзен',
    constellation: 'Большой Пёс',
    type: 'Сверхгигант (δ CMa)',
    kind: CelestialKind.star,
    raHours: 7.139856,
    decDeg: -26.393200,
    pmRaSecPerYr: -0.0001,
    pmDecArcsecPerYr: 0.0028,
    magnitude: 1.83,
    color: Color(0xFFFFE7B0),
    distance: '~1 600 св. лет',
    description: 'Жёлто-белый сверхгигант в южной части Большого Пса.',
    facts: [
      'Радиус звезды примерно в 200 раз больше солнечного.',
      'Остаётся яркой даже на расстоянии около 1 600 световых лет.',
      'Название в переводе с арабского означает «вес».',
    ],
  ),

  // Телец
  CelestialObject(
    id: 'aldebaran',
    name: 'Альдебаран',
    constellation: 'Телец',
    type: 'Оранжевый гигант (α Tau)',
    kind: CelestialKind.star,
    raHours: 4.598680,
    decDeg: 16.509302,
    pmRaSecPerYr: 0.00425,
    pmDecArcsecPerYr: -0.189,
    magnitude: 0.85,
    color: Color(0xFFFFA559),
    distance: '~65 св. лет',
    description: 'Яркий оранжевый гигант, обозначающий «глаз» Тельца.',
    facts: [
      'Находится примерно вдвое ближе к Земле, чем звёздное скопление Гиады, на фоне которого выглядит.',
      'Контрастирует тёплым оранжевым светом на фоне голубоватых звёзд.',
      'Диаметр примерно в 44 раза больше солнечного.',
    ],
  ),
  CelestialObject(
    id: 'elnath',
    name: 'Эльнат',
    constellation: 'Телец',
    type: 'Гигант класса B (β Tau)',
    kind: CelestialKind.star,
    raHours: 5.438202,
    decDeg: 28.607452,
    pmRaSecPerYr: 0.00116,
    pmDecArcsecPerYr: -0.174,
    magnitude: 1.65,
    color: Color(0xFFC2DCFF),
    distance: '~134 св. года',
    description: 'Яркая звезда на кончике северного рога Тельца.',
    facts: [
      'Название происходит от арабского выражения со значением «бодающий».',
      'По светимости примерно в 700 раз ярче Солнца.',
      'Находится недалеко от направления антицентра Галактики.',
    ],
  ),
  CelestialObject(
    id: 'm45',
    name: 'Плеяды (M45)',
    constellation: 'Телец',
    type: 'Рассеянное скопление',
    kind: CelestialKind.deepSky,
    raHours: 3.7900,
    decDeg: 24.1167,
    magnitude: 1.6,
    color: Color(0xFF7CB8FF),
    distance: '~444 св. года',
    description: 'Знаменитое скопление молодых голубых звёзд («Семь Сестёр») в созвездии Тельца.',
    facts: [
      'Возраст звёзд скопления — около 100 млн лет.',
      'Окружены нежными голубыми отражательными туманностями.',
      'Отлично видны невооружённым глазом и в бинокль.',
    ],
  ),

  // Лира, Лебедь, Орёл
  CelestialObject(
    id: 'vega',
    name: 'Вега',
    constellation: 'Лира',
    type: 'Бело-голубая звезда (α Lyr)',
    kind: CelestialKind.star,
    raHours: 18.615649,
    decDeg: 38.783689,
    pmRaSecPerYr: 0.0167,
    pmDecArcsecPerYr: 0.286,
    magnitude: 0.03,
    color: Color(0xFFBCE0FF),
    distance: '~25 св. лет',
    description: 'Одна из ярчайших звёзд северного неба и вершина Летне-осеннего треугольника.',
    facts: [
      'Быстро вращается вокруг своей оси и слегка сплюснута у полюсов.',
      'Вокруг Веги выявлен пылевой диск.',
      'Из-за прецессии земной оси около 12 000 лет назад была ближайшей к северному полюсу мира.',
    ],
  ),
  CelestialObject(
    id: 'sheliak',
    name: 'Шелиак',
    constellation: 'Лира',
    type: 'Затменная двойная (β Lyr)',
    kind: CelestialKind.star,
    raHours: 18.834603,
    decDeg: 33.362668,
    pmRaSecPerYr: 0.0001,
    pmDecArcsecPerYr: -0.0035,
    magnitude: 3.52,
    color: Color(0xFFC7E0FF),
    distance: '~960 св. лет',
    description: 'Знаменитая затменная двойная звезда в созвездии Лиры.',
    facts: [
      'Компоненты расположены настолько близко, что обмениваются веществом.',
      'Период изменения блеска составляет около 12.9 суток.',
      'Является прототипом целого класса тесных двойных систем.',
    ],
  ),
  CelestialObject(
    id: 'deneb',
    name: 'Денеб',
    constellation: 'Лебедь',
    type: 'Белый сверхгигант (α Cyg)',
    kind: CelestialKind.star,
    raHours: 20.690532,
    decDeg: 45.280339,
    pmRaSecPerYr: 0.00014,
    pmDecArcsecPerYr: 0.0011,
    magnitude: 1.25,
    color: Color(0xFFD6E9FF),
    distance: '~2 615 св. лет',
    description: 'Ярчайшая звезда созвездия Лебедя, отмечающая его хвост и вершину «Северного Креста».',
    facts: [
      'Один из самых мощных по светимости сверхгигантов, видимых невооружённым глазом.',
      'Находится на расстоянии более 2 500 световых лет.',
      'Название в переводе с арабского означает «хвост».',
    ],
  ),
  CelestialObject(
    id: 'albireo',
    name: 'Альбирео',
    constellation: 'Лебедь',
    type: 'Двойная звезда (β Cyg)',
    kind: CelestialKind.star,
    raHours: 19.512217,
    decDeg: 27.959681,
    pmRaSecPerYr: -0.0001,
    pmDecArcsecPerYr: -0.0068,
    magnitude: 3.05,
    color: Color(0xFFFFD27D),
    distance: '~430 св. лет',
    description: 'Красивая контрастная двойная звезда в «клюве» Лебедя.',
    facts: [
      'В оптический прибор видна как пара золотистой и голубой звёзд.',
      'Один из самых популярных объектов для визуальных наблюдений.',
      'Расположена в средней части фигуры Лебедя.',
    ],
  ),
  CelestialObject(
    id: 'altair',
    name: 'Альтаир',
    constellation: 'Орёл',
    type: 'Звезда главной последовательности (α Aql)',
    kind: CelestialKind.star,
    raHours: 19.846388,
    decDeg: 8.868321,
    pmRaSecPerYr: 0.0358,
    pmDecArcsecPerYr: 0.385,
    magnitude: 0.76,
    color: Color(0xFFE8F1FF),
    distance: '16.7 св. года',
    description: 'Яркая звезда созвездия Орла и третья вершина Летне-осеннего треугольника.',
    facts: [
      'Делает полный оборот вокруг оси примерно за 9–10 часов.',
      'Заметно сплюснута у полюсов из-за быстрого вращения.',
      'Одна из ближайших к нам ярких звёзд (~16.7 светового года).',
    ],
  ),

  // Андромеда и Малая Медведица
  CelestialObject(
    id: 'm31',
    name: 'Галактика Андромеды (M31)',
    constellation: 'Андромеда',
    type: 'Спиральная галактика',
    kind: CelestialKind.deepSky,
    raHours: 0.712306,
    decDeg: 41.268750,
    magnitude: 3.44,
    color: Color(0xFFFFE6B8),
    distance: '~2.54 млн св. лет',
    description: 'Крупнейшая спиральная галактика Местной группы — ближайшая к Млечному Пути большая галактика.',
    facts: [
      'Содержит около триллиона звёзд.',
      'Свет от неё идёт к Земле примерно 2.5 миллиона лет.',
      'На тёмном небе имеет большие угловые размеры.',
    ],
  ),
  CelestialObject(
    id: 'alpheratz',
    name: 'Альферац',
    constellation: 'Андромеда',
    type: 'Двойная звезда (α And)',
    kind: CelestialKind.star,
    raHours: 0.139791,
    decDeg: 29.090432,
    pmRaSecPerYr: 0.0092,
    pmDecArcsecPerYr: -0.163,
    magnitude: 2.07,
    color: Color(0xFFC2DCFF),
    distance: '~97 св. лет',
    description: 'Ярчайшая звезда Андромеды, связанная с астеризмом Большого Квадрата Пегаса.',
    facts: [
      'Исторически входила и в созвездие Пегаса.',
      'Представляет собой двойную звёздную систему.',
      'Удобный ориентир для поиска созвездия Андромеды.',
    ],
  ),
  CelestialObject(
    id: 'mirach',
    name: 'Мирах',
    constellation: 'Андромеда',
    type: 'Красный гигант (β And)',
    kind: CelestialKind.star,
    raHours: 1.162165,
    decDeg: 35.620558,
    pmRaSecPerYr: 0.0144,
    pmDecArcsecPerYr: -0.114,
    magnitude: 2.06,
    color: Color(0xFFFF9B6A),
    distance: '~199 св. лет',
    description: 'Заметный красный гигант в созвездии Андромеды — отличный ориентир к галактике M31.',
    facts: [
      'Помогает быстро выйти на галактику Андромеды.',
      'Радиус звезды около 100 солнечных.',
      'Светимость почти в 2 000 раз выше солнечной.',
    ],
  ),
  CelestialObject(
    id: 'polaris',
    name: 'Полярная звезда',
    constellation: 'Малая Медведица',
    type: 'Тройная система / цефеида (α UMi)',
    kind: CelestialKind.star,
    raHours: 2.530301,
    decDeg: 89.264109,
    pmRaSecPerYr: 0.0445,
    pmDecArcsecPerYr: -0.015,
    magnitude: 1.98,
    color: Color(0xFFFFF4D2),
    distance: '~433 св. года',
    description: 'Главный навигационный ориентир Северного полушария вблизи Северного полюса мира.',
    facts: [
      'Высота Полярной звезды над горизонтом близка к широте наблюдателя.',
      'Является тройной звёздной системой с переменной цефеидой.',
      'Почти не меняет азимут при суточном вращении неба.',
    ],
  ),

  // Большая Медведица
  CelestialObject(
    id: 'dubhe',
    name: 'Дубхе',
    constellation: 'Большая Медведица',
    type: 'Красный гигант (α UMa)',
    kind: CelestialKind.star,
    raHours: 11.062127,
    decDeg: 61.751033,
    pmRaSecPerYr: -0.0117,
    pmDecArcsecPerYr: -0.087,
    magnitude: 1.79,
    color: Color(0xFFFFB26B),
    distance: '~123 св. года',
    description: 'Одна из двух «указательных» звёзд ковша Большой Медведицы.',
    facts: [
      'Вместе с Мераком указывает направление на Полярную звезду.',
      'Является двойной системой.',
      'Название происходит от арабского слова «медведь».',
    ],
  ),
  CelestialObject(
    id: 'merak',
    name: 'Мерак',
    constellation: 'Большая Медведица',
    type: 'Белая звезда (β UMa)',
    kind: CelestialKind.star,
    raHours: 11.030663,
    decDeg: 56.382424,
    pmRaSecPerYr: 0.0098,
    pmDecArcsecPerYr: 0.034,
    magnitude: 2.37,
    color: Color(0xFFDCEBFF),
    distance: '~79 св. лет',
    description: 'Вторая «указательная» звезда в передней части ковша Большой Медведицы.',
    facts: [
      'Входит в движущуюся группу звёзд Большой Медведицы.',
      'Температура поверхности около 9 000 K.',
      'Расположена ближе к Земле, чем Дубхе.',
    ],
  ),
  CelestialObject(
    id: 'phecda',
    name: 'Фекда',
    constellation: 'Большая Медведица',
    type: 'Звезда главной последовательности (γ UMa)',
    kind: CelestialKind.star,
    raHours: 11.897236,
    decDeg: 53.694760,
    pmRaSecPerYr: 0.0108,
    pmDecArcsecPerYr: 0.012,
    magnitude: 2.44,
    color: Color(0xFFD6E9FF),
    distance: '~83 св. года',
    description: 'Нижняя внутренняя звезда ковша Большой Медведицы.',
    facts: [
      'Принадлежит к движущейся группе звёзд Большой Медведицы.',
      'Светимость около 65 солнечных.',
      'Название связано с арабским словом «бедро».',
    ],
  ),
  CelestialObject(
    id: 'megrez',
    name: 'Мегрец',
    constellation: 'Большая Медведица',
    type: 'Звезда класса A (δ UMa)',
    kind: CelestialKind.star,
    raHours: 12.257022,
    decDeg: 57.032619,
    pmRaSecPerYr: 0.0112,
    pmDecArcsecPerYr: 0.008,
    magnitude: 3.31,
    color: Color(0xFFE4F0FF),
    distance: '~58 св. лет',
    description: 'Самая тусклая из семи главных звёзд ковша Большой Медведицы.',
    facts: [
      'Находится в месте соединения ковша и «ручки».',
      'Ближе к Земле, чем большинство соседей по ковшу.',
      'Название восходит к арабскому обозначению основания хвоста.',
    ],
  ),
  CelestialObject(
    id: 'alioth',
    name: 'Алиот',
    constellation: 'Большая Медведица',
    type: 'Пекулярная звезда (ε UMa)',
    kind: CelestialKind.star,
    raHours: 12.900376,
    decDeg: 55.959823,
    pmRaSecPerYr: 0.0114,
    pmDecArcsecPerYr: -0.009,
    magnitude: 1.77,
    color: Color(0xFFCDE3FF),
    distance: '~82 св. года',
    description: 'Самая яркая звезда в созвездии Большой Медведицы.',
    facts: [
      'Обладает сильным магнитным полем.',
      'Блеск слегка меняется с периодом около 5.1 суток.',
      'Первая звезда в «ручке» ковша от самого ковша.',
    ],
  ),
  CelestialObject(
    id: 'mizar',
    name: 'Мицар',
    constellation: 'Большая Медведица',
    type: 'Кратная звёздная система (ζ UMa)',
    kind: CelestialKind.star,
    raHours: 13.398731,
    decDeg: 54.925362,
    pmRaSecPerYr: 0.0124,
    pmDecArcsecPerYr: -0.022,
    magnitude: 2.27,
    color: Color(0xFFD5E8FF),
    distance: '~83 св. года',
    description: 'Известная звезда в «ручке» ковша Большой Медведицы рядом с Алькором.',
    facts: [
      'Вместе с Алькором служит классическим тестом зрения.',
      'Исторически одна из первых открытых двойных звёзд в телескоп.',
      'Фактически состоит из нескольких гравитационно связанных звёзд.',
    ],
  ),
  CelestialObject(
    id: 'alkaid',
    name: 'Алькаид',
    constellation: 'Большая Медведица',
    type: 'Звезда класса B (η UMa)',
    kind: CelestialKind.star,
    raHours: 13.792323,
    decDeg: 49.313267,
    pmRaSecPerYr: -0.0119,
    pmDecArcsecPerYr: -0.015,
    magnitude: 1.86,
    color: Color(0xFFB3D5FF),
    distance: '~104 св. года',
    description: 'Крайняя звезда на кончике «ручки» ковша Большой Медведицы.',
    facts: [
      'Более горячая и молодая, чем звёзды ядра Большой Медведицы.',
      'Помогает находить дугу к яркому Арктуру.',
      'Расположена примерно в 104 световых годах от нас.',
    ],
  ),

  // Кассиопея
  CelestialObject(
    id: 'schedar',
    name: 'Шедар',
    constellation: 'Кассиопея',
    type: 'Оранжевый гигант (α Cas)',
    kind: CelestialKind.star,
    raHours: 0.675135,
    decDeg: 56.537331,
    pmRaSecPerYr: 0.0048,
    pmDecArcsecPerYr: -0.032,
    magnitude: 2.24,
    color: Color(0xFFFFB469),
    distance: '~228 св. лет',
    description: 'Один из главных узлов характерного зигзага «W» в созвездии Кассиопеи.',
    facts: [
      'Радиус оранжевого гиганта около 40 солнечных.',
      'В северных широтах Кассиопея видна круглый год.',
      'Легко помогает ориентироваться в северной части неба.',
    ],
  ),
  CelestialObject(
    id: 'caph',
    name: 'Каф',
    constellation: 'Кассиопея',
    type: 'Звезда класса F (β Cas)',
    kind: CelestialKind.star,
    raHours: 0.152463,
    decDeg: 59.149780,
    pmRaSecPerYr: 0.0452,
    pmDecArcsecPerYr: -0.181,
    magnitude: 2.28,
    color: Color(0xFFFFF0CF),
    distance: '~55 св. лет',
    description: 'Крайняя западная звезда «W» Кассиопеи.',
    facts: [
      'Относится к пульсирующим переменным звёздам.',
      'Быстро вращается вокруг оси.',
      'Находится ближе к Земле, чем большинство звёзд созвездия.',
    ],
  ),
  CelestialObject(
    id: 'gamma_cas',
    name: 'Гамма Кассиопеи',
    constellation: 'Кассиопея',
    type: 'Переменная Be-звезда (γ Cas)',
    kind: CelestialKind.star,
    raHours: 0.945137,
    decDeg: 60.716740,
    pmRaSecPerYr: 0.0024,
    pmDecArcsecPerYr: -0.004,
    magnitude: 2.15,
    color: Color(0xFFB5D6FF),
    distance: '~550 св. лет',
    description: 'Центральная вершина «W» Кассиопеи с переменным блеском.',
    facts: [
      'Окружена газовым диском, порождающим эмиссионные линии.',
      'В прошлом её яркость заметно менялась.',
      'Является источником рентгеновского излучения.',
    ],
  ),
  CelestialObject(
    id: 'ruchbah',
    name: 'Рукбах',
    constellation: 'Кассиопея',
    type: 'Затменная двойная (δ Cas)',
    kind: CelestialKind.star,
    raHours: 1.430502,
    decDeg: 60.235281,
    pmRaSecPerYr: 0.0295,
    pmDecArcsecPerYr: -0.109,
    magnitude: 2.68,
    color: Color(0xFFDCEBFF),
    distance: '~99 св. лет',
    description: 'Яркая звезда в восточной части фигуры Кассиопеи.',
    facts: [
      'Представляет собой затменную двойную систему.',
      'Название восходит к арабскому слову «колено».',
      'Видна на фоне полосы Млечного Пути.',
    ],
  ),
  CelestialObject(
    id: 'segin',
    name: 'Сегин',
    constellation: 'Кассиопея',
    type: 'Гигант класса B (ε Cas)',
    kind: CelestialKind.star,
    raHours: 1.906169,
    decDeg: 63.670116,
    pmRaSecPerYr: 0.0038,
    pmDecArcsecPerYr: -0.017,
    magnitude: 3.35,
    color: Color(0xFFC2DCFF),
    distance: '~410 св. лет',
    description: 'Крайняя восточная звезда зигзага Кассиопеи.',
    facts: [
      'Светимость превосходит солнечную более чем в 2 000 раз.',
      'Температура поверхности около 15 000 K.',
      'Замыкает фигуру Кассиопеи.',
    ],
  ),
];

const List<ConstellationLine> constellationLines = [
  // Орион
  ConstellationLine(constellation: 'Орион', fromId: 'betelgeuse', toId: 'bellatrix'),
  ConstellationLine(constellation: 'Орион', fromId: 'betelgeuse', toId: 'alnilam'),
  ConstellationLine(constellation: 'Орион', fromId: 'bellatrix', toId: 'alnilam'),
  ConstellationLine(constellation: 'Орион', fromId: 'alnilam', toId: 'rigel'),
  ConstellationLine(constellation: 'Орион', fromId: 'alnilam', toId: 'saiph'),
  ConstellationLine(constellation: 'Орион', fromId: 'rigel', toId: 'saiph'),
  // Большой Пёс
  ConstellationLine(constellation: 'Большой Пёс', fromId: 'sirius', toId: 'mirzam'),
  ConstellationLine(constellation: 'Большой Пёс', fromId: 'sirius', toId: 'wezen'),
  // Телец
  ConstellationLine(constellation: 'Телец', fromId: 'aldebaran', toId: 'elnath'),
  ConstellationLine(constellation: 'Телец', fromId: 'aldebaran', toId: 'm45'),
  // Лира
  ConstellationLine(constellation: 'Лира', fromId: 'vega', toId: 'sheliak'),
  // Лебедь
  ConstellationLine(constellation: 'Лебедь', fromId: 'deneb', toId: 'albireo'),
  // Андромеда
  ConstellationLine(constellation: 'Андромеда', fromId: 'alpheratz', toId: 'mirach'),
  ConstellationLine(constellation: 'Андромеда', fromId: 'mirach', toId: 'm31'),
  // Большая Медведица
  ConstellationLine(constellation: 'Большая Медведица', fromId: 'dubhe', toId: 'merak'),
  ConstellationLine(constellation: 'Большая Медведица', fromId: 'merak', toId: 'phecda'),
  ConstellationLine(constellation: 'Большая Медведица', fromId: 'phecda', toId: 'megrez'),
  ConstellationLine(constellation: 'Большая Медведица', fromId: 'megrez', toId: 'dubhe'),
  ConstellationLine(constellation: 'Большая Медведица', fromId: 'megrez', toId: 'alioth'),
  ConstellationLine(constellation: 'Большая Медведица', fromId: 'alioth', toId: 'mizar'),
  ConstellationLine(constellation: 'Большая Медведица', fromId: 'mizar', toId: 'alkaid'),
  // Кассиопея
  ConstellationLine(constellation: 'Кассиопея', fromId: 'caph', toId: 'schedar'),
  ConstellationLine(constellation: 'Кассиопея', fromId: 'schedar', toId: 'gamma_cas'),
  ConstellationLine(constellation: 'Кассиопея', fromId: 'gamma_cas', toId: 'ruchbah'),
  ConstellationLine(constellation: 'Кассиопея', fromId: 'ruchbah', toId: 'segin'),
];

class _Vec3 {
  final double x;
  final double y;
  final double z;

  const _Vec3(this.x, this.y, this.z);

  double dot(_Vec3 o) => x * o.x + y * o.y + z * o.z;

  _Vec3 cross(_Vec3 o) => _Vec3(
        y * o.z - z * o.y,
        z * o.x - x * o.z,
        x * o.y - y * o.x,
      );

  double get length => math.sqrt(x * x + y * y + z * z);

  _Vec3 normalized() {
    final len = length;
    if (len < 1e-12) return const _Vec3(0, 0, 1);
    return _Vec3(x / len, y / len, z / len);
  }
}

class _Quat {
  final double w, x, y, z;
  const _Quat(this.w, this.x, this.y, this.z);

  static const _Quat identity = _Quat(1, 0, 0, 0);

  factory _Quat.fromAxisAngle(_Vec3 axis, double angleRad) {
    final n = axis.normalized();
    final half = angleRad * 0.5;
    final s = math.sin(half);
    return _Quat(math.cos(half), n.x * s, n.y * s, n.z * s).normalized();
  }

  factory _Quat.fromAzPitch(double azDeg, double pitchDeg) {
    final yaw = -azDeg * math.pi / 180.0;
    final pitch = pitchDeg * math.pi / 180.0;
    final qYaw = _Quat.fromAxisAngle(const _Vec3(0, 1, 0), yaw);
    final qPitch = _Quat.fromAxisAngle(const _Vec3(1, 0, 0), pitch);
    return qYaw.multiply(qPitch).normalized();
  }

  _Quat multiply(_Quat o) {
    return _Quat(
      w * o.w - x * o.x - y * o.y - z * o.z,
      w * o.x + x * o.w + y * o.z - z * o.y,
      w * o.y - x * o.z + y * o.w + z * o.x,
      w * o.z + x * o.y - y * o.x + z * o.w,
    );
  }

  _Quat conjugate() => _Quat(w, -x, -y, -z);

  double get norm => math.sqrt(w * w + x * x + y * y + z * z);

  _Quat normalized() {
    final n = norm;
    if (n < 1e-12) return identity;
    return _Quat(w / n, x / n, y / n, z / n);
  }

  _Vec3 rotateVec(_Vec3 v) {
    final qv = _Quat(0, v.x, v.y, v.z);
    final res = multiply(qv).multiply(conjugate());
    return _Vec3(res.x, res.y, res.z);
  }

  static _Quat slerp(_Quat a, _Quat b, double t) {
    final qa = a.normalized();
    var qb = b.normalized();
    double dot = qa.w * qb.w + qa.x * qb.x + qa.y * qb.y + qa.z * qb.z;
    if (dot < 0) {
      qb = _Quat(-qb.w, -qb.x, -qb.y, -qb.z);
      dot = -dot;
    }
    if (dot > 0.9995) {
      return _Quat(
        qa.w + t * (qb.w - qa.w),
        qa.x + t * (qb.x - qa.x),
        qa.y + t * (qb.y - qa.y),
        qa.z + t * (qb.z - qa.z),
      ).normalized();
    }
    final theta0 = math.acos(dot.clamp(-1.0, 1.0));
    final sin0 = math.sin(theta0);
    final s0 = math.sin((1.0 - t) * theta0) / sin0;
    final s1 = math.sin(t * theta0) / sin0;
    return _Quat(
      qa.w * s0 + qb.w * s1,
      qa.x * s0 + qb.x * s1,
      qa.y * s0 + qb.y * s1,
      qa.z * s0 + qb.z * s1,
    ).normalized();
  }

  (double azDeg, double pitchDeg) toAzPitch() {
    final fwd = rotateVec(const _Vec3(0, 0, 1)).normalized();
    final pitchDeg = (math.asin(fwd.y.clamp(-1.0, 1.0)) * 180.0 / math.pi).clamp(-89.0, 89.0);
    double azDeg = math.atan2(fwd.x, fwd.z) * 180.0 / math.pi;
    if (azDeg < 0) azDeg += 360.0;
    return (azDeg, pitchDeg);
  }
}

class _ProjectedItem {
  final CelestialObject object;
  final Offset screenPos;
  final double azimuth;
  final double altitude;
  final double distToReticle;

  _ProjectedItem({
    required this.object,
    required this.screenPos,
    required this.azimuth,
    required this.altitude,
    required this.distToReticle,
  });
}

class SkyViewScreen extends StatefulWidget {
  const SkyViewScreen({super.key});

  @override
  State<SkyViewScreen> createState() => _SkyViewScreenState();
}

class _SkyViewScreenState extends State<SkyViewScreen> {
  CameraController? _cameraController;
  bool _arEnabled = false;
  bool _nightMode = false;
  bool _showGrid = true;
  bool _alwaysShowConstellations = false;
  bool _sensorFusionEnabled = true;

  // Управление течением времени: множитель скорости (0 = пауза, 1 = реал-тайм, 600 = 10 мин/сек, 3600 = 1 час/сек)
  double _timeScale = 1.0;
  DateTime _simTimeUtc = DateTime.now().toUtc();
  DateTime _lastWallTick = DateTime.now();

  // Координаты наблюдателя
  double _latitude = 42.98;
  double _longitude = 47.50;

  // Ориентация и зум
  _Quat _viewQuat = _Quat.fromAzPitch(180.0, 35.0);
  double _azimuth = 180.0;
  double _pitch = 35.0;
  double _fov = 60.0;

  // Сглаженные датчики
  _Vec3 _accelFilt = const _Vec3(0, 9.81, 0);
  _Vec3 _magnetFilt = const _Vec3(0, 0, 0);
  _Vec3 _gyroFilt = const _Vec3(0, 0, 0);
  DateTime? _lastGyroTs;

  StreamSubscription? _accelSub;
  StreamSubscription? _magnetSub;
  StreamSubscription? _gyroSub;
  Timer? _renderTimer;

  CelestialObject? _selectedObject;
  late final List<_BgStar> _bgStars;

  @override
  void initState() {
    super.initState();
    _bgStars = _generateBgStars(460);
    _initSensorsAndLocation();
  }

  List<_BgStar> _generateBgStars(int count) {
    final rng = math.Random(2026);
    return List.generate(count, (_) {
      return _BgStar(
        raHours: rng.nextDouble() * 24.0,
        decDeg: math.asin(2 * rng.nextDouble() - 1) * 180.0 / math.pi,
        size: rng.nextDouble() * 1.35 + 0.4,
        opacity: rng.nextDouble() * 0.55 + 0.18,
      );
    });
  }

  Future<void> _initSensorsAndLocation() async {
    await [
      Permission.camera,
      Permission.locationWhenInUse,
    ].request();

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (mounted) {
        setState(() {
          _latitude = pos.latitude;
          _longitude = pos.longitude;
        });
      }
    } catch (_) {}

    if (cameras.isNotEmpty) {
      final ctrl = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      try {
        await ctrl.initialize();
        if (mounted) {
          setState(() => _cameraController = ctrl);
        }
      } catch (_) {}
    }

    const double accelAlpha = 0.08;
    const double magAlpha = 0.06;
    const double gyroAlpha = 0.45;

    _accelSub = accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((e) {
      _accelFilt = _Vec3(
        _accelFilt.x + accelAlpha * (e.x - _accelFilt.x),
        _accelFilt.y + accelAlpha * (e.y - _accelFilt.y),
        _accelFilt.z + accelAlpha * (e.z - _accelFilt.z),
      );
      if (_sensorFusionEnabled) {
        _fuseAccelMagnet();
      }
    });

    _magnetSub = magnetometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((e) {
      _magnetFilt = _Vec3(
        _magnetFilt.x + magAlpha * (e.x - _magnetFilt.x),
        _magnetFilt.y + magAlpha * (e.y - _magnetFilt.y),
        _magnetFilt.z + magAlpha * (e.z - _magnetFilt.z),
      );
    });

    _gyroSub = gyroscopeEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((e) {
      final now = DateTime.now();
      final dt = _lastGyroTs == null
          ? 0.016
          : (now.difference(_lastGyroTs!).inMicroseconds / 1e6).clamp(0.001, 0.06);
      _lastGyroTs = now;

      _gyroFilt = _Vec3(
        _gyroFilt.x + gyroAlpha * (e.x - _gyroFilt.x),
        _gyroFilt.y + gyroAlpha * (e.y - _gyroFilt.y),
        _gyroFilt.z + gyroAlpha * (e.z - _gyroFilt.z),
      );

      if (!_sensorFusionEnabled) return;

      final gx = _gyroFilt.x.abs() < 0.008 ? 0.0 : _gyroFilt.x;
      final gz = _gyroFilt.z.abs() < 0.008 ? 0.0 : _gyroFilt.z;

      final qDeltaYaw = _Quat.fromAxisAngle(const _Vec3(0, 1, 0), gz * dt);
      final qDeltaPitch = _Quat.fromAxisAngle(const _Vec3(1, 0, 0), gx * dt);
      _viewQuat = qDeltaYaw.multiply(_viewQuat).multiply(qDeltaPitch).normalized();

      final (az, p) = _viewQuat.toAzPitch();
      _azimuth = az;
      _pitch = p;
    });

    _renderTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      final now = DateTime.now();
      final wallDtSec =
          (now.difference(_lastWallTick).inMicroseconds / 1e6).clamp(0.0, 0.25);
      _lastWallTick = now;

      if (_timeScale != 0.0) {
        final simDeltaMs = (wallDtSec * _timeScale * 1000.0).round();
        _simTimeUtc = _simTimeUtc.add(Duration(milliseconds: simDeltaMs));
      }

      if (mounted) setState(() {});
    });
  }

  void _cycleTimeScale() {
    setState(() {
      if (_timeScale == 1.0) {
        _timeScale = 600.0; // 10 минут за реальную секунду
      } else if (_timeScale == 600.0) {
        _timeScale = 3600.0; // 1 час за реальную секунду
      } else if (_timeScale == 3600.0) {
        _timeScale = 0.0; // Пауза
      } else {
        _timeScale = 1.0; // Реальное время
        _simTimeUtc = DateTime.now().toUtc();
      }
    });
  }

  String _timeScaleLabel() {
    if (_timeScale == 0.0) return 'ПАУЗА';
    if (_timeScale == 1.0) return '1×';
    if (_timeScale == 600.0) return '10м/с';
    if (_timeScale == 3600.0) return '1ч/с';
    return '${_timeScale.toStringAsFixed(0)}×';
  }

  void _fuseAccelMagnet() {
    final gLen = _accelFilt.length;
    if (gLen < 0.2) return;
    final gx = _accelFilt.x / gLen;
    final gy = _accelFilt.y / gLen;
    final gz = _accelFilt.z / gLen;

    final targetPitch = (math.asin((-gz).clamp(-1.0, 1.0)) * 180.0 / math.pi)
        .clamp(-89.0, 89.0);

    double targetAz = _azimuth;
    final mLen = _magnetFilt.length;
    if (mLen > 1.0) {
      final east = _Vec3(
        _magnetFilt.y * gz - _magnetFilt.z * gy,
        _magnetFilt.z * gx - _magnetFilt.x * gz,
        _magnetFilt.x * gy - _magnetFilt.y * gx,
      );
      if (east.length > 1e-4) {
        final e = east.normalized();
        final north = _Vec3(
          gy * e.z - gz * e.y,
          gz * e.x - gx * e.z,
          gx * e.y - gy * e.x,
        ).normalized();

        final camNorth = -north.z;
        final camEast = -e.z;
        double azDeg = math.atan2(camEast, camNorth) * 180.0 / math.pi;
        if (azDeg < 0) azDeg += 360.0;
        targetAz = azDeg;
      }
    }

    final targetQuat = _Quat.fromAzPitch(targetAz, targetPitch);
    _viewQuat = _Quat.slerp(_viewQuat, targetQuat, 0.055);
    final (az, p) = _viewQuat.toAzPitch();
    _azimuth = az;
    _pitch = p;
  }

  double _julianDayUtc(DateTime utc) {
    return utc.millisecondsSinceEpoch / 86400000.0 + 2440587.5;
  }

  (double raHours, double decDeg) _currentEquatorialCoords(
    CelestialObject obj,
    DateTime simUtc,
  ) {
    final jd = _julianDayUtc(simUtc);
    final d = jd - 2451545.0;
    final tCenturies = d / 36525.0;

    if (obj.kind != CelestialKind.planet) {
      final yearsFromJ2000 = d / 365.25;
      final ra = (obj.raHours + (obj.pmRaSecPerYr * yearsFromJ2000) / 3600.0) % 24.0;
      final dec = (obj.decDeg + (obj.pmDecArcsecPerYr * yearsFromJ2000) / 3600.0)
          .clamp(-90.0, 90.0);
      return (ra < 0 ? ra + 24.0 : ra, dec);
    }

    double rad(double deg) => deg * math.pi / 180.0;
    double deg(double r) => r * 180.0 / math.pi;
    double norm360(double a) {
      final res = a % 360.0;
      return res < 0 ? res + 360.0 : res;
    }

    double a = 1.0, e = 0.0, iDeg = 0.0, omDeg = 0.0, wDeg = 0.0, mDeg = 0.0;
    switch (obj.id) {
      case 'mercury':
        a = 0.387098;
        e = 0.205635 + 0.000020 * tCenturies;
        iDeg = 7.0049 - 0.0059 * tCenturies;
        omDeg = 48.3313 - 0.1253 * tCenturies;
        wDeg = 77.4561 + 0.1588 * tCenturies;
        mDeg = norm360(174.7948 + 4.09233445 * d);
        break;
      case 'venus':
        a = 0.723330;
        e = 0.006773 - 0.000048 * tCenturies;
        iDeg = 3.3946 - 0.0008 * tCenturies;
        omDeg = 76.6799 - 0.2780 * tCenturies;
        wDeg = 131.5637 + 0.0048 * tCenturies;
        mDeg = norm360(50.4161 + 1.60213034 * d);
        break;
      case 'mars':
        a = 1.523679;
        e = 0.093400 + 0.000090 * tCenturies;
        iDeg = 1.8497 - 0.0081 * tCenturies;
        omDeg = 49.5574 - 0.2950 * tCenturies;
        wDeg = 336.0602 + 0.4440 * tCenturies;
        mDeg = norm360(19.3730 + 0.52402068 * d);
        break;
      case 'jupiter':
        a = 5.20260;
        e = 0.048498 + 0.000163 * tCenturies;
        iDeg = 1.3033 - 0.0054 * tCenturies;
        omDeg = 100.4644 + 0.1766 * tCenturies;
        wDeg = 14.3312 + 0.2155 * tCenturies;
        mDeg = norm360(20.0202 + 0.08308529 * d);
        break;
      case 'saturn':
        a = 9.55491;
        e = 0.055548 - 0.000346 * tCenturies;
        iDeg = 2.4889 - 0.0037 * tCenturies;
        omDeg = 113.6655 - 0.2566 * tCenturies;
        wDeg = 93.0572 + 0.5665 * tCenturies;
        mDeg = norm360(317.0207 + 0.03344414 * d);
        break;
      case 'uranus':
        a = 19.2184;
        e = 0.046381 + 0.000027 * tCenturies;
        iDeg = 0.7732 + 0.0007 * tCenturies;
        omDeg = 74.0060 + 0.0742 * tCenturies;
        wDeg = 173.0052 + 0.0731 * tCenturies;
        mDeg = norm360(142.2386 + 0.01172834 * d);
        break;
      case 'neptune':
        a = 30.1104;
        e = 0.009456 + 0.000006 * tCenturies;
        iDeg = 1.7700 - 0.0025 * tCenturies;
        omDeg = 131.7841 - 0.0061 * tCenturies;
        wDeg = 48.1203 + 0.0292 * tCenturies;
        mDeg = norm360(256.228 + 0.00598103 * d);
        break;
    }

    final m = rad(norm360(mDeg));
    double bigE = m + e * math.sin(m);
    for (int iter = 0; iter < 8; iter++) {
      bigE = bigE - (bigE - e * math.sin(bigE) - m) / (1.0 - e * math.cos(bigE));
    }

    final xv = a * (math.cos(bigE) - e);
    final yv = a * math.sqrt(1.0 - e * e) * math.sin(bigE);
    final v = math.atan2(yv, xv);
    final r = math.sqrt(xv * xv + yv * yv);

    final i = rad(iDeg);
    final om = rad(omDeg);
    final argPeri = rad(wDeg - omDeg);
    final u = v + argPeri;

    final xh = r * (math.cos(om) * math.cos(u) - math.sin(om) * math.sin(u) * math.cos(i));
    final yh = r * (math.sin(om) * math.cos(u) + math.cos(om) * math.sin(u) * math.cos(i));
    final zh = r * math.sin(u) * math.sin(i);

    final mEarth = rad(norm360(357.5291092 + 0.98560028 * d));
    final eEarth = 0.01671022 - 0.00003804 * tCenturies;
    double bigEEarth = mEarth + eEarth * math.sin(mEarth);
    for (int iter = 0; iter < 6; iter++) {
      bigEEarth = bigEEarth -
          (bigEEarth - eEarth * math.sin(bigEEarth) - mEarth) /
              (1.0 - eEarth * math.cos(bigEEarth));
    }
    final xvE = math.cos(bigEEarth) - eEarth;
    final yvE = math.sqrt(1.0 - eEarth * eEarth) * math.sin(bigEEarth);
    final vE = math.atan2(yvE, xvE);
    final rE = math.sqrt(xvE * xvE + yvE * yvE);
    final lonSun = rad(norm360(deg(vE + rad(282.9373 + 1.71946 * tCenturies))));

    final xSun = rE * math.cos(lonSun);
    final ySun = rE * math.sin(lonSun);

    final xg = xh + xSun;
    final yg = yh + ySun;
    final zg = zh;

    final eps = rad(23.4392911 - 0.0130042 * tCenturies);

    final xeq = xg;
    final yeq = yg * math.cos(eps) - zg * math.sin(eps);
    final zeq = yg * math.sin(eps) + zg * math.cos(eps);

    double raDeg = deg(math.atan2(yeq, xeq));
    if (raDeg < 0) raDeg += 360.0;
    final dec = deg(math.atan2(zeq, math.sqrt(xeq * xeq + yeq * yeq)));

    return (raDeg / 15.0, dec);
  }

  (double azDeg, double altDeg) _equatorialToHorizontal(
    double raHours,
    double decDeg,
    DateTime simUtc,
  ) {
    final d = _julianDayUtc(simUtc) - 2451545.0;
    final t = d / 36525.0;

    double gmstDeg = 280.46061837 +
        360.98564736629 * d +
        0.000387933 * t * t -
        (t * t * t) / 38710000.0;
    gmstDeg = gmstDeg % 360.0;
    if (gmstDeg < 0) gmstDeg += 360.0;

    double lstDeg = (gmstDeg + _longitude) % 360.0;
    if (lstDeg < 0) lstDeg += 360.0;

    final haRad = (lstDeg - raHours * 15.0) * math.pi / 180.0;
    final decRad = decDeg * math.pi / 180.0;
    final latRad = _latitude * math.pi / 180.0;

    final sinAlt = math.sin(decRad) * math.sin(latRad) +
        math.cos(decRad) * math.cos(latRad) * math.cos(haRad);
    final altRad = math.asin(sinAlt.clamp(-1.0, 1.0));

    final denom = math.cos(altRad) * math.cos(latRad);
    double azRad = 0.0;
    if (denom.abs() > 1e-7) {
      final cosAz = (math.sin(decRad) - math.sin(altRad) * math.sin(latRad)) / denom;
      azRad = math.acos(cosAz.clamp(-1.0, 1.0));
      if (math.sin(haRad) > 0) {
        azRad = 2.0 * math.pi - azRad;
      }
    }

    return (azRad * 180.0 / math.pi, altRad * 180.0 / math.pi);
  }

  _Vec3 _azAltToVec3(double azDeg, double altDeg) {
    final az = azDeg * math.pi / 180.0;
    final alt = altDeg * math.pi / 180.0;
    final cosAlt = math.cos(alt);
    return _Vec3(
      cosAlt * math.sin(az),
      math.sin(alt),
      cosAlt * math.cos(az),
    ).normalized();
  }

  Offset? _projectAzAlt(double azDeg, double altDeg, Size size) {
    final p = _azAltToVec3(azDeg, altDeg);
    final forward = _azAltToVec3(_azimuth, _pitch);
    const worldUp = _Vec3(0, 1, 0);

    var right = forward.cross(worldUp);
    if (right.length < 1e-5) {
      right = _Vec3(
        math.cos(_azimuth * math.pi / 180.0),
        0,
        -math.sin(_azimuth * math.pi / 180.0),
      );
    }
    right = right.normalized();
    final up = right.cross(forward).normalized();

    final camX = p.dot(right);
    final camY = p.dot(up);
    final camZ = p.dot(forward);

    if (camZ <= 0.04) return null;

    final halfFovRad = (_fov * 0.5) * math.pi / 180.0;
    final scale = (size.width * 0.5) / math.tan(halfFovRad);

    final sx = size.width * 0.5 + (camX / camZ) * scale;
    final sy = size.height * 0.5 - (camY / camZ) * scale;

    if (sx < -110 || sx > size.width + 110 || sy < -110 || sy > size.height + 110) {
      return null;
    }
    return Offset(sx, sy);
  }

  void _handleTap(TapDownDetails details, List<_ProjectedItem> items) {
    final tap = details.localPosition;
    CelestialObject? hit;
    double best = 46.0;

    for (final it in items) {
      final d = (it.screenPos - tap).distance;
      if (d < best) {
        best = d;
        hit = it.object;
      }
    }

    setState(() {
      _selectedObject = hit;
    });
  }

  String _formatSimClock(DateTime utc) {
    final local = utc.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}.${two(local.month)}.${local.year}  ${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _magnetSub?.cancel();
    _gyroSub?.cancel();
    _renderTimer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final simUtc = _simTimeUtc;

    final Map<String, Offset> projMap = {};
    final List<_ProjectedItem> items = [];

    for (final obj in skyCatalog) {
      final (ra, dec) = _currentEquatorialCoords(obj, simUtc);
      final (az, alt) = _equatorialToHorizontal(ra, dec, simUtc);
      final pos = _projectAzAlt(az, alt, size);
      if (pos != null) {
        projMap[obj.id] = pos;
        items.add(_ProjectedItem(
          object: obj,
          screenPos: pos,
          azimuth: az,
          altitude: alt,
          distToReticle: (pos - center).distance,
        ));
      }
    }

    String? hoveredConst;
    double nearestDist = 48.0;
    for (final it in items) {
      if (it.object.constellation == 'Эклиптика') continue;
      if (it.distToReticle < nearestDist) {
        nearestDist = it.distToReticle;
        hoveredConst = it.object.constellation;
      }
    }
    hoveredConst ??= (_selectedObject?.constellation != 'Эклиптика'
        ? _selectedObject?.constellation
        : null);

    return Scaffold(
      body: GestureDetector(
        onTapDown: (d) => _handleTap(d, items),
        onPanUpdate: (d) {
          setState(() {
            _azimuth = (_azimuth - d.delta.dx * 0.20) % 360.0;
            if (_azimuth < 0) _azimuth += 360.0;
            _pitch = (_pitch + d.delta.dy * 0.20).clamp(-89.0, 89.0);
            _viewQuat = _Quat.fromAzPitch(_azimuth, _pitch);
          });
        },
        onScaleUpdate: (d) {
          if (d.scale != 1.0) {
            setState(() {
              _fov = (_fov / math.pow(d.scale, 0.08)).clamp(20.0, 92.0);
            });
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_arEnabled &&
                _cameraController != null &&
                _cameraController!.value.isInitialized)
              CameraPreview(_cameraController!)
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.25),
                    radius: 1.35,
                    colors: [
                      Color(0xFF0C1C3D),
                      Color(0xFF050C1B),
                      Color(0xFF02040A),
                    ],
                  ),
                ),
              ),

            CustomPaint(
              painter: _SphereSkyPainter(
                visibleItems: items,
                projectedById: projMap,
                bgStars: _bgStars,
                showGrid: _showGrid,
                arMode: _arEnabled,
                alwaysShowConstellations: _alwaysShowConstellations,
                activeConstellation: hoveredConst,
                selectedObject: _selectedObject,
                equatorialToHorizontal: (ra, dec) =>
                    _equatorialToHorizontal(ra, dec, simUtc),
                projectAzAlt: (az, alt) => _projectAzAlt(az, alt, size),
              ),
            ),

            Center(
              child: _ReticleWidget(activeConstellation: hoveredConst),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: _GlassPill(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.explore_outlined, size: 14, color: Color(0xFF7CE8FF)),
                                const SizedBox(width: 5),
                                Text(
                                  '${_azimuth.toStringAsFixed(1)}° ${_cardinal(_azimuth)} · ALT ${_pitch.toStringAsFixed(1)}°',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _cycleTimeScale,
                          child: _GlassPill(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                            borderColor: _timeScale != 1.0
                                ? const Color(0xFF7CE8FF).withOpacity(0.55)
                                : null,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.schedule_rounded, size: 14, color: Color(0xFF7CE8FF)),
                                const SizedBox(width: 4),
                                Text(
                                  _timeScaleLabel(),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF7CE8FF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _GlassPill(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                      child: Text(
                        _formatSimClock(simUtc),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.75),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    if (hoveredConst != null) ...[
                      const SizedBox(height: 8),
                      _GlassPill(
                        borderColor: const Color(0xFF7CE8FF).withOpacity(0.55),
                        child: Text(
                          'Созвездие: $hoveredConst',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7CE8FF),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            if (_selectedObject != null)
              Positioned(
                left: 14,
                right: 14,
                bottom: 94,
                child: _DetailedObjectSheet(
                  object: _selectedObject!,
                  computeCoords: (obj) => _currentEquatorialCoords(obj, simUtc),
                  computeHorizontal: (ra, dec) =>
                      _equatorialToHorizontal(ra, dec, simUtc),
                  onClose: () => setState(() => _selectedObject = null),
                ),
              ),

            Positioned(
              left: 14,
              right: 14,
              bottom: 20,
              child: _GlassPill(
                radius: 28,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _DockAction(
                      icon: _arEnabled ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                      label: 'AR',
                      active: _arEnabled,
                      onTap: () => setState(() => _arEnabled = !_arEnabled),
                    ),
                    _DockAction(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Созвездия',
                      active: _alwaysShowConstellations,
                      onTap: () => setState(
                        () => _alwaysShowConstellations = !_alwaysShowConstellations,
                      ),
                    ),
                    _DockAction(
                      icon: Icons.public_rounded,
                      label: 'Сфера',
                      active: _showGrid,
                      onTap: () => setState(() => _showGrid = !_showGrid),
                    ),
                    _DockAction(
                      icon: Icons.sensors_rounded,
                      label: 'Датчики',
                      active: _sensorFusionEnabled,
                      onTap: () => setState(() {
                        _sensorFusionEnabled = !_sensorFusionEnabled;
                        if (_sensorFusionEnabled) {
                          _fuseAccelMagnet();
                        }
                      }),
                    ),
                    _DockAction(
                      icon: Icons.nightlight_round,
                      label: 'Ночь',
                      active: _nightMode,
                      activeColor: const Color(0xFFFF6B6B),
                      onTap: () => setState(() => _nightMode = !_nightMode),
                    ),
                  ],
                ),
              ),
            ),

            if (_nightMode)
              IgnorePointer(
                child: Container(
                  color: const Color(0xFFFF1E1E).withOpacity(0.24),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _cardinal(double az) {
    if (az >= 337.5 || az < 22.5) return 'С';
    if (az < 67.5) return 'СВ';
    if (az < 112.5) return 'В';
    if (az < 157.5) return 'ЮВ';
    if (az < 202.5) return 'Ю';
    if (az < 247.5) return 'ЮЗ';
    if (az < 292.5) return 'З';
    return 'СЗ';
  }
}

class _BgStar {
  final double raHours;
  final double decDeg;
  final double size;
  final double opacity;

  _BgStar({
    required this.raHours,
    required this.decDeg,
    required this.size,
    required this.opacity,
  });
}

class _SphereSkyPainter extends CustomPainter {
  final List<_ProjectedItem> visibleItems;
  final Map<String, Offset> projectedById;
  final List<_BgStar> bgStars;
  final bool showGrid;
  final bool arMode;
  final bool alwaysShowConstellations;
  final String? activeConstellation;
  final CelestialObject? selectedObject;
  final (double, double) Function(double ra, double dec) equatorialToHorizontal;
  final Offset? Function(double az, double alt) projectAzAlt;

  _SphereSkyPainter({
    required this.visibleItems,
    required this.projectedById,
    required this.bgStars,
    required this.showGrid,
    required this.arMode,
    required this.alwaysShowConstellations,
    required this.activeConstellation,
    required this.selectedObject,
    required this.equatorialToHorizontal,
    required this.projectAzAlt,
  });

  void _drawSphericalArc(Canvas canvas, List<Offset?> pts, Paint paint) {
    final path = Path();
    bool started = false;
    for (final p in pts) {
      if (p == null) {
        started = false;
        continue;
      }
      if (!started) {
        path.moveTo(p.dx, p.dy);
        started = true;
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  void paint(Canvas canvas, Size canvasSize) {
    if (showGrid) {
      final horizonPts = <Offset?>[];
      for (int a = 0; a <= 360; a += 5) {
        horizonPts.add(projectAzAlt(a.toDouble(), 0.0));
      }
      _drawSphericalArc(
        canvas,
        horizonPts,
        Paint()
          ..color = const Color(0xFF5CE1E6).withOpacity(0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25,
      );

      final gridPaint = Paint()
        ..color = Colors.white.withOpacity(0.075)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;

      for (int alt = -60; alt <= 60; alt += 30) {
        if (alt == 0) continue;
        final arc = <Offset?>[];
        for (int a = 0; a <= 360; a += 8) {
          arc.add(projectAzAlt(a.toDouble(), alt.toDouble()));
        }
        _drawSphericalArc(canvas, arc, gridPaint);
      }

      for (int az = 0; az < 360; az += 30) {
        final arc = <Offset?>[];
        for (int alt = -75; alt <= 85; alt += 8) {
          arc.add(projectAzAlt(az.toDouble(), alt.toDouble()));
        }
        _drawSphericalArc(canvas, arc, gridPaint);
      }
    }

    if (!arMode) {
      final bgPaint = Paint();
      for (final s in bgStars) {
        final (az, alt) = equatorialToHorizontal(s.raHours, s.decDeg);
        if (alt < -2) continue;
        final pos = projectAzAlt(az, alt);
        if (pos != null) {
          bgPaint.color = Colors.white.withOpacity(s.opacity);
          canvas.drawCircle(pos, s.size, bgPaint);
        }
      }
    }

    final glowLinePaint = Paint()
      ..color = const Color(0xFF7CE8FF).withOpacity(0.32)
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5);

    final activeLinePaint = Paint()
      ..color = const Color(0xFF7CE8FF).withOpacity(0.95)
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;

    final ambientLinePaint = Paint()
      ..color = const Color(0xFF7CE8FF).withOpacity(0.22)
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    for (final line in constellationLines) {
      final isFocused =
          activeConstellation != null && line.constellation == activeConstellation;
      if (!isFocused && !alwaysShowConstellations) continue;

      final p1 = projectedById[line.fromId];
      final p2 = projectedById[line.toId];
      if (p1 != null && p2 != null) {
        if (isFocused) {
          canvas.drawLine(p1, p2, glowLinePaint);
          canvas.drawLine(p1, p2, activeLinePaint);
        } else {
          canvas.drawLine(p1, p2, ambientLinePaint);
        }
      }
    }

    for (final item in visibleItems) {
      final obj = item.object;
      final pos = item.screenPos;
      final isSelected = selectedObject?.id == obj.id;
      final isInFocusedConst =
          activeConstellation != null && obj.constellation == activeConstellation;

      final baseRadius = obj.kind == CelestialKind.planet
          ? 6.4
          : (5.8 - obj.magnitude * 0.72).clamp(2.8, 9.6);
      final glowPaint = Paint()
        ..color = obj.color.withOpacity(isInFocusedConst || isSelected ? 0.48 : 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
      canvas.drawCircle(pos, baseRadius * 1.75, glowPaint);

      canvas.drawCircle(pos, baseRadius * 0.58, Paint()..color = obj.color);

      if (obj.id == 'saturn') {
        canvas.drawOval(
          Rect.fromCenter(center: pos, width: baseRadius * 2.4, height: baseRadius * 0.75),
          Paint()
            ..color = obj.color.withOpacity(0.75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
      }

      if (isSelected) {
        canvas.drawCircle(
          pos,
          baseRadius + 7.5,
          Paint()
            ..color = const Color(0xFF7CE8FF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }

      final showLabel = isSelected ||
          isInFocusedConst ||
          obj.kind == CelestialKind.planet ||
          obj.magnitude <= 1.5;

      if (showLabel) {
        final tp = TextPainter(
          text: TextSpan(
            text: obj.name,
            style: TextStyle(
              color: isSelected || isInFocusedConst
                  ? const Color(0xFF7CE8FF)
                  : Colors.white.withOpacity(0.9),
              fontSize: isSelected ? 12.5 : 11,
              fontWeight: isSelected || isInFocusedConst
                  ? FontWeight.w600
                  : FontWeight.w400,
              shadows: const [Shadow(color: Colors.black, blurRadius: 5)],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(pos.dx + baseRadius + 6, pos.dy - tp.height * 0.5));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SphereSkyPainter oldDelegate) => true;
}

class _ReticleWidget extends StatelessWidget {
  final String? activeConstellation;

  const _ReticleWidget({this.activeConstellation});

  @override
  Widget build(BuildContext context) {
    final active = activeConstellation != null;
    final color = active ? const Color(0xFF7CE8FF) : Colors.white.withOpacity(0.58);

    return IgnorePointer(
      child: SizedBox(
        width: 46,
        height: 46,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: active ? 44 : 34,
              height: active ? 44 : 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: active ? 1.5 : 1.0),
              ),
            ),
            Container(
              width: 4.5,
              height: 4.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  const _GlassPill({
    required this.child,
    this.radius = 22,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xFF091021).withOpacity(0.82),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? Colors.white.withOpacity(0.12),
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

class _DockAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _DockAction({
    required this.icon,
    required this.label,
    required this.active,
    this.activeColor = const Color(0xFF7CE8FF),
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = active ? activeColor : Colors.white.withOpacity(0.62);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: c),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: c,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailedObjectSheet extends StatelessWidget {
  final CelestialObject object;
  final (double, double) Function(CelestialObject) computeCoords;
  final (double, double) Function(double ra, double dec) computeHorizontal;
  final VoidCallback onClose;

  const _DetailedObjectSheet({
    required this.object,
    required this.computeCoords,
    required this.computeHorizontal,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final (ra, dec) = computeCoords(object);
    final (az, alt) = computeHorizontal(ra, dec);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.46,
      ),
      child: _GlassPill(
        radius: 22,
        padding: const EdgeInsets.all(15),
        borderColor: const Color(0xFF7CE8FF).withOpacity(0.42),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: object.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      object.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onClose,
                    child: const Icon(Icons.close_rounded, size: 20, color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '${object.type}  ·  ${object.constellation}',
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF7CE8FF)),
              ),
              const SizedBox(height: 6),
              Text(
                'Азимут: ${az.toStringAsFixed(1)}°  ·  Высота: ${alt.toStringAsFixed(1)}°  ·  Блеск: ${object.magnitude}m  ·  ${object.distance}',
                style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.7)),
              ),
              const SizedBox(height: 8),
              Text(
                object.description,
                style: TextStyle(
                  fontSize: 12.8,
                  height: 1.38,
                  color: Colors.white.withOpacity(0.88),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Интересные факты:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7CE8FF),
                ),
              ),
              const SizedBox(height: 5),
              ...object.facts.take(3).map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '• ',
                            style: TextStyle(color: Color(0xFF7CE8FF), fontSize: 12),
                          ),
                          Expanded(
                            child: Text(
                              f,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.32,
                                color: Colors.white.withOpacity(0.82),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
