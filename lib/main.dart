
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const DzTaxiApp());
}

const green = Color(0xFF087F45);
const city = LatLng(41.8333, 59.9667);

final ValueNotifier<ThemeMode> appTheme =
    ValueNotifier(ThemeMode.light);

final List<String> tripHistory = [];
bool passengerLoggedIn = false;
bool driverRegistered = false;

void openDriverListAfterLogin(
  BuildContext context, {
  required String destination,
  required String type,
  required int fare,
  required bool privateRide,
}) {
  void continueRequest() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverListPage(
          destination: destination,
          type: type,
          fare: fare,
          privateRide: privateRide,
        ),
      ),
    );
  }

  if (passengerLoggedIn) {
    continueRequest();
  } else {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(onSuccess: continueRequest),
      ),
    );
  }
}

class DzTaxiApp extends StatelessWidget {
  const DzTaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appTheme,
      builder: (_, mode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'DZ TAXI',
          themeMode: mode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: green),
            scaffoldBackgroundColor: const Color(0xFFF5F7F5),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: green,
              brightness: Brightness.dark,
            ),
          ),
          home: const SplashPage(),
        );
      },
    );
  }
}

// SPLASH: 3.5 sekuntdan soÅˆ Ã½olagÃ§y sahypasy aÃ§ylÃ½ar

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PassengerHome()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://i0.wp.com/arzuw.news/wp-content/uploads/2022/03/dashoguz.jpg?fit=1341%2C768&ssl=1',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(color: const Color(0xFF315D47)),
          ),
          Container(color: Colors.black.withOpacity(0.48)),
          const SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_taxi, color: Colors.white, size: 76),
                  SizedBox(height: 14),
                  Text(
                    'DZ TAXI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 43,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Bahany siz teklip ediÅˆ,\nrahatyny biz gÃ¶rkezeli.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  SizedBox(height: 35),
                  SizedBox(
                    width: 25,
                    height: 25,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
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

// PASSENGER HOME

class PassengerHome extends StatefulWidget {
  const PassengerHome({super.key});

  @override
  State<PassengerHome> createState() => _PassengerHomeState();
}

class _PassengerHomeState extends State<PassengerHome> {
  final destination = TextEditingController();
  final mapController = MapController();

  bool privateRide = true;
  bool locating = false;
  LatLng currentLocation = city;

  final places = [
    'DaÅŸoguz ÅŸÃ¤her merkezi',
    'Ak bazar',
    'BaÃ½ bazar',
    'RuhÃ½et kÃ¶ÅŸgi',
    'DaÅŸoguz howa menzili',
    'Demir Ã½ol menzili',
    'Gorogly kÃ¶Ã§esi',
    'KÃ¶neÃ¼rgenÃ§',
    'Åabat',
    'Akdepe',
  ];

  Future<void> locateMe() async {
    setState(() => locating = true);

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception();
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception();
      }

      final position = await Geolocator.getCurrentPosition();

      currentLocation =
          LatLng(position.latitude, position.longitude);

      mapController.move(currentLocation, 15);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ÃerleÅŸÃ½Ã¤n Ã½eri anyklap bolmady'),
          ),
        );
      }
    }

    if (mounted) setState(() => locating = false);
  }

  @override
  void dispose() {
    destination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: const AppDrawer(role: 'ÃolagÃ§y'),
      appBar: AppBar(
        title: const Text('DZ TAXI'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryPage()),
            ),
          ),
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: city,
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
                    point: currentLocation,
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
                Card(
                  margin: const EdgeInsets.all(14),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.my_location, color: green),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text('HÃ¤zirki Ã½erleÅŸÃ½Ã¤n Ã½erim'),
                            ),
                            IconButton(
                              onPressed: locating ? null : locateMe,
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
                              (p) => p.toLowerCase().contains(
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
                                border: InputBorder.none,
                                icon: Icon(
                                  Icons.location_on,
                                  color: Colors.red,
                                ),
                                hintText: 'NirÃ¤ gitmeli?',
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Card(
                  margin: const EdgeInsets.all(14),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('DiÅˆe Ã¶zÃ¼m Ã¼Ã§in'),
                          subtitle: const Text(
                            'BaÅŸga Ã½olagÃ§y bilen paÃ½laÅŸma',
                          ),
                          value: privateRide,
                          activeColor: green,
                          onChanged: (v) =>
                              setState(() => privateRide = v),
                        ),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            onPressed: () {
                              if (destination.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Barmaly Ã½eriÅˆizi saÃ½laÅˆ'),
                                  ),
                                );
                                return;
                              }

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FarePage(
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

// FARE PAGE

class FarePage extends StatefulWidget {
  final String destination;
  final bool privateRide;

  const FarePage({
    super.key,
    required this.destination,
    required this.privateRide,
  });

  @override
  State<FarePage> createState() => _FarePageState();
}

class _FarePageState extends State<FarePage> {
  String type = 'Ekonom';
  int fare = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SyÃ½ahaty sazlamak')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Barmaly Ã½eri: ${widget.destination}'),
            const SizedBox(height: 25),
            const Text(
              'Awtoulag gÃ¶rnÃ¼ÅŸi',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...['Ekonom', 'Komfort', 'Business'].map(
              (item) => Card(
                child: RadioListTile<String>(
                  value: item,
                  groupValue: type,
                  activeColor: green,
                  title: Text(item),
                  onChanged: (v) => setState(() => type = v!),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Bahany Ã¶zÃ¼Åˆiz teklip ediÅˆ',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  onPressed: () {
                    if (fare > 10) setState(() => fare -= 5);
                  },
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 25),
                Text(
                  '$fare TMT',
                  style: const TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
                const SizedBox(width: 25),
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
                onPressed: () => openDriverListAfterLogin(
                  context,
                  destination: widget.destination,
                  type: type,
                  fare: fare,
                  privateRide: widget.privateRide,
                ),
                child: const Text('Taksi Ã§agyr'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DRIVER DATA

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

const demoDrivers = [
  Driver('Merdan', 'Toyota Camry', 'AG 1234', '4.9', '25 TMT'),
  Driver('Serdar', 'Chevrolet Cobalt', 'AG 5678', '4.8', '20 TMT'),
  Driver('Azat', 'Hyundai Sonata', 'AG 9012', '5.0', '30 TMT'),
];

// DRIVER LIST

class DriverListPage extends StatelessWidget {
  final String destination;
  final String type;
  final int fare;
  final bool privateRide;

  const DriverListPage({
    super.key,
    required this.destination,
    required this.type,
    required this.fare,
    required this.privateRide,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SÃ¼rÃ¼jiler')),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Text('Barmaly Ã½eri: $destination'),
          Text('Awtoulag: $type'),
          Text('Teklip: $fare TMT'),
          Text(
            privateRide ? 'DiÅˆe Ã¶zÃ¼Åˆiz Ã¼Ã§in' : 'PaÃ½laÅŸmak mÃ¼mkin',
          ),
          const SizedBox(height: 15),
          ...demoDrivers.map(
            (driver) => Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(13),
                leading: const CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xFFDDEFE4),
                  child: Icon(Icons.person, color: green, size: 32),
                ),
                title: Text(
                  driver.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${driver.car}\n${driver.plate} â€¢ â˜… ${driver.rating}\n'
                  'Bahasy: ${driver.price}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OfferPage(
                      driver: driver,
                      destination: destination,
                      fare: fare,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// DRIVER OFFER

class OfferPage extends StatelessWidget {
  final Driver driver;
  final String destination;
  final int fare;

  const OfferPage({
    super.key,
    required this.driver,
    required this.destination,
    required this.fare,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SÃ¼rÃ¼ji maglumaty')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 25),
            const CircleAvatar(
              radius: 55,
              backgroundColor: Color(0xFFDDEFE4),
              child: Icon(Icons.person, size: 65, color: green),
            ),
            const SizedBox(height: 18),
            Text(
              driver.name,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(driver.car, style: const TextStyle(fontSize: 18)),
            Text(driver.plate),
            Text('â˜… ${driver.rating}'),
            const Divider(height: 35),
            Text('Barmaly Ã½eri: $destination'),
            Text('SiziÅˆ teklibiÅˆiz: $fare TMT'),
            const SizedBox(height: 20),
            const Text(
              'SÃ¼rÃ¼jiniÅˆ kabul etmegine garaÅŸylÃ½ar.',
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            const Text(
              'Bu synag wersiÃ½asy. Hakyky kabul ediÅŸ Ã¼Ã§in serwer gerek.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () {
                  tripHistory.add('$destination â€¢ $fare TMT');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatPage(driver: driver),
                    ),
                  );
                },
                child: const Text('Synag: sÃ¼rÃ¼ji kabul etdi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DRIVER HOME: diÅˆe sÃ¼rÃ¼ji hasaba alnandan soÅˆ aÃ§ylÃ½ar

class DriverHome extends StatelessWidget {
  const DriverHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SÃ¼rÃ¼ji paneli')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFDDEFE4),
                child: Icon(Icons.person, color: green),
              ),
              title: const Text('SÃ¼rÃ¼ji profili'),
              subtitle: const Text('Hasaba alnan sÃ¼rÃ¼ji maglumatlary'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DriverProfilePage()),
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'TÃ¤ze sargytlar',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DaÅŸoguz merkezi â†’ Ak bazar',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('ÃolagÃ§ynyÅˆ teklibi: 25 TMT'),
                  const Text('Awtoulag: Ekonom'),
                  const Text('DiÅˆe bir Ã½olagÃ§y'),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Sargyt ret edildi')),
                            );
                          },
                          child: const Text('Ret etmek'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            tripHistory.add(
                              'DaÅŸoguz merkezi â†’ Ak bazar â€¢ 25 TMT',
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatPage(driver: demoDrivers[0]),
                              ),
                            );
                          },
                          child: const Text('Kabul etmek'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Bu Ã½erde gÃ¶rkezilen sargyt synag maglumatydyr.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// DRIVER PROFILE

class DriverProfilePage extends StatelessWidget {
  const DriverProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SÃ¼rÃ¼ji profili')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 55,
              backgroundColor: Color(0xFFDDEFE4),
              child: Icon(Icons.person, size: 65, color: green),
            ),
            SizedBox(height: 20),
            Text(
              'SÃ¼rÃ¼ji ady',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            ListTile(
              leading: Icon(Icons.directions_car, color: green),
              title: Text('Awtoulag'),
              subtitle: Text('Maglumat girizilmedi'),
            ),
            ListTile(
              leading: Icon(Icons.star, color: green),
              title: Text('ReÃ½ting'),
              subtitle: Text('TÃ¤ze sÃ¼rÃ¼ji'),
            ),
            ListTile(
              leading: Icon(Icons.phone, color: green),
              title: Text('Telefon'),
              subtitle: Text('Gizlin saklanÃ½ar'),
            ),
          ],
        ),
      ),
    );
  }
}

// CHAT

class ChatPage extends StatefulWidget {
  final Driver driver;

  const ChatPage({super.key, required this.driver});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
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
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              'Telefon belgileri gÃ¶rkezilmeÃ½Ã¤r',
              style: TextStyle(color: green),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (_, index) => Align(
                alignment: Alignment.centerRight,
                child: Card(
                  color: const Color(0xFFDDEFE4),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(messages[index]),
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
                        hintText: 'Habar Ã½azyÅˆ...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: green),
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

// HISTORY

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sargytlar taryhy')),
      body: tripHistory.isEmpty
          ? const Center(child: Text('EntÃ¤k sargyt Ã½ok'))
          : ListView.builder(
              itemCount: tripHistory.length,
              itemBuilder: (_, index) => ListTile(
                leading: const Icon(Icons.local_taxi, color: green),
                title: Text(tripHistory[index]),
              ),
            ),
    );
  }
}

// SETTINGS AND DRAWER

class AppDrawer extends StatelessWidget {
  final String role;

  const AppDrawer({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: green),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'DZ TAXI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(role),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Sargytlar taryhy'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Sazlamalar'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                );
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'SÃœRÃœJI',
                style: TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.drive_eta, color: green),
              title: const Text('SÃ¼rÃ¼ji hÃ¶kmÃ¼nde hasaba durmak'),
              subtitle: const Text('SÃ¼rÃ¼ji bÃ¶lÃ¼mine girmek'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DriverRegistrationPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ÃolagÃ§y diÅˆe taksi Ã§agyranda hasaba girÃ½Ã¤r.

class LoginPage extends StatefulWidget {
  final VoidCallback onSuccess;

  const LoginPage({super.key, required this.onSuccess});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phone = TextEditingController(text: '+90');
  final code = TextEditingController();

  String? verificationId;
  int? resendToken;
  bool sendingCode = false;
  bool verifyingCode = false;
  bool codeWasSent = false;

  @override
  void dispose() {
    phone.dispose();
    code.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String authErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-phone-number':
        return 'Telefon belgisi nÃ¤dogry. +90 Ã½a-da +993 bilen doly Ã½azyÅˆ.';
      case 'too-many-requests':
        return 'Gaty kÃ¶p synanyÅŸyk edildi. SoÅˆrak gaÃ½tadan synanyÅŸyÅˆ.';
      case 'quota-exceeded':
        return 'SMS ugratmak Ã§Ã¤gi doldu. Firebase sazlamalaryny barlaÅˆ.';
      case 'operation-not-allowed':
        return 'Firebase-de Telefon arkaly giriÅŸ aÃ§ylmady.';
      case 'app-not-authorized':
        return 'Android SHA-1/SHA-256 maglumatlary Firebase-de sazlanmady.';
      case 'invalid-verification-code':
        return 'Tassyklama kody nÃ¤dogry.';
      case 'session-expired':
        return 'Tassyklama mÃ¶hleti geÃ§di. TÃ¤ze kod soraÅˆ.';
      default:
        return 'GiriÅŸ ÅŸowsuz boldy: ${error.message ?? error.code}';
    }
  }

  Future<void> sendCode() async {
    final number = phone.text.trim().replaceAll(' ', '');
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(number)) {
      showMessage('Telefon belgisini +90 Ã½a-da +993 bilen doly Ã½azyÅˆ.');
      return;
    }

    setState(() {
      sendingCode = true;
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: number,
        timeout: const Duration(seconds: 60),
        forceResendingToken: resendToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            final result =
                await FirebaseAuth.instance.signInWithCredential(credential);
            completeLogin(result);
          } on FirebaseAuthException catch (error) {
            showMessage(authErrorMessage(error));
            if (mounted) setState(() => sendingCode = false);
          }
        },
        verificationFailed: (FirebaseAuthException error) {
          if (mounted) {
            setState(() => sendingCode = false);
            showMessage(authErrorMessage(error));
          }
        },
        codeSent: (String id, int? token) {
          if (!mounted) return;
          setState(() {
            verificationId = id;
            resendToken = token;
            codeWasSent = true;
            sendingCode = false;
          });
          showMessage('SMS kody iberildi. TelefonyÅˆyzy barlaÅˆ.');
        },
        codeAutoRetrievalTimeout: (String id) {
          verificationId = id;
        },
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => sendingCode = false);
        showMessage(authErrorMessage(error));
      }
    } catch (error) {
      if (mounted) {
        setState(() => sendingCode = false);
        showMessage('ÃalÅˆyÅŸlyk: $error');
      }
    }
  }

  Future<void> verifyCode() async {
    final id = verificationId;
    final smsCode = code.text.trim();

    if (id == null || smsCode.length < 6) {
      showMessage('SMS arkaly gelen 6 belgili kody giriziÅˆ.');
      return;
    }

    setState(() => verifyingCode = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: id,
        smsCode: smsCode,
      );
      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);
      completeLogin(result);
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => verifyingCode = false);
        showMessage(authErrorMessage(error));
      }
    } catch (error) {
      if (mounted) {
        setState(() => verifyingCode = false);
        showMessage('ÃalÅˆyÅŸlyk: $error');
      }
    }
  }

  void completeLogin(UserCredential result) {
    if (result.user == null || !mounted) return;
    passengerLoggedIn = true;
    setState(() => verifyingCode = false);
    Navigator.pop(context);
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final busy = sendingCode || verifyingCode;

    return Scaffold(
      appBar: AppBar(title: const Text('ÃolagÃ§y hasaby')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(Icons.verified_user, size: 58, color: green),
          const SizedBox(height: 14),
          const Text(
            'Taksi Ã§agyrmak Ã¼Ã§in telefon belgiÅˆizi tassyklaÅˆ',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            enabled: !codeWasSent && !busy,
            decoration: const InputDecoration(
              labelText: 'Doly telefon belgisi',
              hintText: '+90 5XX XXX XX XX',
              helperText: 'TÃ¼rkiÃ½e: +90, TÃ¼rkmenistan: +993',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          if (codeWasSent)
            TextField(
              controller: code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'SMS tassyklama kody',
                border: OutlineInputBorder(),
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: busy
                  ? null
                  : codeWasSent
                      ? verifyCode
                      : sendCode,
              child: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(codeWasSent ? 'Kody tassyklamak' : 'SMS koduny ibermek'),
            ),
          ),
          if (codeWasSent) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: busy
                  ? null
                  : () {
                      setState(() {
                        codeWasSent = false;
                        verificationId = null;
                        code.clear();
                      });
                      sendCode();
                    },
              child: const Text('TÃ¤ze SMS kody ibermek'),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'SMS kody Firebase arkaly iberilÃ½Ã¤r. SMS tÃ¶legleri we Ã§Ã¤klendirmeleri ulanylyp bilner.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class DriverRegistrationPage extends StatefulWidget {
  const DriverRegistrationPage({super.key});

  @override
  State<DriverRegistrationPage> createState() =>
      _DriverRegistrationPageState();
}

class _DriverRegistrationPageState extends State<DriverRegistrationPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final car = TextEditingController();
  final color = TextEditingController();
  final plate = TextEditingController();
  final carPhoto = TextEditingController();
  final license = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    car.dispose();
    color.dispose();
    plate.dispose();
    carPhoto.dispose();
    license.dispose();
    super.dispose();
  }

  Widget field(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon == null ? null : Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  void register() {
    final values = [
      name, phone, car, color, plate, carPhoto, license,
    ];
    if (values.any((item) => item.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ã„hli maglumatlary dolduryÅˆ')),
      );
      return;
    }
    driverRegistered = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DriverHome()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SÃ¼rÃ¼ji hasaba alyÅŸ')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'SÃ¼rÃ¼ji maglumatlary',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          field(name, 'Ady we familiÃ½asy', icon: Icons.person),
          field(
            phone,
            'Telefon belgisi',
            keyboardType: TextInputType.phone,
            icon: Icons.phone,
          ),
          field(car, 'Awtoulag markasy we modeli', icon: Icons.directions_car),
          field(color, 'AwtoulagyÅˆ reÅˆki', icon: Icons.palette),
          field(plate, 'Awtoulag belgisi', icon: Icons.confirmation_number),
          field(carPhoto, 'Awtoulag suratynyÅˆ salgysy/faÃ½l ady',
              icon: Icons.photo_camera),
          field(license, 'SÃ¼rÃ¼jilik ÅŸahadatnamasynyÅˆ maglumatlary',
              icon: Icons.badge),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: register,
              child: const Text('Maglumatlary ibermek'),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'HÃ¤zirki synagda maglumatlar serwere iberilmeÃ½Ã¤r we surat faÃ½ly Ã½Ã¼klenmeÃ½Ã¤r. Hakyky iÅŸe girizilende admin barlagy goÅŸulmaly.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sazlamalar')),
      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: appTheme,
        builder: (_, mode, __) {
          return SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Gijeki gÃ¶rnÃ¼ÅŸ'),
            value: mode == ThemeMode.dark,
            onChanged: (value) {
              appTheme.value =
                  value ? ThemeMode.dark : ThemeMode.light;
            },
          );
        },
      ),
    );
  }
}


