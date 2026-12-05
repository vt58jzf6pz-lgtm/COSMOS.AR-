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

class CelestialObject {
  final String id;
  final String name;
  final String constellation;
  final String type;
  final double ra; // Прямое восхождение в часах (0..24)
  final double dec; // Склонение в градусах (-90..+90)
  final double magnitude;
  final Color color;
  final String distance;
  final String description;

  const CelestialObject({
    required this.id,
    required this.name,
    required this.constellation,
    required this.type,
    required this.ra,
    required this.dec,
    required this.magnitude,
    required this.color,
    required this.distance,
    required this.description,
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

// Каталог ярких звёзд, узлов созвездий и объектов глубокого космоса
const List<CelestialObject> skyCatalog = [
  // Орион
  CelestialObject(
    id: 'betelgeuse',
    name: 'Бетельгейзе',
    constellation: 'Орион',
    type: 'Красный сверхгигант (α Ориона)',
    ra: 5.919,
    dec: 7.407,
    magnitude: 0.42,
    color: Color(0xFFFF8C5A),
    distance: '548 св. лет',
    description: 'Красный сверхгигант в плече Ориона, один из крупнейших видимых звёздных ориентиров.',
  ),
  CelestialObject(
    id: 'rigel',
    name: 'Ригель',
    constellation: 'Орион',
    type: 'Голубой сверхгигант (β Ориона)',
    ra: 5.242,
    dec: -8.201,
    magnitude: 0.13,
    color: Color(0xFF9BC4FF),
    distance: '863 св. года',
    description: 'Ярчайшая звезда Ориона — мощный бело-голубой сверхгигант.',
  ),
  CelestialObject(
    id: 'bellatrix',
    name: 'Беллатрикс',
    constellation: 'Орион',
    type: 'Гигант (γ Ориона)',
    ra: 5.418,
    dec: 6.350,
    magnitude: 1.64,
    color: Color(0xFFB8D8FF),
    distance: '245 св. лет',
    description: 'Правое плечо Ориона; горячая звезда спектрального класса B.',
  ),
  CelestialObject(
    id: 'alnilam',
    name: 'Альнилам',
    constellation: 'Орион',
    type: 'Сверхгигант (ε Ориона)',
    ra: 5.603,
    dec: -1.202,
    magnitude: 1.69,
    color: Color(0xFFC4E0FF),
    distance: '2 000 св. лет',
    description: 'Центральная звезда Пояса Ориона.',
  ),
  CelestialObject(
    id: 'saiph',
    name: 'Саиф',
    constellation: 'Орион',
    type: 'Сверхгигант (κ Ориона)',
    ra: 5.796,
    dec: -9.670,
    magnitude: 2.07,
    color: Color(0xFFB3D4FF),
    distance: '650 св. лет',
    description: 'Отмечает правое колено Ориона в нижней части фигуры.',
  ),
  CelestialObject(
    id: 'm42',
    name: 'Туманность Ориона (M42)',
    constellation: 'Орион',
    type: 'Эмиссионная туманность',
    ra: 5.588,
    dec: -5.391,
    magnitude: 4.0,
    color: Color(0xFFE07BFF),
    distance: '1 344 св. года',
    description: 'Ближайшая крупная область звездообразования, хорошо различимая в бинокль и телескоп.',
  ),

  // Большой Пёс
  CelestialObject(
    id: 'sirius',
    name: 'Сириус',
    constellation: 'Большой Пёс',
    type: 'Звезда (α Большого Пса)',
    ra: 6.752,
    dec: -16.716,
    magnitude: -1.46,
    color: Color(0xFFAAD4FF),
    distance: '8.6 св. лет',
    description: 'Самая яркая звезда ночного неба, расположена в созвездии Большого Пса.',
  ),
  CelestialObject(
    id: 'mirzam',
    name: 'Мирцам',
    constellation: 'Большой Пёс',
    type: 'Гигант (β Большого Пса)',
    ra: 6.378,
    dec: -17.956,
    magnitude: 1.98,
    color: Color(0xFFBFD9FF),
    distance: '490 св. лет',
    description: 'Яркая звезда в передней части созвездия Большого Пса.',
  ),
  CelestialObject(
    id: 'wezen',
    name: 'Уэдзен',
    constellation: 'Большой Пёс',
    type: 'Сверхгигант (δ Большого Пса)',
    ra: 7.140,
    dec: -26.393,
    magnitude: 1.83,
    color: Color(0xFFFFE7B0),
    distance: '1 600 св. лет',
    description: 'Жёлто-белый сверхгигант в нижней части Большого Пса.',
  ),

  // Телец
  CelestialObject(
    id: 'aldebaran',
    name: 'Альдебаран',
    constellation: 'Телец',
    type: 'Оранжевый гигант (α Тельца)',
    ra: 4.598,
    dec: 16.509,
    magnitude: 0.85,
    color: Color(0xFFFFA559),
    distance: '65 св. лет',
    description: 'Яркий оранжевый гигант — «глаз» Тельца.',
  ),
  CelestialObject(
    id: 'elnath',
    name: 'Эльнат',
    constellation: 'Телец',
    type: 'Гигант (β Тельца)',
    ra: 5.438,
    dec: 28.607,
    magnitude: 1.65,
    color: Color(0xFFC2DCFF),
    distance: '134 св. года',
    description: 'Отмечает кончик северного рога Тельца.',
  ),
  CelestialObject(
    id: 'm45',
    name: 'Плеяды (M45)',
    constellation: 'Телец',
    type: 'Рассеянное скопление',
    ra: 3.790,
    dec: 24.116,
    magnitude: 1.6,
    color: Color(0xFF7CB8FF),
    distance: '444 св. года',
    description: 'Знаменитое скопление молодых голубых звёзд в Тельце.',
  ),

  // Лира, Лебедь, Орёл
  CelestialObject(
    id: 'vega',
    name: 'Вега',
    constellation: 'Лира',
    type: 'Звезда (α Лиры)',
    ra: 18.615,
    dec: 38.783,
    magnitude: 0.03,
    color: Color(0xFFBCE0FF),
    distance: '25 св. лет',
    description: 'Яркая бело-голубая звезда Лиры и один из узлов Летне-осеннего треугольника.',
  ),
  CelestialObject(
    id: 'sheliak',
    name: 'Шелиак',
    constellation: 'Лира',
    type: 'Затменная переменная (β Лиры)',
    ra: 18.834,
    dec: 33.363,
    magnitude: 3.52,
    color: Color(0xFFC7E0FF),
    distance: '960 св. лет',
    description: 'Тесная двойная система в созвездии Лиры.',
  ),
  CelestialObject(
    id: 'deneb',
    name: 'Денеб',
    constellation: 'Лебедь',
    type: 'Белый сверхгигант (α Лебедя)',
    ra: 20.690,
    dec: 45.280,
    magnitude: 1.25,
    color: Color(0xFFD6E9FF),
    distance: '2 615 св. лет',
    description: 'Сверхмощный сверхгигант в хвосте Лебедя.',
  ),
  CelestialObject(
    id: 'albireo',
    name: 'Альбирео',
    constellation: 'Лебедь',
    type: 'Двойная звезда (β Лебедя)',
    ra: 19.512,
    dec: 27.960,
    magnitude: 3.05,
    color: Color(0xFFFFD27D),
    distance: '430 св. лет',
    description: 'Красивая контрастная двойная звезда в «клюве» Лебедя.',
  ),
  CelestialObject(
    id: 'altair',
    name: 'Альтаир',
    constellation: 'Орёл',
    type: 'Звезда (α Орла)',
    ra: 19.846,
    dec: 8.868,
    magnitude: 0.76,
    color: Color(0xFFE8F1FF),
    distance: '16.7 св. лет',
    description: 'Яркая звезда Орла, совершающая полный оборот вокруг оси менее чем за 10 часов.',
  ),

  // Андромеда и Малая Медведица
  CelestialObject(
    id: 'm31',
    name: 'Галактика Андромеды (M31)',
    constellation: 'Андромеда',
    type: 'Спиральная галактика',
    ra: 0.712,
    dec: 41.269,
    magnitude: 3.44,
    color: Color(0xFFFFE6B8),
    distance: '2.537 млн св. лет',
    description: 'Крупнейшая спиральная галактика по соседству с Млечным Путём.',
  ),
  CelestialObject(
    id: 'alpheratz',
    name: 'Альферац',
    constellation: 'Андромеда',
    type: 'Звезда (α Андромеды)',
    ra: 0.139,
    dec: 29.090,
    magnitude: 2.07,
    color: Color(0xFFC2DCFF),
    distance: '97 св. лет',
    description: 'Ярчайшая звезда созвездия Андромеды.',
  ),
  CelestialObject(
    id: 'mirach',
    name: 'Мирах',
    constellation: 'Андромеда',
    type: 'Красный гигант (β Андромеды)',
    ra: 1.162,
    dec: 35.620,
    magnitude: 2.06,
    color: Color(0xFFFF9B6A),
    distance: '199 св. лет',
    description: 'Служит хорошим ориентиром для поиска галактики Андромеды (M31).',
  ),
  CelestialObject(
    id: 'polaris',
    name: 'Полярная звезда',
    constellation: 'Малая Медведица',
    type: 'Сверхгигант (α Малой Медведицы)',
    ra: 2.530,
    dec: 89.264,
    magnitude: 1.98,
    color: Color(0xFFFFF4D2),
    distance: '433 св. лет',
    description: 'Расположена вблизи Северного полюса мира и помогает ориентироваться по сторонам света.',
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

  _Vec3 normalized() {
    final len = math.sqrt(x * x + y * y + z * z);
    if (len < 1e-9) return const _Vec3(0, 0, 1);
    return _Vec3(x / len, y / len, z / len);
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

  // Координаты наблюдателя (обновляются по GPS)
  double _latitude = 42.98;
  double _longitude = 47.50;

  // Углы ориентации устройства (в градусах)
  double _azimuth = 180.0; // 0 = Север, 90 = Восток, 180 = Юг, 270 = Запад
  double _pitch = 35.0; // Высота над горизонтом (-90..+90)
  double _fov = 62.0; // Горизонтальный угол обзора

  // Сглаженные векторы датчиков
  _Vec3 _accelVec = const _Vec3(0, 9.81, 0);
  _Vec3 _magnetVec = const _Vec3(0, 0, 0);
  _Vec3 _gyroVec = const _Vec3(0, 0, 0);
  DateTime? _lastGyroTime;

  StreamSubscription? _accelSub;
  StreamSubscription? _magnetSub;
  StreamSubscription? _gyroSub;
  Timer? _frameTimer;

  CelestialObject? _selectedObject;
  String? _hoveredConstellation;
  Map<String, Offset> _projectedById = {};
  List<_ProjectedItem> _visibleItems = [];
  late final List<_BgStar> _bgStars;

  @override
  void initState() {
    super.initState();
    _bgStars = _generateBgStars(420);
    _initSensorsAndLocation();
  }

  List<_BgStar> _generateBgStars(int count) {
    final rng = math.Random(108);
    return List.generate(count, (_) {
      return _BgStar(
        ra: rng.nextDouble() * 24.0,
        dec: math.asin(2 * rng.nextDouble() - 1) * 180.0 / math.pi,
        size: rng.nextDouble() * 1.4 + 0.45,
        opacity: rng.nextDouble() * 0.55 + 0.2,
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
        desiredAccuracy: LocationAccuracy.medium,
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

    // Плавное сглаживание акселерометра и магнитометра + интеграция гироскопа
    const double accelAlpha = 0.10;
    const double magAlpha = 0.08;
    const double gyroAlpha = 0.35;

    _accelSub = accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((e) {
      _accelVec = _Vec3(
        _accelVec.x + accelAlpha * (e.x - _accelVec.x),
        _accelVec.y + accelAlpha * (e.y - _accelVec.y),
        _accelVec.z + accelAlpha * (e.z - _accelVec.z),
      );
      _recomputeSensorPose(useMag: true);
    });

    _magnetSub = magnetometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((e) {
      _magnetVec = _Vec3(
        _magnetVec.x + magAlpha * (e.x - _magnetVec.x),
        _magnetVec.y + magAlpha * (e.y - _magnetVec.y),
        _magnetVec.z + magAlpha * (e.z - _magnetVec.z),
      );
    });

    _gyroSub = gyroscopeEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((e) {
      final now = DateTime.now();
      final dt = _lastGyroTime == null
          ? 0.016
          : (now.difference(_lastGyroTime!).inMicroseconds / 1e6).clamp(0.001, 0.08);
      _lastGyroTime = now;

      _gyroVec = _Vec3(
        _gyroVec.x + gyroAlpha * (e.x - _gyroVec.x),
        _gyroVec.y + gyroAlpha * (e.y - _gyroVec.y),
        _gyroVec.z + gyroAlpha * (e.z - _gyroVec.z),
      );

      // Быстрый отклик на поворот без дёргания
      final dAz = -_gyroVec.z * dt * 180.0 / math.pi;
      final dPitch = _gyroVec.x * dt * 180.0 / math.pi;

      _azimuth = (_azimuth + dAz) % 360.0;
      if (_azimuth < 0) _azimuth += 360.0;
      _pitch = (_pitch + dPitch).clamp(-89.0, 89.0);
    });

    _frameTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (mounted) setState(() {});
    });
  }

  void _recomputeSensorPose({required bool useMag}) {
    final g = _accelVec;
    final gNorm = math.sqrt(g.x * g.x + g.y * g.y + g.z * g.z);
    if (gNorm < 0.2) return;

    final gx = g.x / gNorm;
    final gy = g.y / gNorm;
    final gz = g.z / gNorm;

    // Угол наклона задней камеры относительно горизонта
    final targetPitch = (math.asin((-gz).clamp(-1.0, 1.0)) * 180.0 / math.pi)
        .clamp(-89.0, 89.0);
    _pitch = _pitch + 0.14 * (targetPitch - _pitch);

    if (!useMag) return;

    final m = _magnetVec;
    final mNorm = math.sqrt(m.x * m.x + m.y * m.y + m.z * m.z);
    if (mNorm < 1.0) return;

    // Восток = M x G, Север = G x Восток
    final east = _Vec3(
      m.y * gz - m.z * gy,
      m.z * gx - m.x * gz,
      m.x * gy - m.y * gx,
    );
    final eNorm = math.sqrt(east.x * east.x + east.y * east.y + east.z * east.z);
    if (eNorm < 1e-4) return;

    final ex = east.x / eNorm;
    final ey = east.y / eNorm;
    final ez = east.z / eNorm;

    final nx = gy * ez - gz * ey;
    final ny = gz * ex - gx * ez;
    final nz = gx * ey - gy * ex;

    // Направление взгляда задней камеры в системе координат телефона: (0, 0, -1)
    final camNorth = -nz;
    final camEast = -ez;

    double targetAz = math.atan2(camEast, camNorth) * 180.0 / math.pi;
    if (targetAz < 0) targetAz += 360.0;

    double diff = targetAz - _azimuth;
    if (diff > 180.0) diff -= 360.0;
    if (diff < -180.0) diff += 360.0;

    // Мягкая коррекция к магнитному курсу, чтобы не было «плавания»
    _azimuth = (_azimuth + diff * 0.06) % 360.0;
    if (_azimuth < 0) _azimuth += 360.0;
  }

  // Перевод RA/Dec в горизонтальные координаты (Азимут, Высота)
  (double az, double alt) _equatorialToHorizontal(double raHours, double decDeg) {
    final now = DateTime.now().toUtc();
    final jd = now.millisecondsSinceEpoch / 86400000.0 + 2440587.5;
    final d = jd - 2451545.0;

    double gmst = (18.697374558 + 24.06570982441908 * d) % 24.0;
    if (gmst < 0) gmst += 24.0;
    final lst = (gmst + _longitude / 15.0) % 24.0;

    final haRad = ((lst - raHours) * 15.0) * math.pi / 180.0;
    final decRad = decDeg * math.pi / 180.0;
    final latRad = _latitude * math.pi / 180.0;

    final sinAlt = math.sin(decRad) * math.sin(latRad) +
        math.cos(decRad) * math.cos(latRad) * math.cos(haRad);
    final altRad = math.asin(sinAlt.clamp(-1.0, 1.0));

    final denom = math.cos(altRad) * math.cos(latRad);
    double azRad = 0.0;
    if (denom.abs() > 1e-6) {
      final cosAz = (math.sin(decRad) - math.sin(altRad) * math.sin(latRad)) / denom;
      azRad = math.acos(cosAz.clamp(-1.0, 1.0));
      if (math.sin(haRad) > 0) {
        azRad = 2.0 * math.pi - azRad;
      }
    }

    return (azRad * 180.0 / math.pi, altRad * 180.0 / math.pi);
  }

  // Единичный 3D-вектор на небесной сфере: x = Восток, y = Вверх, z = Север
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

  // Настоящая 3D-перспективная проекция сферы на экран
  Offset? _projectAzAlt(double azDeg, double altDeg, Size size) {
    final p = _azAltToVec3(azDeg, altDeg);
    final forward = _azAltToVec3(_azimuth, _pitch);
    const worldUp = _Vec3(0, 1, 0);

    var right = forward.cross(worldUp);
    if (right.x * right.x + right.y * right.y + right.z * right.z < 1e-5) {
      right = _Vec3(math.cos(_azimuth * math.pi / 180.0), 0, -math.sin(_azimuth * math.pi / 180.0));
    }
    right = right.normalized();
    final up = right.cross(forward).normalized();

    final camX = p.dot(right);
    final camY = p.dot(up);
    final camZ = p.dot(forward);

    // Точка позади камеры
    if (camZ <= 0.05) return null;

    final halfFovRad = (_fov * 0.5) * math.pi / 180.0;
    final scale = (size.width * 0.5) / math.tan(halfFovRad);

    final sx = size.width * 0.5 + (camX / camZ) * scale;
    final sy = size.height * 0.5 - (camY / camZ) * scale;

    if (sx < -90 || sx > size.width + 90 || sy < -90 || sy > size.height + 90) {
      return null;
    }
    return Offset(sx, sy);
  }

  void _handleTap(TapDownDetails details) {
    final tap = details.localPosition;
    CelestialObject? hit;
    double best = 44.0;

    for (final item in _visibleItems) {
      final d = (item.screenPos - tap).distance;
      if (d < best) {
        best = d;
        hit = item.object;
      }
    }

    setState(() {
      _selectedObject = hit;
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _magnetSub?.cancel();
    _gyroSub?.cancel();
    _frameTimer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final center = Offset(size.width * 0.5, size.height * 0.5);

    final Map<String, Offset> projMap = {};
    final List<_ProjectedItem> items = [];

    for (final obj in skyCatalog) {
      final (az, alt) = _equatorialToHorizontal(obj.ra, obj.dec);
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

    // Определяем созвездие, на которое наведён центральный прицел
    String? hoveredConst;
    double nearestDist = 48.0;
    for (final it in items) {
      if (it.distToReticle < nearestDist) {
        nearestDist = it.distToReticle;
        hoveredConst = it.object.constellation;
      }
    }
    hoveredConst ??= _selectedObject?.constellation;

    _projectedById = projMap;
    _visibleItems = items;
    _hoveredConstellation = hoveredConst;

    return Scaffold(
      body: GestureDetector(
        onTapDown: _handleTap,
        onPanUpdate: (d) {
          setState(() {
            _azimuth = (_azimuth - d.delta.dx * 0.22) % 360.0;
            if (_azimuth < 0) _azimuth += 360.0;
            _pitch = (_pitch + d.delta.dy * 0.22).clamp(-89.0, 89.0);
          });
        },
        onScaleUpdate: (d) {
          if (d.scale != 1.0) {
            setState(() {
              _fov = (_fov / math.pow(d.scale, 0.08)).clamp(22.0, 92.0);
            });
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Фон: AR-камера или глубокое небо
            if (_arEnabled &&
                _cameraController != null &&
                _cameraController!.value.isInitialized)
              CameraPreview(_cameraController!)
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.25),
                    radius: 1.3,
                    colors: [
                      Color(0xFF0B1936),
                      Color(0xFF050B18),
                      Color(0xFF020409),
                    ],
                  ),
                ),
              ),

            // 2. 3D небесная сфера, созвездия и звёзды
            CustomPaint(
              painter: _SphereSkyPainter(
                size: size,
                visibleItems: items,
                projectedById: projMap,
                bgStars: _bgStars,
                azimuth: _azimuth,
                pitch: _pitch,
                showGrid: _showGrid,
                arMode: _arEnabled,
                alwaysShowConstellations: _alwaysShowConstellations,
                activeConstellation: hoveredConst,
                selectedObject: _selectedObject,
                equatorialToHorizontal: _equatorialToHorizontal,
                projectAzAlt: (az, alt) => _projectAzAlt(az, alt, size),
              ),
            ),

            // 3. Аккуратный центральный прицел
            Center(
              child: _ReticleWidget(
                activeConstellation: hoveredConst,
              ),
            ),

            // 4. Верхняя строка координат и активного созвездия
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _GlassPill(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.explore_outlined, size: 15, color: Color(0xFF7CE8FF)),
                          const SizedBox(width: 6),
                          Text(
                            '${_azimuth.toStringAsFixed(0)}° ${_cardinal(_azimuth)}  ·  ALT ${_pitch.toStringAsFixed(0)}°',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.4,
                              color: Colors.white,
                            ),
                          ),
                        ],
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

            // 5. Карточка выбранного объекта
            if (_selectedObject != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 96,
                child: _SelectedCard(
                  object: _selectedObject!,
                  onClose: () => setState(() => _selectedObject = null),
                ),
              ),

            // 6. Нижняя панель инструментов
            Positioned(
              left: 16,
              right: 16,
              bottom: 22,
              child: _GlassPill(
                radius: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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

            // 7. Красный фильтр для сохранения ночного зрения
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
  final double ra;
  final double dec;
  final double size;
  final double opacity;

  _BgStar({
    required this.ra,
    required this.dec,
    required this.size,
    required this.opacity,
  });
}

class _SphereSkyPainter extends CustomPainter {
  final Size size;
  final List<_ProjectedItem> visibleItems;
  final Map<String, Offset> projectedById;
  final List<_BgStar> bgStars;
  final double azimuth;
  final double pitch;
  final bool showGrid;
  final bool arMode;
  final bool alwaysShowConstellations;
  final String? activeConstellation;
  final CelestialObject? selectedObject;
  final (double, double) Function(double ra, double dec) equatorialToHorizontal;
  final Offset? Function(double az, double alt) projectAzAlt;

  _SphereSkyPainter({
    required this.size,
    required this.visibleItems,
    required this.projectedById,
    required this.bgStars,
    required this.azimuth,
    required this.pitch,
    required this.showGrid,
    required this.arMode,
    required this.alwaysShowConstellations,
    required this.activeConstellation,
    required this.selectedObject,
    required this.equatorialToHorizontal,
    required this.projectAzAlt,
  });

  void _drawSphericalArc(
    Canvas canvas,
    List<Offset?> pts,
    Paint paint,
  ) {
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
    // 1. 3D-дуга горизонта и сферическая сетка
    if (showGrid) {
      final horizonPts = <Offset?>[];
      for (int a = 0; a <= 360; a += 6) {
        horizonPts.add(projectAzAlt(a.toDouble(), 0.0));
      }
      _drawSphericalArc(
        canvas,
        horizonPts,
        Paint()
          ..color = const Color(0xFF5CE1E6).withOpacity(0.32)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      final gridPaint = Paint()
        ..color = Colors.white.withOpacity(0.07)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;

      // Параллели высоты (каждые 30°)
      for (int alt = -60; alt <= 60; alt += 30) {
        if (alt == 0) continue;
        final arc = <Offset?>[];
        for (int a = 0; a <= 360; a += 8) {
          arc.add(projectAzAlt(a.toDouble(), alt.toDouble()));
        }
        _drawSphericalArc(canvas, arc, gridPaint);
      }

      // Меридианы азимута (каждые 30°)
      for (int az = 0; az < 360; az += 30) {
        final arc = <Offset?>[];
        for (int alt = -75; alt <= 85; alt += 8) {
          arc.add(projectAzAlt(az.toDouble(), alt.toDouble()));
        }
        _drawSphericalArc(canvas, arc, gridPaint);
      }
    }

    // 2. Фоновые звёзды
    if (!arMode) {
      final bgPaint = Paint();
      for (final s in bgStars) {
        final (az, alt) = equatorialToHorizontal(s.ra, s.dec);
        if (alt < -2) continue;
        final pos = projectAzAlt(az, alt);
        if (pos != null) {
          bgPaint.color = Colors.white.withOpacity(s.opacity);
          canvas.drawCircle(pos, s.size, bgPaint);
        }
      }
    }

    // 3. Линии созвездий (при наведении прицела / выборе / включённом режиме)
    final glowLinePaint = Paint()
      ..color = const Color(0xFF7CE8FF).withOpacity(0.28)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final activeLinePaint = Paint()
      ..color = const Color(0xFF7CE8FF).withOpacity(0.92)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final ambientLinePaint = Paint()
      ..color = const Color(0xFF7CE8FF).withOpacity(0.24)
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

    // 4. Звёзды и объекты каталога
    for (final item in visibleItems) {
      final obj = item.object;
      final pos = item.screenPos;
      final isSelected = selectedObject?.id == obj.id;
      final isInFocusedConst =
          activeConstellation != null && obj.constellation == activeConstellation;

      final radius = (5.8 - obj.magnitude * 0.75).clamp(2.8, 9.5);
      final glowPaint = Paint()
        ..color = obj.color.withOpacity(isInFocusedConst || isSelected ? 0.45 : 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
      canvas.drawCircle(pos, radius * 1.7, glowPaint);

      canvas.drawCircle(pos, radius * 0.55, Paint()..color = obj.color);

      if (isSelected) {
        canvas.drawCircle(
          pos,
          radius + 7,
          Paint()
            ..color = const Color(0xFF7CE8FF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }

      final showLabel = isSelected || isInFocusedConst || obj.magnitude <= 1.5;
      if (showLabel) {
        final tp = TextPainter(
          text: TextSpan(
            text: obj.name,
            style: TextStyle(
              color: isSelected || isInFocusedConst
                  ? const Color(0xFF7CE8FF)
                  : Colors.white.withOpacity(0.88),
              fontSize: isSelected ? 12.5 : 11,
              fontWeight: isSelected || isInFocusedConst
                  ? FontWeight.w600
                  : FontWeight.w400,
              shadows: const [Shadow(color: Colors.black, blurRadius: 5)],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(pos.dx + radius + 6, pos.dy - tp.height * 0.5));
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
    final color = active ? const Color(0xFF7CE8FF) : Colors.white.withOpacity(0.55);

    return IgnorePointer(
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: active ? 42 : 34,
              height: active ? 42 : 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: active ? 1.5 : 1.0),
              ),
            ),
            Container(
              width: 4,
              height: 4,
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
        color: const Color(0xFF091021).withOpacity(0.78),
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: c),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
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

class _SelectedCard extends StatelessWidget {
  final CelestialObject object;
  final VoidCallback onClose;

  const _SelectedCard({
    required this.object,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassPill(
      radius: 22,
      padding: const EdgeInsets.all(16),
      borderColor: const Color(0xFF7CE8FF).withOpacity(0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: object.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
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
          const SizedBox(height: 4),
          Text(
            '${object.constellation}  ·  ${object.type}  ·  ${object.magnitude}m',
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF7CE8FF)),
          ),
          const SizedBox(height: 8),
          Text(
            object.description,
            style: TextStyle(
              fontSize: 13,
              height: 1.38,
              color: Colors.white.withOpacity(0.84),
            ),
          ),
        ],
      ),
    );
  }
}
