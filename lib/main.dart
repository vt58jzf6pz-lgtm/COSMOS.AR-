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
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF040711),
      ),
      home: const SkyViewScreen(),
    );
  }
}

class CelestialObject {
  final String name;
  final String type;
  final double ra; // Прямое восхождение (в часах 0..24)
  final double dec; // Склонение (в градусах -90..+90)
  final double magnitude; // Звездная величина
  final Color color;
  final String distance;
  final String description;

  const CelestialObject({
    required this.name,
    required this.type,
    required this.ra,
    required this.dec,
    required this.magnitude,
    required this.color,
    required this.distance,
    required this.description,
  });
}

// Каталог ярких звезд, туманностей и объектов глубокого космоса
const List<CelestialObject> skyCatalog = [
  CelestialObject(
    name: 'Сириус',
    type: 'Звезда (α Большого Пса)',
    ra: 6.752,
    dec: -16.716,
    magnitude: -1.46,
    color: Color(0xFFAAD4FF),
    distance: '8.6 световых лет',
    description: 'Ярчайшая звезда ночного неба. Светит в 25 раз сильнее Солнца.',
  ),
  CelestialObject(
    name: 'Бетельгейзе',
    type: 'Красный сверхгигант (α Ориона)',
    ra: 5.919,
    dec: 7.407,
    magnitude: 0.42,
    color: Color(0xFFFF8C5A),
    distance: '548 световых лет',
    description: 'Один из крупнейших известных сверхгигантов. Левое плечо Ориона.',
  ),
  CelestialObject(
    name: 'Ригель',
    type: 'Голубой сверхгигант (β Ориона)',
    ra: 5.242,
    dec: -8.201,
    magnitude: 0.13,
    color: Color(0xFF9BC4FF),
    distance: '863 световых года',
    description: 'Ярчайшая звезда в созвездии Ориона, светимость выше солнечной в 120 000 раз.',
  ),
  CelestialObject(
    name: 'Туманность Ориона (M42)',
    type: 'Эмиссионная туманность',
    ra: 5.588,
    dec: -5.391,
    magnitude: 4.0,
    color: Color(0xFFE07BFF),
    distance: '1 344 световых года',
    description: 'Ближайшая к Земле область активного звездообразования. Видна в бинокль и телескоп.',
  ),
  CelestialObject(
    name: 'Галактика Андромеды (M31)',
    type: 'Спиральная галактика',
    ra: 0.712,
    dec: 41.269,
    magnitude: 3.44,
    color: Color(0xFFFFE6B8),
    distance: '2.537 млн световых лет',
    description: 'Ближайшая к Млечному Пути большая галактика, содержащая около триллиона звезд.',
  ),
  CelestialObject(
    name: 'Полярная звезда',
    type: 'Сверхгигант (α Малой Медведицы)',
    ra: 2.530,
    dec: 89.264,
    magnitude: 1.98,
    color: Color(0xFFFFF4D2),
    distance: '433 световых года',
    description: 'Находится менее чем в 1° от Северного полюса мира и указывает направление на север.',
  ),
  CelestialObject(
    name: 'Вега',
    type: 'Звезда (α Лиры)',
    ra: 18.615,
    dec: 38.783,
    magnitude: 0.03,
    color: Color(0xFFBCE0FF),
    distance: '25 световых лет',
    description: 'Пятая по яркости звезда ночного неба и вершина Летне-осеннего треугольника.',
  ),
  CelestialObject(
    name: 'Альтаир',
    type: 'Звезда (α Орла)',
    ra: 19.846,
    dec: 8.868,
    magnitude: 0.76,
    color: Color(0xFFE8F1FF),
    distance: '16.7 световых лет',
    description: 'Быстро вращающаяся звезда главной последовательности, сплюснутая у полюсов.',
  ),
  CelestialObject(
    name: 'Денеб',
    type: 'Белый сверхгигант (α Лебедя)',
    ra: 20.690,
    dec: 45.280,
    magnitude: 1.25,
    color: Color(0xFFD6E9FF),
    distance: '2 615 световых лет',
    description: 'Одна из самых мощных по светимости звезд, видимых невооруженным глазом.',
  ),
  CelestialObject(
    name: 'Плеяды (M45)',
    type: 'Рассеянное звездное скопление',
    ra: 3.790,
    dec: 24.116,
    magnitude: 1.6,
    color: Color(0xFF7CB8FF),
    distance: '444 световых года',
    description: 'Скопление горячих голубых звезд в созвездии Тельца («Семь Сестер»).',
  ),
  CelestialObject(
    name: 'Альдебаран',
    type: 'Оранжевый гигант (α Тельца)',
    ra: 4.598,
    dec: 16.509,
    magnitude: 0.85,
    color: Color(0xFFFFA559),
    distance: '65 световых лет',
    description: 'Ярчайшая звезда в созвездии Тельца, «глаз» небесного быка.',
  ),
  CelestialObject(
    name: 'Капелла',
    type: 'Кратная звезда (α Возничего)',
    ra: 5.278,
    dec: 45.998,
    magnitude: 0.08,
    color: Color(0xFFFFE599),
    distance: '42.9 световых года',
    description: 'Шестая по яркости звезда неба, система из четырех звезд.',
  ),
  CelestialObject(
    name: 'Арктур',
    type: 'Красный гигант (α Волопаса)',
    ra: 14.261,
    dec: 19.182,
    magnitude: -0.05,
    color: Color(0xFFFFB469),
    distance: '36.7 световых лет',
    description: 'Ярчайшая звезда Северного полушария неба.',
  ),
];

class ProjectedObject {
  final CelestialObject object;
  final Offset screenPos;
  final double altitude;
  final double azimuth;

  ProjectedObject({
    required this.object,
    required this.screenPos,
    required this.altitude,
    required this.azimuth,
  });
}

class SkyViewScreen extends StatefulWidget {
  const SkyViewScreen({super.key});

  @override
  State<SkyViewScreen> createState() => _SkyViewScreenState();
}

class _SkyViewScreenState extends State<SkyViewScreen> with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  bool _arEnabled = false;
  bool _nightMode = false; // Красный фильтр ночного зрения для сохранения адаптации глаз
  bool _showGrid = true;

  // Координаты наблюдателя (по умолчанию 42.98° с.ш., 47.50° в.д., обновляются по GPS)
  double _latitude = 42.98;
  double _longitude = 47.50;

  // Углы ориентации устройства (сглаженные)
  double _azimuth = 180.0; // 0 = Север, 90 = Восток, 180 = Юг, 270 = Запад
  double _pitch = 35.0; // Высота над горизонтом (-90..+90)
  double _fov = 65.0; // Угол обзора камеры/экрана (зум)

  // Векторы датчиков
  List<double> _accel = [0, 9.8, 0];
  List<double> _magnet = [0, 0, 0];

  StreamSubscription? _accelSub;
  StreamSubscription? _magnetSub;
  Timer? _renderTimer;

  CelestialObject? _selectedObject;
  List<ProjectedObject> _visibleObjects = [];
  late final List<_BackgroundStar> _bgStars;

  @override
  void initState() {
    super.initState();
    _bgStars = _generateBackgroundStars(320);
    _initPermissionsAndSensors();
  }

  List<_BackgroundStar> _generateBackgroundStars(int count) {
    final rng = math.Random(42);
    return List.generate(count, (i) {
      return _BackgroundStar(
        ra: rng.nextDouble() * 24.0,
        dec: (math.asin(2 * rng.nextDouble() - 1) * 180 / math.pi),
        size: rng.nextDouble() * 1.6 + 0.5,
        opacity: rng.nextDouble() * 0.6 + 0.25,
      );
    });
  }

  Future<void> _initPermissionsAndSensors() async {
    await [
      Permission.camera,
      Permission.locationWhenInUse,
    ].request();

    // Получаем реальную геопозицию для точного расчета неба
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );
      if (mounted) {
        setState(() {
          _latitude = pos.latitude;
          _longitude = pos.longitude;
        });
      }
    } catch (_) {}

    // Инициализация камеры
    if (cameras.isNotEmpty) {
      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      try {
        await _cameraController!.initialize();
      } catch (_) {}
    }

    // Сглаженное чтение акселерометра и магнитометра
    const double alpha = 0.14; // Коэффициент плавности (меньше = плавнее)
    _accelSub = accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((e) {
      _accel[0] = _accel[0] + alpha * (e.x - _accel[0]);
      _accel[1] = _accel[1] + alpha * (e.y - _accel[1]);
      _accel[2] = _accel[2] + alpha * (e.z - _accel[2]);
      _updateOrientation();
    });

    _magnetSub = magnetometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((e) {
      _magnet[0] = _magnet[0] + alpha * (e.x - _magnet[0]);
      _magnet[1] = _magnet[1] + alpha * (e.y - _magnet[1]);
      _magnet[2] = _magnet[2] + alpha * (e.z - _magnet[2]);
    });

    _renderTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (mounted) setState(() {});
    });
  }

  void _updateOrientation() {
    final ax = _accel[0], ay = _accel[1], az = _accel[2];
    final mx = _magnet[0], my = _magnet[1], mz = _magnet[2];

    final normA = math.sqrt(ax * ax + ay * ay + az * az);
    if (normA < 0.1) return;

    // Угол наклона телефона вверх/вниз (куда смотрит задняя камера)
    final pitchRad = math.asin((-az / normA).clamp(-1.0, 1.0));
    final newPitch = (pitchRad * 180 / math.pi).clamp(-89.0, 89.0);

    // Вычисление магнитного азимута с компенсацией наклона
    final hx = my * az - mz * ay;
    final hy = mz * ax - mx * az;
    final hz = mx * ay - my * ax;
    final normH = math.sqrt(hx * hx + hy * hy + hz * hz);

    double newAzimuth = _azimuth;
    if (normH > 0.1) {
      final rx = hx / normH;
      final ry = hy / normH;
      final rz = hz / normH;

      final ux = ay * rz - az * ry;
      final uy = az * rx - ax * rz;
      final uz = ax * ry - ay * rx;

      // Вектор взгляда задней камеры в системе координат устройства: (0, 0, -1)
      final camNorth = -uz;
      final camEast = -rz;
      double azDeg = math.atan2(camEast, camNorth) * 180 / math.pi;
      if (azDeg < 0) azDeg += 360.0;

      // Плавная интерполяция через переход 360 -> 0
      double diff = azDeg - _azimuth;
      if (diff > 180) diff -= 360;
      if (diff < -180) diff += 360;
      newAzimuth = (_azimuth + diff * 0.15) % 360.0;
      if (newAzimuth < 0) newAzimuth += 360.0;
    }

    _pitch = _pitch + 0.18 * (newPitch - _pitch);
    _azimuth = newAzimuth;
  }

  // Астрономический перевод экваториальных координат (RA, Dec) в горизонтальные (Az, Alt)
  (double az, double alt) _equatorialToHorizontal(double raHours, double decDeg) {
    final now = DateTime.now().toUtc();
    final jd = now.millisecondsSinceEpoch / 86400000.0 + 2440587.5;
    final d = jd - 2451545.0;

    // Местное звездное время (LST)
    double gmst = (18.697374558 + 24.06570982441908 * d) % 24.0;
    if (gmst < 0) gmst += 24.0;
    final lst = (gmst + _longitude / 15.0) % 24.0;

    // Часовой угол
    final haRad = ((lst - raHours) * 15.0) * math.pi / 180.0;
    final decRad = decDeg * math.pi / 180.0;
    final latRad = _latitude * math.pi / 180.0;

    final sinAlt = math.sin(decRad) * math.sin(latRad) +
        math.cos(decRad) * math.cos(latRad) * math.cos(haRad);
    final altRad = math.asin(sinAlt.clamp(-1.0, 1.0));

    final cosAz = (math.sin(decRad) - math.sin(altRad) * math.sin(latRad)) /
        (math.cos(altRad) * math.cos(latRad) + 1e-9);
    double azRad = math.acos(cosAz.clamp(-1.0, 1.0));
    if (math.sin(haRad) > 0) {
      azRad = 2 * math.pi - azRad;
    }

    return (azRad * 180.0 / math.pi, altRad * 180.0 / math.pi);
  }

  // Проекция небесной сферы на экран смартфона
  Offset? _projectToScreen(double objAz, double objAlt, Size size) {
    double dAz = objAz - _azimuth;
    if (dAz > 180) dAz -= 360;
    if (dAz < -180) dAz += 360;

    final dAlt = objAlt - _pitch;

    // Отсекаем объекты за пределами поля зрения
    if (dAz.abs() > _fov * 0.9 || dAlt.abs() > _fov * 1.2) return null;

    final pxPerDeg = size.width / _fov;
    final x = size.width / 2 + dAz * math.cos(_pitch * math.pi / 180.0) * pxPerDeg;
    final y = size.height / 2 - dAlt * pxPerDeg;

    if (x < -40 || x > size.width + 40 || y < -40 || y > size.height + 40) {
      return null;
    }
    return Offset(x, y);
  }

  void _handleTap(TapDownDetails details, Size size) {
    final tapPos = details.localPosition;
    CelestialObject? closest;
    double minDist = 42.0; // Радиус попадания пальцем

    for (final proj in _visibleObjects) {
      final dist = (proj.screenPos - tapPos).distance;
      if (dist < minDist) {
        minDist = dist;
        closest = proj.object;
      }
    }

    setState(() {
      _selectedObject = closest;
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _magnetSub?.cancel();
    _renderTimer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Пересчитываем видимые объекты
    final List<ProjectedObject> projected = [];
    for (final obj in skyCatalog) {
      final (az, alt) = _equatorialToHorizontal(obj.ra, obj.dec);
      final pos = _projectToScreen(az, alt, size);
      if (pos != null) {
        projected.add(ProjectedObject(
          object: obj,
          screenPos: pos,
          altitude: alt,
          azimuth: az,
        ));
      }
    }
    _visibleObjects = projected;

    return Scaffold(
      body: GestureDetector(
        onTapDown: (details) => _handleTap(details, size),
        onPanUpdate: (details) {
          // Ручной свайп по небу, если хочется осмотреться пальцем
          setState(() {
            _azimuth = (_azimuth - details.delta.dx * 0.25) % 360;
            if (_azimuth < 0) _azimuth += 360;
            _pitch = (_pitch + details.delta.dy * 0.25).clamp(-89.0, 89.0);
          });
        },
        onScaleUpdate: (details) {
          if (details.scale != 1.0) {
            setState(() {
              _fov = (_fov / math.pow(details.scale, 0.08)).clamp(20.0, 95.0);
            });
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Фон: либо живая камера (AR), либо глубокое ночное небо Stellarium
            if (_arEnabled &&
                _cameraController != null &&
                _cameraController!.value.isInitialized)
              CameraPreview(_cameraController!)
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF02040A),
                      Color(0xFF071126),
                      Color(0xFF0E1D3B),
                    ],
                  ),
                ),
              ),

            // 2. Слой звездного неба, сетки и меток
            CustomPaint(
              painter: _SkyPainter(
                visibleObjects: projected,
                bgStars: _bgStars,
                azimuth: _azimuth,
                pitch: _pitch,
                fov: _fov,
                showGrid: _showGrid,
                arMode: _arEnabled,
                selectedObject: _selectedObject,
                equatorialToHorizontal: _equatorialToHorizontal,
                projectToScreen: (az, alt) => _projectToScreen(az, alt, size),
              ),
            ),

            // 3. Прицел по центру экрана (показывает, на что наведена камера)
            Center(
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.cyanAccent.withOpacity(0.45),
                    width: 1.2,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Colors.cyanAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),

            // 4. Верхняя панель телеметрии (Азимут / Высота)
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Text(
                    'Азимут ${_azimuth.toStringAsFixed(0)}° (${_cardinalDirection(_azimuth)})  •  Высота ${_pitch.toStringAsFixed(0)}°',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ),

            // 5. Карточка информации о выбранном объекте (как в Stellarium)
            if (_selectedObject != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 96,
                child: _ObjectInfoCard(
                  object: _selectedObject!,
                  onClose: () => setState(() => _selectedObject = null),
                ),
              ),

            // 6. Нижняя панель управления (AR Камера, Сетка, Ночной режим)
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A1020).withOpacity(0.85),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ControlButton(
                      icon: _arEnabled ? Icons.videocam : Icons.videocam_off,
                      label: 'AR Камера',
                      active: _arEnabled,
                      onTap: () {
                        setState(() => _arEnabled = !_arEnabled);
                      },
                    ),
                    _ControlButton(
                      icon: Icons.grid_on_rounded,
                      label: 'Сетка',
                      active: _showGrid,
                      onTap: () {
                        setState(() => _showGrid = !_showGrid);
                      },
                    ),
                    _ControlButton(
                      icon: Icons.remove_red_eye_outlined,
                      label: 'Ночь',
                      active: _nightMode,
                      activeColor: Colors.redAccent,
                      onTap: () {
                        setState(() => _nightMode = !_nightMode);
                      },
                    ),
                  ],
                ),
              ),
            ),

            // 7. Красный светофильтр ночного режима (для астрономических наблюдений)
            if (_nightMode)
              IgnorePointer(
                child: Container(
                  color: Colors.red.withOpacity(0.28),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _cardinalDirection(double az) {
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

class _BackgroundStar {
  final double ra;
  final double dec;
  final double size;
  final double opacity;

  _BackgroundStar({
    required this.ra,
    required this.dec,
    required this.size,
    required this.opacity,
  });
}

class _SkyPainter extends CustomPainter {
  final List<ProjectedObject> visibleObjects;
  final List<_BackgroundStar> bgStars;
  final double azimuth;
  final double pitch;
  final double fov;
  final bool showGrid;
  final bool arMode;
  final CelestialObject? selectedObject;
  final (double, double) Function(double ra, double dec) equatorialToHorizontal;
  final Offset? Function(double az, double alt) projectToScreen;

  _SkyPainter({
    required this.visibleObjects,
    required this.bgStars,
    required this.azimuth,
    required this.pitch,
    required this.fov,
    required this.showGrid,
    required this.arMode,
    required this.selectedObject,
    required this.equatorialToHorizontal,
    required this.projectToScreen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Линия горизонта
    final horizonPos = projectToScreen(azimuth, 0);
    if (horizonPos != null) {
      final horizonPaint = Paint()
        ..color = Colors.tealAccent.withOpacity(0.35)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(0, horizonPos.dy),
        Offset(size.width, horizonPos.dy),
        horizonPaint,
      );

      if (!arMode && horizonPos.dy < size.height) {
        final groundPaint = Paint()
          ..color = const Color(0xFF03070D).withOpacity(0.82);
        canvas.drawRect(
          Rect.fromLTWH(0, horizonPos.dy, size.width, size.height - horizonPos.dy),
          groundPaint,
        );
      }
    }

    // Азимутальная сетка
    if (showGrid) {
      final gridPaint = Paint()
        ..color = Colors.white.withOpacity(0.08)
        ..strokeWidth = 0.8;

      for (int alt = -60; alt <= 80; alt += 20) {
        final p = projectToScreen(azimuth, alt.toDouble());
        if (p != null) {
          canvas.drawLine(Offset(0, p.dy), Offset(size.width, p.dy), gridPaint);
        }
      }
    }

    // Фоновые звезды (скрываем в AR, чтобы не перекрывать реальное небо)
    if (!arMode) {
      final starPaint = Paint();
      for (final s in bgStars) {
        final (az, alt) = equatorialToHorizontal(s.ra, s.dec);
        if (alt < 0) continue;
        final pos = projectToScreen(az, alt);
        if (pos != null) {
          starPaint.color = Colors.white.withOpacity(s.opacity);
          canvas.drawCircle(pos, s.size, starPaint);
        }
      }
    }

    // Основные объекты каталога
    for (final item in visibleObjects) {
      final obj = item.object;
      final pos = item.screenPos;
      final isSelected = selectedObject?.name == obj.name;

      // Свечение звезды
      final glowRadius = (6.5 - obj.magnitude).clamp(3.0, 12.0);
      final glowPaint = Paint()
        ..color = obj.color.withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(pos, glowRadius, glowPaint);

      // Ядро звезды
      final corePaint = Paint()..color = obj.color;
      canvas.drawCircle(pos, glowRadius * 0.45, corePaint);

      // Кольцо выделения, если объект выбран
      if (isSelected) {
        final selPaint = Paint()
          ..color = Colors.cyanAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawCircle(pos, glowRadius + 7, selPaint);
      }

      // Подпись объекта
      final textPainter = TextPainter(
        text: TextSpan(
          text: obj.name,
          style: TextStyle(
            color: isSelected ? Colors.cyanAccent : Colors.white.withOpacity(0.9),
            fontSize: isSelected ? 13 : 11.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            shadows: const [
              Shadow(color: Colors.black, blurRadius: 4),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(canvas, Offset(pos.dx + 10, pos.dy - 7));
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) => true;
}

class _ObjectInfoCard extends StatelessWidget {
  final CelestialObject object;
  final VoidCallback onClose;

  const _ObjectInfoCard({
    required this.object,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0C1428).withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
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
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${object.type}  •  Блеск: ${object.magnitude}m  •  ${object.distance}',
            style: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(
            object.description,
            style: const TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.active,
    this.activeColor = Colors.cyanAccent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : Colors.white60;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
