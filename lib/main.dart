
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() => runApp(const DzTaxiApp());

const green = Color(0xFF16A36A);
const dark = Color(0xFF10251D);
const bg = Color(0xFFF4F7F5);

class DzTaxiApp extends StatelessWidget {
  const DzTaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DZ TAXI',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        fontFamily: 'Roboto',
      ),
      home: const TaxiHome(),
    );
  }
}

class Driver {
  final String name;
  final String car;
  final String plate;
  final String image;
  final double rating;
  final int minutes;
  final int price;

  const Driver(this.name, this.car, this.plate, this.image,
      this.rating, this.minutes, this.price);
}

const demoDrivers = [
  Driver('Merdan', 'Toyota Camry', '01 A 123',
      'M', 4.9, 3, 35),
  Driver('Serdar', 'Chevrolet Cobalt', '01 B 456',
      'S', 4.8, 5, 30),
  Driver('Azat', 'Hyundai Sonata', '01 C 789',
      'A', 5.0, 7, 40),
];

class TaxiHome extends StatefulWidget {
  const TaxiHome({super.key});

  @override
  State<TaxiHome> createState() => _TaxiHomeState();
}

class _TaxiHomeState extends State<TaxiHome> {
  int page = 0;
  String pickup = 'Ýerleşýän ýeriňi kesgitle';
  String destination = '';
  String carType = 'Economy';
  int fare = 30;
  bool locating = false;
  String gpsError = '';
  Driver? selectedDriver;

  final destinationController = TextEditingController();
  final destinations = [
    'Daşoguz şäher merkezi',
    'Ruhubelent',
    'Görogly',
    'Gubadag',
    'Boldumsaz',
    'Köneürgenç',
    'Şabat',
    'Akdepe',
    'Türkmenbaşy köçesi',
    'Garaşsyzlyk köçesi',
  ];

  @override
  void initState() {
    super.initState();
    locate();
  }

  @override
  void dispose() {
    destinationController.dispose();
    super.dispose();
  }

  Future<void> locate() async {
    setState(() {
      locating = true;
      gpsError = '';
    });

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('GPS açyk däl');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('GPS rugsady gerek');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;
      setState(() {
        pickup =
            '${position.latitude.toStringAsFixed(5)}, '
            '${position.longitude.toStringAsFixed(5)}';
        locating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        gpsError = e.toString().replaceFirst('Exception: ', '');
        locating = false;
      });
    }
  }

  void notify(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void chooseDestination(String value) {
    setState(() {
      destination = value;
      destinationController.text = value;
    });
  }

  void findDrivers() {
    if (destination.trim().isEmpty) {
      notify('Barmaly ýeriňi saýla.');
      return;
    }
    setState(() => page = 1);
  }

  void openChat(Driver driver) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(driver: driver),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: page,
          children: [
            mapScreen(),
            rideScreen(),
            driverScreen(),
            acceptedScreen(),
          ],
        ),
      ),
    );
  }

  Widget mapScreen() {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: MapPainter(),
          ),
        ),

        Positioned(
          top: 15,
          left: 18,
          right: 18,
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: dark,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.local_taxi,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DZ TAXI',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    'Ýoluň rahat bolsun',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  onPressed: () => notify('Profil soňky tapgyrda goşular'),
                  icon: const Icon(Icons.person_outline),
                ),
              ),
            ],
          ),
        ),

        Positioned(
          right: 18,
          bottom: 350,
          child: FloatingActionButton.small(
            heroTag: 'gps',
            backgroundColor: Colors.white,
            foregroundColor: green,
            onPressed: locate,
            child: locating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
          ),
        ),

        Positioned(
          left: 18,
          right: 18,
          bottom: 18,
          child: Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(27),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.12),
                  blurRadius: 25,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Nirä gitmek isleýärsiň?',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    const Icon(Icons.my_location,
                        color: green, size: 21),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        pickup,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    if (locating)
                      const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                            strokeWidth: 2),
                      ),
                  ],
                ),

                if (gpsError.isNotEmpty)
                  TextButton(
                    onPressed: locate,
                    child: Text('$gpsError • Gaýtadan synanyş'),
                  ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 13),
                  child: Divider(height: 1),
                ),

                TextField(
                  controller: destinationController,
                  onChanged: (v) => setState(() => destination = v),
                  decoration: InputDecoration(
                    hintText: 'Barmaly ýeriňi ýaz...',
                    prefixIcon: const Icon(
                      Icons.location_on,
                      color: green,
                    ),
                    filled: true,
                    fillColor: bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                if (destinationController.text.isNotEmpty)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 135),
                    child: ListView(
                      shrinkWrap: true,
                      children: destinations
                          .where((e) => e.toLowerCase().contains(
                              destination.toLowerCase()))
                          .map((e) => ListTile(
                                dense: true,
                                leading: const Icon(
                                  Icons.place_outlined,
                                  color: green,
                                ),
                                title: Text(e),
                                onTap: () => chooseDestination(e),
                              ))
                          .toList(),
                    ),
                  ),

                const SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: findDrivers,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Syýahaty başla',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget rideScreen() {
    return Column(
      children: [
        header('Syýahat sazlamalary', () {
          setState(() => page = 0);
        }),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(19),
            children: [
              const Text(
                'Barmaly ýeriň',
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                destination,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Awtoulag görnüşini saýla',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 13),
              carCard('Economy', 'Ykdysady', Icons.directions_car,
                  'Amatly we tygşytly'),
              carCard('Comfort', 'Rahat', Icons.airline_seat_recline_extra,
                  'Has rahat syýahat'),
              carCard('Business', 'Business', Icons.star_outline,
                  'Ýokary derejeli hyzmat'),
              const SizedBox(height: 25),
              const Text(
                'Öz bahaňy teklip et',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton.filledTonal(
                      onPressed: () {
                        if (fare > 10) setState(() => fare -= 5);
                      },
                      icon: const Icon(Icons.remove),
                    ),
                    Column(
                      children: [
                        Text(
                          '$fare TMT',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: green,
                          ),
                        ),
                        const Text('Seniň teklip edýän bahaň'),
                      ],
                    ),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: green,
                      ),
                      onPressed: () => setState(() => fare += 5),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: () => setState(() => page = 2),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Sürüjileri gözle',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget carCard(
      String id, String title, IconData icon, String subtitle) {
    final active = carType == id;
    return GestureDetector(
      onTap: () => setState(() => carType = id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE2F5EB) : Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: active ? green : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 34, color: green),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Icon(
              active ? Icons.check_circle : Icons.circle_outlined,
              color: green,
            ),
          ],
        ),
      ),
    );
  }

  Widget driverScreen() {
    final filtered = demoDrivers
        .where((d) => d.price <= fare + 10)
        .toList();

    return Column(
      children: [
        header('Sürüjileri saýla', () {
          setState(() => page = 1);
        }),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F5EB),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: green),
                const SizedBox(width: 9),
                Expanded(child: Text(destination)),
                Text(
                  '$fare TMT',
                  style: const TextStyle(
                    color: green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text('Häzirlikçe sürüji teklibi ýok.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final d = filtered[i];
                    return driverCard(d);
                  },
                ),
        ),
      ],
    );
  }

  Widget driverCard(Driver d) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: const Color(0xFFE2F5EB),
                child: Text(
                  d.image,
                  style: const TextStyle(
                    color: green,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.name,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold)),
                    Text(d.car,
                        style: const TextStyle(color: Colors.grey)),
                    Text('★ ${d.rating} • ${d.minutes} minut',
                        style: const TextStyle(
                            color: Colors.orange, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    '${d.price} TMT',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: green,
                    ),
                  ),
                  const Text('Sürüjiniň bahasy',
                      style: TextStyle(fontSize: 10)),
                ],
              ),
            ],
          ),
          const Divider(height: 25),
          Row(
            children: [
              Expanded(
                child: Text(
                  d.price == fare ? 'Bahanyň bilen ylalaşýar' :
                  'Başga baha teklip edýär',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    selectedDriver = d;
                    page = 3;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Saýla'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget acceptedScreen() {
    final d = selectedDriver;
    if (d == null) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFE2F5EB),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle,
                color: green, size: 55),
          ),
          const SizedBox(height: 20),
          const Text(
            'Sürüji saýlandy!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Bu häzirlikçe synag görnüşindäki saýlawdyr.',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: const Color(0xFFE2F5EB),
                  child: Text(
                    d.image,
                    style: const TextStyle(
                      color: green,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(d.name,
                    style: const TextStyle(
                        fontSize: 21, fontWeight: FontWeight.bold)),
                Text(d.car),
                Text('★ ${d.rating}'),
                const Divider(height: 30),
                infoRow('Awtoulag belgisi', d.plate),
                infoRow('Barmaly ýer', destination),
                infoRow('Sürüjiniň bahasy', '${d.price} TMT'),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () => openChat(d),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Sürüji bilen çat'),
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                selectedDriver = null;
                destination = '';
                destinationController.clear();
                page = 0;
              });
            },
            child: const Text('Täze syýahat'),
          ),
        ],
      ),
    );
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: const TextStyle(color: Colors.grey)),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget header(String title, VoidCallback back) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      child: Row(
        children: [
          IconButton(
            onPressed: back,
            icon: const Icon(Icons.arrow_back),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Driver driver;
  const ChatScreen({super.key, required this.driver});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final messages = <String>[];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.driver.name),
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Text('Habarlaşma başla'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: messages.length,
                    itemBuilder: (_, i) => Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: green,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          messages[i],
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'Habar ýaz...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      if (controller.text.trim().isEmpty) return;
                      setState(() {
                        messages.add(controller.text.trim());
                        controller.clear();
                      });
                    },
                    icon: const Icon(Icons.send, color: green),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFE8EFE9);
    canvas.drawRect(Offset.zero & size, background);

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final smallRoad = Paint()
      ..color = const Color(0xFFD4E0D7)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final random = math.Random(8);

    for (int i = 0; i < 13; i++) {
      final y = i * 75.0 - 80;
      final path = Path()
        ..moveTo(-20, y)
        ..cubicTo(size.width * .3, y - 45,
            size.width * .65, y + 55, size.width + 30, y - 10);
      canvas.drawPath(path, road);
    }

    for (int i = 0; i < 8; i++) {
      final x = i * 75.0 - 30;
      final path = Path()
        ..moveTo(x, -20)
        ..cubicTo(x + 35, size.height * .3,
            x - 30, size.height * .7, x + 25, size.height + 20);
      canvas.drawPath(path, road);
    }

    for (int i = 0; i < 30; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawCircle(
        Offset(x, y),
        8 + random.nextDouble() * 12,
        Paint()..color = const Color(0xFFD9E9DC),
      );
    }

    final route = Path()
      ..moveTo(size.width * .35, size.height * .42)
      ..cubicTo(size.width * .5, size.height * .35,
          size.width * .45, size.height * .6,
          size.width * .68, size.height * .57);

    canvas.drawPath(
      route,
      Paint()
        ..color = green
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final pin = Offset(size.width * .35, size.height * .42);
    canvas.drawCircle(pin, 17, Paint()..color = green);
    canvas.drawCircle(pin, 7, Paint()..color = Colors.white);

    final destination = Offset(size.width * .68, size.height * .57);
    canvas.drawCircle(destination, 16, Paint()..color = Colors.red);
    canvas.drawCircle(destination, 6, Paint()..color = Colors.white);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'DAŞOGUZ',
        style: TextStyle(
          color: Color(0xFF52675A),
          fontSize: 14,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(size.width * .25, size.height * .23),
    );
  }

  @override
  bool shouldRepaint(covariant MapPainter oldDelegate) => false;
}
