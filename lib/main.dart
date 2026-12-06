
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const DzTaxiApp());
}

class DzTaxiApp extends StatelessWidget {
  const DzTaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DZ TAXI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16A36A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
      ),
      home: const TaxiHome(),
    );
  }
}

class TaxiDriver {
  final String name;
  final String car;
  final String number;
  final double rating;
  final String plate;
  final int minutes;

  const TaxiDriver({
    required this.name,
    required this.car,
    required this.number,
    required this.rating,
    required this.plate,
    required this.minutes,
  });
}

const drivers = [
  TaxiDriver(
    name: 'Merdan',
    car: 'Toyota Camry',
    number: 'DZ 01 A 123',
    rating: 4.9,
    plate: '01 A 123',
    minutes: 4,
  ),
  TaxiDriver(
    name: 'Serdar',
    car: 'Chevrolet Cobalt',
    number: 'DZ 01 B 456',
    rating: 4.8,
    plate: '01 B 456',
    minutes: 6,
  ),
  TaxiDriver(
    name: 'Azat',
    car: 'Hyundai Sonata',
    number: 'DZ 01 C 789',
    rating: 5.0,
    plate: '01 C 789',
    minutes: 8,
  ),
];

class TaxiHome extends StatefulWidget {
  const TaxiHome({super.key});

  @override
  State<TaxiHome> createState() => _TaxiHomeState();
}

class _TaxiHomeState extends State<TaxiHome> {
  int page = 0;
  bool locating = false;
  String pickup = 'Ýerleşýän ýeriň kesgitlenmedi';
  String destination = '';
  String locationError = '';
  String fare = '';
  String? selectedCar;
  TaxiDriver? acceptedDriver;
  final destinationController = TextEditingController();
  final fareController = TextEditingController();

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
    getLocation();
  }

  @override
  void dispose() {
    destinationController.dispose();
    fareController.dispose();
    super.dispose();
  }

  Future<void> getLocation() async {
    setState(() {
      locating = true;
      locationError = '';
    });

    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        throw Exception('Telefonda GPS açyk däl.');
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Ýerleşýän ýeri kesgitlemäge rugsat gerek.');
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        pickup =
            'GPS: ${position.latitude.toStringAsFixed(5)}, '
            '${position.longitude.toStringAsFixed(5)}';
        locating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        locationError = e.toString().replaceFirst('Exception: ', '');
        locating = false;
      });
    }
  }

  void nextPage() {
    if (destination.trim().isEmpty) {
      message('Ilki barmaly ýeriňi saýla.');
      return;
    }

    setState(() => page = 1);
  }

  void searchDrivers() {
    if (fareController.text.trim().isEmpty ||
        int.tryParse(fareController.text.trim()) == null ||
        int.parse(fareController.text.trim()) <= 0) {
      message('Dogry bahany giriz.');
      return;
    }

    setState(() {
      fare = fareController.text.trim();
      page = 2;
      acceptedDriver = null;
    });
  }

  void acceptDriver(TaxiDriver driver) {
    setState(() {
      acceptedDriver = driver;
      page = 3;
    });
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'DZ TAXI',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        leading: page > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() => page--);
                },
              )
            : const Icon(Icons.local_taxi, color: Color(0xFF16A36A)),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: page,
          children: [
            destinationScreen(),
            fareScreen(),
            driversScreen(),
            acceptedScreen(),
          ],
        ),
      ),
    );
  }

  Widget destinationScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Nirä gitmek isleýärsiň?',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Barmaly ýeriňi saýla.',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.my_location, color: Color(0xFF16A36A)),
                    SizedBox(width: 10),
                    Text(
                      'Häzirki ýerleşýän ýeriň',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(pickup),
                if (locating)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: LinearProgressIndicator(),
                  ),
                if (locationError.isNotEmpty)
                  TextButton.icon(
                    onPressed: getLocation,
                    icon: const Icon(Icons.refresh),
                    label: const Text('GPS täzeden barla'),
                  ),
                const Divider(height: 25),
                const Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.red),
                    SizedBox(width: 10),
                    Text(
                      'Barmaly ýeriň',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: destinationController,
                  onChanged: (value) {
                    setState(() => destination = value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Meselem: Daşoguz merkez',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Daşoguz we töwerekleri',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...destinations
              .where((place) => place.toLowerCase().contains(
                    destination.toLowerCase(),
                  ))
              .map((place) => ListTile(
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF16A36A),
                    ),
                    title: Text(place),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      setState(() {
                        destination = place;
                        destinationController.text = place;
                      });
                    },
                  )),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: nextPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A36A),
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Dowam et',
                style: TextStyle(fontSize: 17),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget fareScreen() {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 25),
          const Text(
            'Bahany özüň teklip et',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Text('Barmaly ýeriň: $destination'),
          const SizedBox(height: 35),
          const Text(
            'Näçe manat tölemek isleýärsiň?',
            style: TextStyle(fontSize: 17),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: fareController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Meselem: 30',
              suffixText: 'TMT',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Awtoulag görnüşi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 12),
          ...['Economy', 'Comfort', 'Business'].map(
            (car) => Card(
              child: RadioListTile<String>(
                value: car,
                groupValue: selectedCar,
                title: Text(car),
                secondary: const Icon(Icons.directions_car),
                onChanged: (value) {
                  setState(() => selectedCar = value);
                },
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: searchDrivers,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A36A),
                foregroundColor: Colors.white,
              ),
              child: const Text('Sürüjileri gözle'),
            ),
          ),
        ],
      ),
    );
  }

  Widget driversScreen() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Sürüjiler',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text('Teklip eden bahaň: $fare TMT'),
        Text('Barmaly ýeriň: $destination'),
        const SizedBox(height: 20),
        ...drivers.map(
          (driver) => Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 27,
                        child: Icon(Icons.person, size: 30),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              driver.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(driver.car),
                            Text('★ ${driver.rating}'),
                          ],
                        ),
                      ),
                      Text('${driver.minutes} min'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => acceptDriver(driver),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A36A),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Sürüjiniň teklibini kabul et'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget acceptedScreen() {
    final driver = acceptedDriver;

    if (driver == null) {
      return const Center(child: Text('Sürüji saýlanmady.'));
    }

    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          const SizedBox(height: 30),
          const Icon(
            Icons.check_circle,
            color: Color(0xFF16A36A),
            size: 75,
          ),
          const SizedBox(height: 15),
          const Text(
            'Sürüji kabul etdi!',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 25),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(driver.name),
              subtitle: Text(driver.car),
              trailing: Text('★ ${driver.rating}'),
            ),
          ),
          const SizedBox(height: 15),
          Card(
            child: ListTile(
              leading: const Icon(Icons.directions_car),
              title: Text(driver.plate),
              subtitle: const Text('Awtoulag belgisi'),
            ),
          ),
          const SizedBox(height: 15),
          Text('Baha: $fare TMT'),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(driver: driver),
                  ),
                );
              },
              icon: const Icon(Icons.chat),
              label: const Text('Sürüji bilen habarlaş'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A36A),
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 15),
          TextButton(
            onPressed: () {
              setState(() {
                acceptedDriver = null;
                page = 0;
                destination = '';
                fareController.clear();
                destinationController.clear();
              });
            },
            child: const Text('Täze sargyt'),
          ),
        ],
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final TaxiDriver driver;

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
                    child: Text('Sürüjä habar ýazyp bilersiň.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: messages.length,
                    itemBuilder: (_, index) => Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A36A),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          messages[index],
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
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
                    icon: const Icon(
                      Icons.send,
                      color: Color(0xFF16A36A),
                    ),
                    onPressed: () {
                      if (controller.text.trim().isEmpty) return;
                      setState(() {
                        messages.add(controller.text.trim());
                        controller.clear();
                      });
                    },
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
