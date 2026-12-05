import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const DzTaxiApp());
}

class DzTaxiApp extends StatefulWidget {
  const DzTaxiApp({super.key});

  @override
  State<DzTaxiApp> createState() => _DzTaxiAppState();
}

class _DzTaxiAppState extends State<DzTaxiApp> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DZ TAXI',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF159447),
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF159447),
        useMaterial3: true,
      ),
      home: SplashScreen(
        onThemeChanged: (value) {
          setState(() => dark = value);
        },
        darkMode: dark,
      ),
    );
  }
}

// BOSHLANG'ICH SAHIFA

class SplashScreen extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool darkMode;

  const SplashScreen({
    super.key,
    required this.onThemeChanged,
    required this.darkMode,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainPage(
              darkMode: widget.darkMode,
              onThemeChanged: widget.onThemeChanged,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF493E70),
              Color(0xFFFFA65A),
              Color(0xFF292B35),
            ],
            stops: [0, 0.55, 1],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 80,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  const Icon(Icons.flag, color: Colors.white, size: 35),
                  const SizedBox(height: 12),
                  const Text(
                    'DZ TAXI',
                    style: TextStyle(
                      fontSize: 45,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 3,
                    ),
                  ),
                  const Text(
                    'Rahat ýol, ynamly hyzmat',
                    style: TextStyle(color: Colors.white, fontSize: 17),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 300,
              left: 25,
              right: 25,
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFD8C6A3),
                    width: 15,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(100),
                  ),
                ),
                child: const Center(
                  child: Text(
                    'DAŞOGUZ',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF174B31),
                      letterSpacing: 3,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 240,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  const Icon(
                    Icons.location_city,
                    color: Colors.white70,
                    size: 75,
                  ),
                  const SizedBox(height: 12),
                  const Icon(
                    Icons.directions_car,
                    color: Colors.white,
                    size: 115,
                  ),
                  const Text(
                    'TOYOTA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                    ),
                  ),
                  const Text(
                    'DZ TAXI',
                    style: TextStyle(
                      color: Color(0xFF48E17D),
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              bottom: 95,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    'Daşoguzdan başlaýarys',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 15),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 70),
                    child: LinearProgressIndicator(
                      color: Color(0xFF28C65B),
                      backgroundColor: Colors.white30,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Başlaýar...',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ASOSIY SAHIFALAR

class MainPage extends StatefulWidget {
  final bool darkMode;
  final Function(bool) onThemeChanged;

  const MainPage({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onSearch: openOffers),
      const HistoryScreen(),
      ProfileScreen(
        darkMode: widget.darkMode,
        onThemeChanged: widget.onThemeChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: tab, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) {
          setState(() => tab = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_taxi_outlined),
            selectedIcon: Icon(Icons.local_taxi),
            label: 'Baş sahypa',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Safarlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  void openOffers(
    String destination,
    double price,
    String car,
    bool privateRide,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OffersScreen(
          destination: destination,
          price: price,
          car: car,
          privateRide: privateRide,
        ),
      ),
    );
  }
}

// BUYURTMA VA MANZIL TANLASH SAHIFASI

class HomeScreen extends StatefulWidget {
  final Function(String, double, String, bool) onSearch;

  const HomeScreen({super.key, required this.onSearch});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final price = TextEditingController(text: '20');

  final List<String> places = [
    'Nawruz',
    'Baý bazar',
    'Jisavut',
    'Merkez 1',
    'Cumni',
    'Kvartal',
    'Bahar bazar',
    'Miniom',
  ];

  String? selectedPlace;
  String car = 'Ykdysady';
  bool privateRide = true;

  @override
  void dispose() {
    price.dispose();
    super.dispose();
  }

  void search() {
    final amount = double.tryParse(price.text.trim());

    if (selectedPlace == null || amount == null || amount < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Barmaly ýeriňizi saýlaň. Iň az baha 10 TMT.',
          ),
        ),
      );
      return;
    }

    widget.onSearch(
      'Daşoguz → $selectedPlace',
      amount,
      car,
      privateRide,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DZ TAXI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Täze bildiriş ýok')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bahany siz teklip ediň',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text('Rahatyny biz görkezeli.'),
              ],
            ),
          ),
          const SizedBox(height: 25),

          const Text(
            'Şäher',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // DAŞOGUZ DOIMIY QOLADI

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.location_city, color: Color(0xFF159447)),
                SizedBox(width: 12),
                Text(
                  'Daşoguz',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                Icon(Icons.lock_outline, color: Colors.grey),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Gitjek ýeriňiz',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // MAHALLIY MANZILLAR

          ...places.map((place) {
            final selected = selectedPlace == place;

            return Card(
              elevation: selected ? 2 : 0,
              color: selected
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: ListTile(
                leading: Icon(
                  selected ? Icons.check_circle : Icons.location_on_outlined,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey,
                ),
                title: Text(
                  place,
                  style: TextStyle(
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: selected
                    ? const Icon(Icons.check, color: Color(0xFF159447))
                    : const Icon(Icons.chevron_right),
                onTap: () {
                  setState(() => selectedPlace = place);
                },
              ),
            );
          }),

          const SizedBox(height: 22),

          const Text(
            'Teklif edýän bahaňyz (TMT)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          TextField(
            controller: price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.payments),
              border: OutlineInputBorder(),
              hintText: 'Meselem: 20',
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Awtoulag görnüşi',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            children: ['Ykdysady', 'Comfort', 'Business'].map((item) {
              return ChoiceChip(
                label: Text(item),
                selected: car == item,
                onSelected: (_) => setState(() => car = item),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Diňe özüm üçin ulag'),
            subtitle: const Text('Başga ýolagçy goşulmasyn'),
            value: privateRide,
            onChanged: (value) {
              setState(() => privateRide = value);
            },
          ),

          const SizedBox(height: 22),

          SizedBox(
            height: 55,
            child: FilledButton.icon(
              onPressed: search,
              icon: const Icon(Icons.search),
              label: const Text('SÜRÜJI GÖZLE'),
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'DZ TAXI — Daşoguzdan başlaýarys',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// HAYDOVCHILAR TAKLIFI

class OffersScreen extends StatelessWidget {
  final String destination;
  final double price;
  final String car;
  final bool privateRide;

  const OffersScreen({
    super.key,
    required this.destination,
    required this.price,
    required this.car,
    required this.privateRide,
  });

  @override
  Widget build(BuildContext context) {
    final drivers = [
      ['Merdan', 'Toyota Corolla', '8.5', '25'],
      ['Aman', 'Hyundai Sonata', '9.2', '30'],
      ['Döwlet', 'Chevrolet Cobalt', '8.9', '20'],
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Sürüji teklipleri')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on),
              title: Text(destination),
              subtitle: Text('Siziň bahaňyz: $price TMT'),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Sürüjilerden gelen teklipler',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...drivers.map((driver) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(driver[0]),
                subtitle: Text(
                  '${driver[1]}\n⭐ ${driver[2]}  •  ${driver[3]} TMT',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DriverScreen(
                        driver: driver,
                        destination: destination,
                        privateRide: privateRide,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
          Text(
            'Ulag görnüşi: $car',
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// HAYDOVCHI PROFILI

class DriverScreen extends StatelessWidget {
  final List<String> driver;
  final String destination;
  final bool privateRide;

  const DriverScreen({
    super.key,
    required this.driver,
    required this.destination,
    required this.privateRide,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sürüji profili')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 48,
              child: Icon(Icons.person, size: 55),
            ),
            const SizedBox(height: 15),
            Text(
              driver[0],
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('⭐ ${driver[2]} / 10'),
            const SizedBox(height: 25),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.directions_car),
                    title: Text(driver[1]),
                    subtitle: const Text('Awtoulag'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.payments),
                    title: Text('${driver[3]} TMT'),
                    subtitle: const Text('Sürüjiniň teklibi'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.location_on),
                    title: Text(destination),
                    subtitle: const Text('Barmaly ýeriňiz'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(
                      privateRide ? 'Şahsy ulag' : 'Paýlaşylýan ulag',
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TripScreen(
                        driver: driver[0],
                        destination: destination,
                        price: double.parse(driver[3]),
                      ),
                    ),
                  );
                },
                child: const Text('SAFARY KABUL ET'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// SAFAR SAHIFASI

class TripScreen extends StatelessWidget {
  final String driver;
  final String destination;
  final double price;

  const TripScreen({
    super.key,
    required this.driver,
    required this.destination,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Siziň safaryňyz')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map_outlined, size: 65),
                  SizedBox(height: 10),
                  Text('Kartany birikdirmek indiki tapgyrda'),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Icon(Icons.check_circle, color: Colors.green, size: 45),
            const Text(
              'Sürüji saýlandy',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(driver),
              subtitle: const Text('Siziň sürüjiňiz'),
            ),
            ListTile(
              leading: const Icon(Icons.location_on),
              title: Text(destination),
              subtitle: const Text('Barmaly ýeriňiz'),
            ),
            ListTile(
              leading: const Icon(Icons.payments),
              title: Text('$price TMT'),
              subtitle: const Text('Saýlanan baha'),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text('Baş sahypa dolan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// SAFARLAR TARYHY

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Safarlar taryhy')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 75, color: Colors.grey),
            SizedBox(height: 15),
            Text(
              'Häzirlikçe safarlar ýok',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text('Ähli safarlaryňyz şu ýerde görkeziler.'),
          ],
        ),
      ),
    );
  }
}

// SHAXSIY KABINET

class ProfileScreen extends StatelessWidget {
  final bool darkMode;
  final Function(bool) onThemeChanged;

  const ProfileScreen({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Şahsy kabinet')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(
            radius: 42,
            child: Icon(Icons.person, size: 45),
          ),
          const SizedBox(height: 12),
          const Text(
            'DZ TAXI ulanyjysy',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 25),
          const ListTile(
            leading: Icon(Icons.person_outline),
            title: Text('Şahsy maglumatlar'),
            subtitle: Text('Profil maglumatlary'),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.language),
            title: Text('Dil'),
            subtitle: Text('Türkmençe'),
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Garaňky görnüş'),
            value: darkMode,
            onChanged: onThemeChanged,
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.security),
            title: Text('Howpsuzlyk'),
          ),
          const ListTile(
            leading: Icon(Icons.support_agent),
            title: Text('Biz bilen habarlaşyň'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('DZ TAXI barada'),
            subtitle: Text('Version 1.0.0'),
          ),
        ],
      ),
    );
  }
}
