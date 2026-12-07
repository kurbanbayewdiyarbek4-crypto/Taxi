
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    runApp(const DzTaxiApp());
  } catch (error, stackTrace) {
    runApp(FirebaseStartupErrorApp(error: error.toString()));
    debugPrint('DZ TAXI Firebase initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

class FirebaseStartupErrorApp extends StatelessWidget {
  final String error;

  const FirebaseStartupErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFF5F7F5),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, color: Colors.red, size: 64),
                  const SizedBox(height: 18),
                  const Text(
                    'Firebase birikmedi',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Firebase başlangyç sazlamasynda ýalňyşlyk ýüze çykdy. Aşakdaky maglumat tehniki sebäbini görkezýär.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: SelectableText(
                      error,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Bu ýazgyny göçürip iberseňiz, sebäbini anyklap bileris.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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

// SPLASH: 3.5 sekuntdan soň ýolagçy sahypasy açylýar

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
                    'Bahany siz teklip ediň,\nrahatyny biz görkezeli.',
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
            content: Text('Ýerleşýän ýeri anyklap bolmady'),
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
      endDrawer: const AppDrawer(role: 'Ýolagçy'),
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
                              child: Text('Häzirki ýerleşýän ýerim'),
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
                                hintText: 'Nirä gitmeli?',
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
                          title: const Text('Diňe özüm üçin'),
                          subtitle: const Text(
                            'Başga ýolagçy bilen paýlaşma',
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
                                    content: Text('Barmaly ýeriňizi saýlaň'),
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
      appBar: AppBar(title: const Text('Syýahaty sazlamak')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Barmaly ýeri: ${widget.destination}'),
            const SizedBox(height: 25),
            const Text(
              'Awtoulag görnüşi',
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
              'Bahany özüňiz teklip ediň',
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
                child: const Text('Taksi çagyr'),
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
      appBar: AppBar(title: const Text('Sürüjiler')),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Text('Barmaly ýeri: $destination'),
          Text('Awtoulag: $type'),
          Text('Teklip: $fare TMT'),
          Text(
            privateRide ? 'Diňe özüňiz üçin' : 'Paýlaşmak mümkin',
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
                  '${driver.car}\n${driver.plate} | Reýting: ${driver.rating}\n'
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
      appBar: AppBar(title: const Text('Sürüji maglumaty')),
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
            Text('Reýting: ${driver.rating}'),
            const Divider(height: 35),
            Text('Barmaly ýeri: $destination'),
            Text('Siziň teklibiňiz: $fare TMT'),
            const SizedBox(height: 20),
            const Text(
              'Sürüjiniň kabul etmegine garaşylýar.',
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            const Text(
              'Bu synag wersiýasy. Hakyky kabul ediş üçin serwer gerek.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () {
                  tripHistory.add('$destination | $fare TMT');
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

// DRIVER HOME: diňe sürüji hasaba alnandan soň açylýar

class DriverHome extends StatelessWidget {
  const DriverHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sürüji paneli')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFDDEFE4),
                child: Icon(Icons.person, color: green),
              ),
              title: const Text('Sürüji profili'),
              subtitle: const Text('Hasaba alnan sürüji maglumatlary'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DriverProfilePage()),
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Täze sargytlar',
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
                    'Daşoguz merkezi - Ak bazar',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Ýolagçynyň teklibi: 25 TMT'),
                  const Text('Awtoulag: Ekonom'),
                  const Text('Diňe bir ýolagçy'),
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
                              'Daşoguz merkezi - Ak bazar | 25 TMT',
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
            'Bu ýerde görkezilen sargyt synag maglumatydyr.',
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
      appBar: AppBar(title: const Text('Sürüji profili')),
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
              'Sürüji ady',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            ListTile(
              leading: Icon(Icons.directions_car, color: green),
              title: Text('Awtoulag'),
              subtitle: Text('Maglumat girizilmedi'),
            ),
            ListTile(
              leading: Icon(Icons.star, color: green),
              title: Text('Reýting'),
              subtitle: Text('Täze sürüji'),
            ),
            ListTile(
              leading: Icon(Icons.phone, color: green),
              title: Text('Telefon'),
              subtitle: Text('Gizlin saklanýar'),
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
              'Telefon belgileri görkezilmeýär',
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
                        hintText: 'Habar ýazyň...',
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
          ? const Center(child: Text('Entäk sargyt ýok'))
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
                'SÜRÜJI',
                style: TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.drive_eta, color: green),
              title: const Text('Sürüji hökmünde hasaba durmak'),
              subtitle: const Text('Sürüji bölümine girmek'),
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

// Ýolagçy diňe taksi çagyranda hasaba girýär.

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
        return 'Telefon belgisi nädogry. +90 ýa-da +993 bilen doly ýazyň.';
      case 'too-many-requests':
        return 'Gaty köp synanyşyk edildi. Soňrak gaýtadan synanyşyň.';
      case 'quota-exceeded':
        return 'SMS ugratmak çägi doldu. Firebase sazlamalaryny barlaň.';
      case 'operation-not-allowed':
        return 'Firebase-de Telefon arkaly giriş açylmady.';
      case 'app-not-authorized':
        return 'Android SHA-1/SHA-256 maglumatlary Firebase-de sazlanmady.';
      case 'invalid-verification-code':
        return 'Tassyklama kody nädogry.';
      case 'session-expired':
        return 'Tassyklama möhleti geçdi. Täze kod soraň.';
      default:
        return 'Giriş şowsuz boldy: ${error.message ?? error.code}';
    }
  }

  Future<void> sendCode() async {
    final number = phone.text.trim().replaceAll(' ', '');
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(number)) {
      showMessage('Telefon belgisini +90 ýa-da +993 bilen doly ýazyň.');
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
          showMessage('SMS kody iberildi. Telefonyňyzy barlaň.');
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
        showMessage('Ýalňyşlyk: $error');
      }
    }
  }

  Future<void> verifyCode() async {
    final id = verificationId;
    final smsCode = code.text.trim();

    if (id == null || smsCode.length < 6) {
      showMessage('SMS arkaly gelen 6 belgili kody giriziň.');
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
        showMessage('Ýalňyşlyk: $error');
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
      appBar: AppBar(title: const Text('Ýolagçy hasaby')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(Icons.verified_user, size: 58, color: green),
          const SizedBox(height: 14),
          const Text(
            'Taksi çagyrmak üçin telefon belgiňizi tassyklaň',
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
              helperText: 'Türkiýe: +90, Türkmenistan: +993',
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
              child: const Text('Täze SMS kody ibermek'),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'SMS kody Firebase arkaly iberilýär. SMS tölegleri we çäklendirmeleri ulanylyp bilner.',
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
        const SnackBar(content: Text('Ähli maglumatlary dolduryň')),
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
      appBar: AppBar(title: const Text('Sürüji hasaba alyş')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Sürüji maglumatlary',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          field(name, 'Ady we familiýasy', icon: Icons.person),
          field(
            phone,
            'Telefon belgisi',
            keyboardType: TextInputType.phone,
            icon: Icons.phone,
          ),
          field(car, 'Awtoulag markasy we modeli', icon: Icons.directions_car),
          field(color, 'Awtoulagyň reňki', icon: Icons.palette),
          field(plate, 'Awtoulag belgisi', icon: Icons.confirmation_number),
          field(carPhoto, 'Awtoulag suratynyň salgysy/faýl ady',
              icon: Icons.photo_camera),
          field(license, 'Sürüjilik şahadatnamasynyň maglumatlary',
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
            'Häzirki synagda maglumatlar serwere iberilmeýär we surat faýly ýüklenmeýär. Hakyky işe girizilende admin barlagy goşulmaly.',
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
            title: const Text('Gijeki görnüş'),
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


