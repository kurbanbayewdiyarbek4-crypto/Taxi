
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const DzTaxiApp());
}

const Color green = Color(0xFF159B63);
const Color darkGreen = Color(0xFF123D2C);

class DzTaxiApp extends StatelessWidget {
  const DzTaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DZ TAXI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
      ),
      home: const TaxiHome(),
    );
  }
}

class Driver {
  final String name;
  final String car;
  final String plate;
  final double rating;
  final int price;
  final int minutes;

  const Driver({
    required this.name,
    required this.car,
    required this.plate,
    required this.rating,
    required this.price,
    required this.minutes,
  });
}

class TaxiHome extends StatefulWidget {
  const TaxiHome({super.key});

  @override
  State<TaxiHome> createState() => _TaxiHomeState();
}

class _TaxiHomeState extends State<TaxiHome> {
  int page = 0;
  int fare = 20;
  String service = 'Ekonom';
  String destination = '';
  String currentLocation = 'Ýerleşýän ýeriňiz';
  bool privateRide = true;
  bool loadingLocation = false;
  Driver? selectedDriver;

  final destinationController = TextEditingController();

  final List<String> places = [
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

  final List<Driver> drivers = const [
    Driver(
      name: 'Merdan',
      car: 'Toyota Camry',
      plate: '01 A 123',
      rating: 4.9,
      price: 35,
      minutes: 3,
    ),
    Driver(
      name: 'Serdar',
      car: 'Chevrolet Cobalt',
      plate: '01 B 456',
      rating: 4.8,
      price: 30,
      minutes: 5,
    ),
    Driver(
      name: 'Azat',
      car: 'Hyundai Sonata',
      plate: '01 C 789',
      rating: 5.0,
      price: 40,
      minutes: 7,
    ),
  ];

  @override
  void dispose() {
    destinationController.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> findMyLocation() async {
    setState(() => loadingLocation = true);

    try {
      final enabled =
          await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        message('GPS-i açmagyňyzy haýyş edýäris');
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        message('GPS rugsady berilmedi');
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      setState(() {
        currentLocation =
            '${position.latitude.toStringAsFixed(5)}, '
            '${position.longitude.toStringAsFixed(5)}';
      });
    } catch (_) {
      message('Ýerleşýän ýeri kesgitläp bolmady');
    } finally {
      if (mounted) {
        setState(() => loadingLocation = false);
      }
    }
  }

  void goTo(int value) {
    setState(() => page = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: page,
          children: [
            homePage(),
            farePage(),
            driversPage(),
            chatPage(),
          ],
        ),
      ),
    );
  }

  Widget homePage() {
    final query = destinationController.text.toLowerCase();

    final suggestions = places
        .where((place) => place.toLowerCase().contains(query))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: green,
                child: Icon(Icons.local_taxi, color: Colors.white),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DZ TAXI',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: darkGreen,
                      ),
                    ),
                    Text(
                      'Bahany siz teklip ediň',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.language, color: green),
              const SizedBox(width: 5),
              const Text('TM'),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              CustomPaint(
                painter: MapPainter(),
                child: const SizedBox.expand(),
              ),
              const Positioned(
                top: 20,
                left: 15,
                child: Chip(
                  avatar: Icon(Icons.location_city, color: green),
                  label: Text('DAŞOGUZ'),
                  backgroundColor: Colors.white,
                ),
              ),
              Positioned(
                top: 15,
                right: 15,
                child: FloatingActionButton.small(
                  heroTag: 'location',
                  backgroundColor: Colors.white,
                  onPressed: findMyLocation,
                  child: loadingLocation
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.my_location,
                          color: green,
                        ),
                ),
              ),
              const Center(
                child: Icon(
                  Icons.location_on,
                  color: green,
                  size: 45,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nirä gitmek isleýärsiňiz?',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.my_location,
                  color: green,
                ),
                title: const Text('Häzirki ýerleşýän ýeriňiz'),
                subtitle: Text(
                  currentLocation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextField(
                controller: destinationController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.location_on,
                    color: green,
                  ),
                  hintText: 'Barmaly ýeriňizi ýazyň',
                  filled: true,
                  fillColor: const Color(0xFFF1F5F2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (query.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: ListView(
                    children: suggestions.map((place) {
                      return ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.place,
                          color: green,
                        ),
                        title: Text(place),
                        onTap: () {
                          destinationController.text = place;
                          setState(() {});
                        },
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                  ),
                  onPressed: () {
                    if (destinationController.text.trim().isEmpty) {
                      message('Barmaly ýeriňizi saýlaň');
                      return;
                    }

                    destination =
                        destinationController.text.trim();
                    goTo(1);
                  },
                  child: const Text('Dowam et'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget farePage() {
    return pageLayout(
      title: 'Ýol hakyny teklip ediň',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          infoTile(Icons.location_on, 'Barmaly ýer', destination),
          const SizedBox(height: 20),
          const Text(
            'Ulag görnüşi',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: ['Ekonom', 'Komfort', 'Business'].map((item) {
              return ChoiceChip(
                label: Text(item),
                selected: service == item,
                selectedColor: const Color(0xFFD8F2E4),
                onSelected: (_) {
                  setState(() => service = item);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 30),
          const Center(
            child: Text(
              'Siziň teklip edýän bahanyňyz',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                onPressed: () {
                  setState(() {
                    if (fare > 10) fare -= 5;
                  });
                },
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 25),
              Text(
                '$fare TMT',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),
              const SizedBox(width: 25),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: green,
                ),
                onPressed: () => setState(() => fare += 5),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Diňe meniň üçin ulag'),
            subtitle: const Text(
              'Başga ýolagçylar goşulmasyn',
            ),
            value: privateRide,
            activeColor: green,
            onChanged: (value) {
              setState(() => privateRide = value);
            },
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: green,
              ),
              onPressed: () => goTo(2),
              child: const Text('Sürüjileri gözle'),
            ),
          ),
        ],
      ),
    );
  }

  Widget driversPage() {
    return pageLayout(
      title: 'Sürüjiler',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          infoTile(Icons.location_on, 'Ugur', destination),
          infoTile(Icons.payments, 'Teklip edilen baha', '$fare TMT'),
          const SizedBox(height: 10),
          const Text(
            'Synag sürüjileri',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: drivers.length,
              itemBuilder: (context, index) {
                final driver = drivers[index];

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 26,
                              backgroundColor: Color(0xFFDDF4E8),
                              child: Icon(
                                Icons.person,
                                color: green,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    driver.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                  Text(driver.car),
                                  Text(driver.plate),
                                  Text(
                                    '★ ${driver.rating} • ${driver.minutes} min',
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${driver.price} TMT',
                              style: const TextStyle(
                                color: green,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: green,
                            ),
                            onPressed: () {
                              setState(() {
                                selectedDriver = driver;
                                page = 3;
                              });
                              message(
                                'Bu diňe synag. Sürüjiniň hakyky kabul etmegi ýok.',
                              );
                            },
                            child: const Text('Synag profilini aç'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget chatPage() {
    return pageLayout(
      title: 'Habarlaşmak',
      child: Column(
        children: [
          if (selectedDriver != null)
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFDDF4E8),
                child: Icon(Icons.person, color: green),
              ),
              title: Text(selectedDriver!.name),
              subtitle: Text(selectedDriver!.car),
            ),
          const Divider(),
          const Expanded(
            child: Center(
              child: Text(
                'Hakyky sürüji kabul edenden soň söhbet açylar.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Habaryňyzy ýazyň',
              border: OutlineInputBorder(),
              suffixIcon: Icon(Icons.send, color: green),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              setState(() {
                selectedDriver = null;
                page = 0;
                destinationController.clear();
              });
            },
            child: const Text('Täze syýahat'),
          ),
        ],
      ),
    );
  }

  Widget pageLayout({
    required String title,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  if (page > 0) goTo(page - 1);
                },
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget infoTile(IconData icon, String title, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: green),
      title: Text(
        title,
        style: const TextStyle(color: Colors.grey),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          color: darkGreen,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE7EFE8),
    );

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 17
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paths = [
      Path()
        ..moveTo(0, size.height * .25)
        ..lineTo(size.width * .4, size.height * .4)
        ..lineTo(size.width, size.height * .2),
      Path()
        ..moveTo(0, size.height * .7)
        ..lineTo(size.width * .4, size.height * .55)
        ..lineTo(size.width, size.height * .8),
      Path()
        ..moveTo(size.width * .3, 0)
        ..lineTo(size.width * .45, size.height),
      Path()
        ..moveTo(size.width * .8, 0)
        ..lineTo(size.width * .65, size.height),
    ];

    for (final path in paths) {
      canvas.drawPath(path, road);
    }

    final route = Paint()
      ..color = green
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final routePath = Path()
      ..moveTo(size.width * .25, size.height * .75)
      ..lineTo(size.width * .45, size.height * .55)
      ..lineTo(size.width * .7, size.height * .35);

    canvas.drawPath(routePath, route);

    final painter = TextPainter(
      text: const TextSpan(
        text: 'DAŞOGUZ',
        style: TextStyle(
          color: Color(0xFF6B8270),
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    painter.layout();
    painter.paint(
      canvas,
      Offset(size.width * .35, size.height * .12),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
