
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const DzTaxiApp());
}

const green = Color(0xFF087F45);
const darkGreen = Color(0xFF064D30);
const cityPhoto =
    'https://i0.wp.com/arzuw.news/wp-content/uploads/2022/03/dashoguz.jpg?fit=1341%2C768&ssl=1';

class DzTaxiApp extends StatelessWidget {
  const DzTaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DZ TAXI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF5F7F5),
        fontFamily: 'Roboto',
      ),
      home: const WelcomePage(),
    );
  }
}

// 1. WELCOME SCREEN

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            cityPhoto,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: darkGreen,
              child: const Center(
                child: Icon(Icons.location_city,
                    size: 100, color: Colors.white),
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.48)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  const Icon(Icons.local_taxi,
                      color: Colors.white, size: 65),
                  const SizedBox(height: 12),
                  const Text(
                    'DZ TAXI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                  const Text(
                    'Bahany siz teklip ediň,\nrahatyny biz görkezeli.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      height: 1.5,
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginPage(),
                          ),
                        );
                      },
                      child: const Text(
                        'Başlamak',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 2. LOGIN SCREEN

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phone = TextEditingController();

  @override
  void dispose() {
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ulgama giriş')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 35),
            const Icon(Icons.local_taxi, size: 65, color: green),
            const SizedBox(height: 25),
            const Text(
              'Hoş geldiňiz!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('Telefon belgiňizi giriziň'),
            const SizedBox(height: 25),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                prefixText: '+993 ',
                labelText: 'Telefon belgisi',
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: () {
                  if (phone.text.trim().length < 6) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Telefon belgisini giriziň')),
                    );
                    return;
                  }
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TaxiHome(),
                    ),
                    (route) => false,
                  );
                },
                child: const Text('Dowam etmek'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 3. MAIN MAP AND DESTINATION

class TaxiHome extends StatefulWidget {
  const TaxiHome({super.key});

  @override
  State<TaxiHome> createState() => _TaxiHomeState();
}

class _TaxiHomeState extends State<TaxiHome> {
  final destination = TextEditingController();
  String pickup = 'Häzirki ýerleşýän ýerim';
  bool privateRide = true;
  bool locating = false;

  final LatLng dashoguz = const LatLng(41.8333, 59.9667);
  final MapController mapController = MapController();

  final places = [
    'Daşoguz şäher merkezi',
    'Ak bazar',
    'Baý bazar',
    'Ruhýet köşgi',
    'Daşoguz howa menzili',
    'Demir ýol menzili',
    'Gorogly köçesi',
    'Köneürgenç',
    'Şabat',
    'Akdepe',
  ];

  Future<void> getLocation() async {
    setState(() => locating = true);
    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) throw Exception('Location disabled');

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission denied');
      }

      Position pos = await Geolocator.getCurrentPosition();

      setState(() {
        pickup = 'Häzirki ýerleşýän ýerim';
      });

      mapController.move(
        LatLng(pos.latitude, pos.longitude),
        15,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ýerleşýän ýeriňizi anyklap bolmady'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  @override
  void dispose() {
    destination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: dashoguz,
              initialZoom: 13,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.dztaxi.dztaxi',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: dashoguz,
                    width: 45,
                    height: 45,
                    child: const Icon(
                      Icons.location_on,
                      color: green,
                      size: 42,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    elevation: 5,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.local_taxi, color: green, size: 30),
                              SizedBox(width: 10),
                              Text(
                                'DZ TAXI',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: green,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 25),
                          Row(
                            children: [
                              const Icon(Icons.my_location, color: green),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  pickup,
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                              IconButton(
                                onPressed: locating ? null : getLocation,
                                icon: locating
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.gps_fixed),
                              ),
                            ],
                          ),
                          const Divider(),
                          Autocomplete<String>(
                            optionsBuilder: (value) {
                              if (value.text.isEmpty) {
                                return const Iterable<String>.empty();
                              }
                              return places.where(
                                (place) => place.toLowerCase().contains(
                                      value.text.toLowerCase(),
                                    ),
                              );
                            },
                            onSelected: (value) {
                              destination.text = value;
                            },
                            fieldViewBuilder: (
                              context,
                              controller,
                              focusNode,
                              onSubmit,
                            ) {
                              return TextField(
                                controller: controller,
                                focusNode: focusNode,
                                decoration: const InputDecoration(
                                  icon: Icon(
                                    Icons.location_on,
                                    color: Colors.red,
                                  ),
                                  hintText: 'Nirä gitmeli?',
                                  border: InputBorder.none,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Diňe özüm üçin'),
                          subtitle: const Text(
                            'Awtoulagy başga ýolagçy bilen paýlaşma',
                          ),
                          value: privateRide,
                          activeColor: green,
                          onChanged: (v) {
                            setState(() => privateRide = v);
                          },
                        ),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            onPressed: () {
                              if (destination.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Barmaly ýeriňizi saýlaň'),
                                  ),
                                );
                                return;
                              }
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RideSettingsPage(
                                    destination: destination.text,
                                    privateRide: privateRide,
                                  ),
                                ),
                              );
                            },
                            child: const Text('Dowam etmek'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 4. RIDE TYPE AND PRICE

class RideSettingsPage extends StatefulWidget {
  final String destination;
  final bool privateRide;

  const RideSettingsPage({
    super.key,
    required this.destination,
    required this.privateRide,
  });

  @override
  State<RideSettingsPage> createState() => _RideSettingsPageState();
}

class _RideSettingsPageState extends State<RideSettingsPage> {
  String type = 'Ekonom';
  int fare = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Syýahaty sazlamak')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Awtoulag görnüşi',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            ...['Ekonom', 'Komfort', 'Business'].map((item) {
              return Card(
                child: RadioListTile<String>(
                  value: item,
                  groupValue: type,
                  activeColor: green,
                  title: Text(item),
                  secondary: Icon(
                    item == 'Ekonom'
                        ? Icons.directions_car
                        : item == 'Komfort'
                            ? Icons.airline_seat_recline_extra
                            : Icons.directions_car_filled,
                    color: green,
                  ),
                  onChanged: (v) => setState(() => type = v!),
                ),
              );
            }),
            const SizedBox(height: 20),
            const Text('Teklip edýän bahanyňyz',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  onPressed: () {
                    if (fare > 10) setState(() => fare -= 5);
                  },
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 30),
                Text(
                  '$fare TMT',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
                const SizedBox(width: 30),
                IconButton.filled(
                  onPressed: () => setState(() => fare += 5),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DriversPage(
                        destination: widget.destination,
                        type: type,
                        fare: fare,
                        privateRide: widget.privateRide,
                      ),
                    ),
                  );
                },
                child: const Text('Sürüjileri gözlemek'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 5. DRIVER LIST

class Driver {
  final String name;
  final String car;
  final String plate;
  final String rating;
  final String price;

  const Driver(
    this.name,
    this.car,
    this.plate,
    this.rating,
    this.price,
  );
}

class DriversPage extends StatelessWidget {
  final String destination;
  final String type;
  final int fare;
  final bool privateRide;

  const DriversPage({
    super.key,
    required this.destination,
    required this.type,
    required this.fare,
    required this.privateRide,
  });

  static const drivers = [
    Driver('Merdan', 'Toyota Camry', 'AG 1234', '4.9', '25 TMT'),
    Driver('Serdar', 'Chevrolet Cobalt', 'AG 5678', '4.8', '20 TMT'),
    Driver('Azat', 'Hyundai Sonata', 'AG 9012', '5.0', '30 TMT'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sürüjiler')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Barmaly ýeri: $destination'),
          Text('Görnüşi: $type'),
          Text('Siziň teklibiňiz: $fare TMT'),
          Text(
            privateRide ? 'Diňe özüňiz üçin' : 'Paýlaşmak mümkin',
            style: const TextStyle(color: green),
          ),
          const SizedBox(height: 15),
          ...drivers.map((driver) {
            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: const CircleAvatar(
                  radius: 27,
                  backgroundColor: Color(0xFFE0F0E7),
                  child: Icon(Icons.person, color: green, size: 30),
                ),
                title: Text(
                  driver.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${driver.car}\n${driver.plate}  •  ★ ${driver.rating}\n'
                  'Sürüjiniň bahasy: ${driver.price}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DriverWaitingPage(
                        driver: driver,
                        destination: destination,
                        fare: fare,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}

// 6. DRIVER ACCEPTANCE AND PROFILE

class DriverWaitingPage extends StatelessWidget {
  final Driver driver;
  final String destination;
  final int fare;

  const DriverWaitingPage({
    super.key,
    required this.driver,
    required this.destination,
    required this.fare,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sürüji maglumaty')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 30),
            const CircleAvatar(
              radius: 55,
              backgroundColor: Color(0xFFE0F0E7),
              child: Icon(Icons.person, size: 65, color: green),
            ),
            const SizedBox(height: 20),
            Text(
              driver.name,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(driver.car, style: const TextStyle(fontSize: 18)),
            Text(driver.plate),
            Text('★ ${driver.rating}'),
            const Divider(height: 40),
            Text('Barmaly ýeri: $destination'),
            Text('Siziň teklibiňiz: $fare TMT'),
            const Spacer(),
            const Text(
              'Häzirki wagtda bu synag görnüşidir. '
              'Hakyky sürüjiniň kabul etmegi serwer birikdirilenden soň işlär.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatPage(driver: driver),
                    ),
                  );
                },
                child: const Text('Synag: sürüji kabul etdi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 7. CHAT

class ChatPage extends StatefulWidget {
  final Driver driver;

  const ChatPage({super.key, required this.driver});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final message = TextEditingController();
  final messages = <String>[];

  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.driver.name),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Card(
                    color: const Color(0xFFDDF3E5),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(messages[i]),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: message,
                      decoration: const InputDecoration(
                        hintText: 'Habar ýazyň...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: green),
                    onPressed: () {
                      if (message.text.trim().isEmpty) return;
                      setState(() {
                        messages.add(message.text.trim());
                        message.clear();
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
