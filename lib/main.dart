
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    runApp(const DZTaxiApp());
  } catch (e) {
    runApp(FirebaseErrorApp(error: e.toString()));
  }
}

// ============================================================
// DZ TAXI - MAIN APPLICATION
// ============================================================

class DZTaxiApp extends StatefulWidget {
  const DZTaxiApp({super.key});

  @override
  State<DZTaxiApp> createState() => _DZTaxiAppState();
}

class _DZTaxiAppState extends State<DZTaxiApp> {
  bool darkMode = false;

  void changeTheme(bool value) {
    setState(() => darkMode = value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DZ TAXI',
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF13A66B),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF13A66B),
          brightness: Brightness.dark,
        ),
      ),
      home: AppGate(
        darkMode: darkMode,
        onThemeChanged: changeTheme,
      ),
    );
  }
}

// ============================================================
// FIREBASE ERROR SCREEN
// ============================================================

class FirebaseErrorApp extends StatelessWidget {
  final String error;

  const FirebaseErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off, size: 65, color: Colors.red),
                const SizedBox(height: 20),
                const Text(
                  'Firebase birikmedi',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Firebase konfigurasiýasyny barlaň.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                SelectableText(error),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// APP GATE
// ============================================================

class AppGate extends StatelessWidget {
  final bool darkMode;
  final Function(bool) onThemeChanged;

  const AppGate({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }

        if (snapshot.hasData) {
          return PassengerHome(
            user: snapshot.data!,
            darkMode: darkMode,
            onThemeChanged: onThemeChanged,
          );
        }

        return const WelcomeScreen();
      },
    );
  }
}

// ============================================================
// LOADING
// ============================================================

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

// ============================================================
// AUTHENTICATION SERVICE
// ============================================================

class AuthService {
  static Future<void>? _googleInit;

  static Future<void> _initializeGoogle() {
    _googleInit ??= GoogleSignIn.instance.initialize();
    return _googleInit!;
  }

  static Future<UserCredential> signInGoogle() async {
    await _initializeGoogle();

    final account = await GoogleSignIn.instance.authenticate();
    final authentication = account.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: authentication.idToken,
    );

    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  static Future<UserCredential> signInEmail(
    String email,
    String password,
  ) {
    return FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<UserCredential> registerEmail(
    String name,
    String email,
    String password,
  ) async {
    final result =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await result.user?.updateDisplayName(name.trim());

    await FirebaseFirestore.instance
        .collection('users')
        .doc(result.user!.uid)
        .set({
      'uid': result.user!.uid,
      'name': name.trim(),
      'email': email.trim(),
      'role': 'passenger',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return result;
  }

  static Future<void> saveUser(User user) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'uid': user.uid,
      'name': user.displayName ?? '',
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    await FirebaseAuth.instance.signOut();
  }
}

// ============================================================
// WELCOME SCREEN
// ============================================================

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                width: 85,
                height: 85,
                decoration: BoxDecoration(
                  color: const Color(0xFF13A66B),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.local_taxi,
                  color: Colors.white,
                  size: 48,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'DZ TAXI',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Siziň ýoluňyz, siziň rahatlygyňyz.',
                style: TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 20),
              const Text(
                'Türkmenistanda amatly we ygtybarly taksi hyzmaty.',
                style: TextStyle(fontSize: 15),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: FilledButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AuthScreen(),
                      ),
                    );
                  },
                  child: const Text('Ulgama girmek'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PassengerHomeGuest(),
                      ),
                    );
                  },
                  child: const Text('Hasaba girmezden görmek'),
                ),
              ),
              const SizedBox(height: 25),
              const Center(
                child: Text(
                  'DZ TAXI © 2026',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// AUTH SCREEN
// ============================================================

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();

  bool registerMode = false;
  bool loading = false;
  bool hidePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> emailAction() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      showMessage('Maglumatlary doly giriziň');
      return;
    }

    if (registerMode && nameController.text.trim().isEmpty) {
      showMessage('Adyňyzy giriziň');
      return;
    }

    setState(() => loading = true);

    try {
      if (registerMode) {
        await AuthService.registerEmail(
          nameController.text,
          emailController.text,
          passwordController.text,
        );
      } else {
        await AuthService.signInEmail(
          emailController.text,
          passwordController.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      showMessage(authErrorText(e.code));
    } catch (e) {
      showMessage('Ýalňyşlyk: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> googleAction() async {
    setState(() => loading = true);

    try {
      final result = await AuthService.signInGoogle();
      if (result.user != null) {
        await AuthService.saveUser(result.user!);
      }
    } catch (e) {
      showMessage('Google arkaly giriş başa barmady: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  String authErrorText(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Bu e-poçta eýýäm hasaba alnan';
      case 'invalid-email':
        return 'E-poçta salgysy nädogry';
      case 'weak-password':
        return 'Parol örän ýönekeý';
      case 'user-not-found':
        return 'Ulanyjy tapylmady';
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-poçta ýa-da parol nädogry';
      case 'network-request-failed':
        return 'Internet birikmesini barlaň';
      default:
        return 'Ýalňyşlyk: $code';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DZ TAXI')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),
              Text(
                registerMode ? 'Hasap döretmek' : 'Hoş geldiňiz!',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text('DZ TAXI hasabyňyza giriň.'),
              const SizedBox(height: 30),
              if (registerMode) ...[
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Adyňyz',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
              ],
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'E-poçta',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: hidePassword,
                decoration: InputDecoration(
                  labelText: 'Parol',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() => hidePassword = !hidePassword);
                    },
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 53,
                width: double.infinity,
                child: FilledButton(
                  onPressed: loading ? null : emailAction,
                  child: loading
                      ? const CircularProgressIndicator()
                      : Text(registerMode ? 'Hasap döret' : 'Girmek'),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                height: 53,
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: loading ? null : googleAction,
                  icon: const Icon(Icons.g_mobiledata, size: 30),
                  label: const Text('Google bilen girmek'),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: () {
                    setState(() => registerMode = !registerMode);
                  },
                  child: Text(
                    registerMode
                        ? 'Hasabyňyz barmy? Giriň'
                        : 'Täze hasap döretmek',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Hasabyňyza gireniňizde ulanyjy maglumatlaryňyz '
                'DZ TAXI ulgamynda saklanýar.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// GUEST HOME
// ============================================================

class PassengerHomeGuest extends StatelessWidget {
  const PassengerHomeGuest({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DZ TAXI')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const RouteBanner(),
            const SizedBox(height: 25),
            const Text(
              'Taksi sargyt etmek üçin hasaba giriň.',
              style: TextStyle(fontSize: 17),
            ),
            const SizedBox(height: 15),
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AuthScreen(),
                  ),
                );
              },
              child: const Text('Ulgama girmek'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// PASSENGER HOME
// ============================================================

class PassengerHome extends StatefulWidget {
  final User user;
  final bool darkMode;
  final Function(bool) onThemeChanged;

  const PassengerHome({
    super.key,
    required this.user,
    required this.darkMode,
    required this.onThemeChanged,
  });

  @override
  State<PassengerHome> createState() => _PassengerHomeState();
}

class _PassengerHomeState extends State<PassengerHome> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      PassengerPage(user: widget.user),
      RideHistoryPage(user: widget.user),
      SettingsPage(
        user: widget.user,
        darkMode: widget.darkMode,
        onThemeChanged: widget.onThemeChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_taxi_outlined),
            selectedIcon: Icon(Icons.local_taxi),
            label: 'Taksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Sargytlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Sazlamalar',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ROUTE BANNER
// ============================================================

class RouteBanner extends StatelessWidget {
  const RouteBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF087D50),
            Color(0xFF16B879),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -10,
            bottom: -20,
            child: Icon(
              Icons.location_city,
              size: 180,
              color: Colors.white12,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DZ TAXI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Daşoguz boýunça syýahatyňyzy başlaň',
                  style: TextStyle(color: Colors.white),
                ),
                const Spacer(),
                Row(
                  children: const [
                    Icon(Icons.location_on, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'Daşoguz, Türkmenistan',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// PASSENGER PAGE
// ============================================================

class PassengerPage extends StatelessWidget {
  final User user;

  const PassengerPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final name = user.displayName?.isNotEmpty == true
        ? user.displayName!
        : 'Müşderi';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Salam!',
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 25,
                backgroundImage: user.photoURL != null
                    ? NetworkImage(user.photoURL!)
                    : null,
                child: user.photoURL == null
                    ? const Icon(Icons.person)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const RouteBanner(),
          const SizedBox(height: 24),
          const Text(
            'Nirä gitmek isleýärsiňiz?',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: const [
                Row(
                  children: [
                    Icon(Icons.my_location, color: Colors.green),
                    SizedBox(width: 12),
                    Text('Ugramaly ýer'),
                  ],
                ),
                Divider(height: 28),
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Barmaly ýer'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 55,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RideRequestPage(user: user),
                  ),
                );
              },
              icon: const Icon(Icons.local_taxi),
              label: const Text('Taksi sargyt etmek'),
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Hyzmat görnüşleri',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const ServiceCard(
            icon: Icons.directions_car,
            title: 'Economy',
            subtitle: 'Gündelik amatly syýahat',
          ),
          const ServiceCard(
            icon: Icons.airline_seat_recline_extra,
            title: 'Comfort',
            subtitle: 'Has rahat awtoulag',
          ),
          const ServiceCard(
            icon: Icons.directions_car_filled,
            title: 'Business',
            subtitle: 'Ýokary derejeli hyzmat',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SERVICE CARD
// ============================================================

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(icon),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }
}

// ============================================================
// RIDE REQUEST PAGE
// ============================================================

class RideRequestPage extends StatefulWidget {
  final User user;

  const RideRequestPage({super.key, required this.user});

  @override
  State<RideRequestPage> createState() => _RideRequestPageState();
}

class _RideRequestPageState extends State<RideRequestPage> {
  final fromController = TextEditingController();
  final toController = TextEditingController();
  final noteController = TextEditingController();

  String rideType = 'Economy';
  bool privateRide = true;
  bool sending = false;

  final List<String> places = [
    'Daşoguz şäher merkezi',
    'Aeroport',
    'Wokzal',
    'Bazar',
    'Garaşsyzlyk köçesi',
    'Türkmenbaşy köçesi',
    'Awtoulag duralgasy',
  ];

  double get estimatedPrice {
    if (rideType == 'Comfort') return 35;
    if (rideType == 'Business') return 55;
    return 20;
  }

  @override
  void dispose() {
    fromController.dispose();
    toController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> createOrder() async {
    if (fromController.text.trim().isEmpty ||
        toController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ugramaly we barmaly ýerleri giriziň'),
        ),
      );
      return;
    }

    setState(() => sending = true);

    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'passengerId': widget.user.uid,
        'passengerName': widget.user.displayName ?? 'Müşderi',
        'from': fromController.text.trim(),
        'to': toController.text.trim(),
        'note': noteController.text.trim(),
        'rideType': rideType,
        'privateRide': privateRide,
        'estimatedPrice': estimatedPrice,
        'currency': 'TMT',
        'status': 'searching',
        'driverId': null,
        'paymentMethod': 'direct',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 55,
          ),
          title: const Text('Sargyt kabul edildi'),
          content: const Text(
            'Sargydyňyz ulgamda döredildi. '
            'Sürüjiniň tassyklamagyna garaşyň.',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('Bolýar'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sargyt döredilmedi: $e')),
      );
    }

    if (mounted) setState(() => sending = false);
  }

  Widget placeField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Taksi sargyt etmek')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const RouteBanner(),
          const SizedBox(height: 22),
          placeField(
            'Ugramaly ýer',
            fromController,
            Icons.my_location,
          ),
          const SizedBox(height: 14),
          placeField(
            'Barmaly ýer',
            toController,
            Icons.location_on,
          ),
          const SizedBox(height: 10),
          const Text(
            'Ýer saýlamak üçin mysallar:',
            style: TextStyle(color: Colors.grey),
          ),
          Wrap(
            spacing: 7,
            children: places.map((place) {
              return ActionChip(
                label: Text(place),
                onPressed: () {
                  if (fromController.text.isEmpty) {
                    fromController.text = place;
                  } else {
                    toController.text = place;
                  }
                  setState(() {});
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          const Text(
            'Awtoulag görnüşi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 10),
          ...['Economy', 'Comfort', 'Business'].map((type) {
            return RadioListTile<String>(
              value: type,
              groupValue: rideType,
              title: Text(type),
              secondary: Icon(
                type == 'Economy'
                    ? Icons.directions_car
                    : type == 'Comfort'
                        ? Icons.airline_seat_recline_extra
                        : Icons.directions_car_filled,
              ),
              onChanged: (value) {
                if (value != null) setState(() => rideType = value);
              },
            );
          }),
          SwitchListTile(
            value: privateRide,
            onChanged: (value) {
              setState(() => privateRide = value);
            },
            title: const Text('Şahsy syýahat'),
            subtitle: const Text(
              'Awtoulagda başga ýolagçy bolmaz',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Goşmaça bellik (islege görä)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Takmynan başlangyç baha'),
                  const SizedBox(height: 8),
                  Text(
                    '${estimatedPrice.toStringAsFixed(0)} TMT',
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF13A66B),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Soňky töleg müşderi bilen sürüjiniň arasynda '
                    'göni ylalaşylýar.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 55,
            child: FilledButton(
              onPressed: sending ? null : createOrder,
              child: sending
                  ? const CircularProgressIndicator()
                  : const Text('Sargydy tassyklamak'),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// RIDE HISTORY
// ============================================================

class RideHistoryPage extends StatelessWidget {
  final User user;

  const RideHistoryPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final query = FirebaseFirestore.instance
        .collection('orders')
        .where('passengerId', isEqualTo: user.uid);

    return Scaffold(
      appBar: AppBar(title: const Text('Sargytlarym')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Maglumatlary alyp bolmady'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!.docs;

          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 65, color: Colors.grey),
                  SizedBox(height: 15),
                  Text('Sargyt taryhy entek boş'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final data = orders[index].data();

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.local_taxi),
                  ),
                  title: Text(
                    '${data['from'] ?? ''} → ${data['to'] ?? ''}',
                    maxLines: 2,
                  ),
                  subtitle: Text(
                    '${data['rideType'] ?? 'Economy'} • '
                    '${data['status'] ?? 'searching'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Sargyt maglumatlary'),
                        content: Text(
                          'Ugramaly ýer: ${data['from']}\n'
                          'Barmaly ýer: ${data['to']}\n'
                          'Awtoulag: ${data['rideType']}\n'
                          'Baha: ${data['estimatedPrice']} TMT\n'
                          'Ýagdaýy: ${data['status']}',
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================
// SETTINGS PAGE
// ============================================================

class SettingsPage extends StatelessWidget {
  final User user;
  final bool darkMode;
  final Function(bool) onThemeChanged;

  const SettingsPage({
    super.key,
    required this.user,
    required this.darkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sazlamalar')),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                radius: 27,
                backgroundImage: user.photoURL != null
                    ? NetworkImage(user.photoURL!)
                    : null,
                child: user.photoURL == null
                    ? const Icon(Icons.person)
                    : null,
              ),
              title: Text(user.displayName ?? 'Ulanyjy'),
              subtitle: Text(user.email ?? 'E-poçta ýok'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfilePage(user: user),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 15),
          const SettingsSection(title: 'Hasap'),
          SettingsTile(
            icon: Icons.person_outline,
            title: 'Profilim',
            subtitle: 'Şahsy maglumatlar',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfilePage(user: user),
                ),
              );
            },
          ),
          SettingsTile(
            icon: Icons.drive_eta,
            title: 'Sürüji bolmak',
            subtitle: 'Sürüji hökmünde hasaba durmak',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DriverRegistrationPage(user: user),
                ),
              );
            },
          ),
          const SettingsSection(title: 'Programma'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Garaňky tema'),
            value: darkMode,
            onChanged: onThemeChanged,
          ),
          SettingsTile(
            icon: Icons.language,
            title: 'Dil',
            subtitle: 'Türkmençe',
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Dil saýlaň'),
                  content: const Text(
                    'Häzirki görnüş: Türkmençe.\n'
                    'Rus we iňlis dilleri indiki tapgyrda goşular.',
                  ),
                ),
              );
            },
          ),
          const SettingsSection(title: 'Kömek'),
          SettingsTile(
            icon: Icons.support_agent,
            title: 'Biz bilen habarlaşyň',
            subtitle: 'Kömek we goldaw',
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => const AlertDialog(
                  title: Text('DZ TAXI goldawy'),
                  content: Text(
                    'Goldaw hyzmaty taýýarlanylýar.',
                  ),
                ),
              );
            },
          ),
          SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Gizlinlik',
            subtitle: 'Maglumatlaryň goragy',
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => const AlertDialog(
                  title: Text('Gizlinlik'),
                  content: Text(
                    'Ulanyjy maglumatlary diňe hyzmaty '
                    'üýtgetmek we sargytlary dolandyrmak üçin ulanylýar.',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () async {
                await AuthService.signOut();
              },
              icon: const Icon(Icons.logout),
              label: const Text('Ulgamdan çykmak'),
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'DZ TAXI • Version 1.0.0',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SETTINGS SECTION
// ============================================================

class SettingsSection extends StatelessWidget {
  final String title;

  const SettingsSection({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 18,
        bottom: 8,
        left: 8,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF13A66B),
        ),
      ),
    );
  }
}

// ============================================================
// SETTINGS TILE
// ============================================================

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

// ============================================================
// PROFILE PAGE
// ============================================================

class ProfilePage extends StatelessWidget {
  final User user;

  const ProfilePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profilim')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 48,
            backgroundImage:
                user.photoURL != null ? NetworkImage(user.photoURL!) : null,
            child: user.photoURL == null
                ? const Icon(Icons.person, size: 48)
                : null,
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              user.displayName ?? 'Ulanyjy',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 25),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Ady'),
                  subtitle: Text(user.displayName ?? 'Görkezilmedik'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email),
                  title: const Text('E-poçta'),
                  subtitle: Text(user.email ?? 'Ýok'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.verified_user),
                  title: const Text('Hasap ID'),
                  subtitle: SelectableText(user.uid),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// DRIVER REGISTRATION
// ============================================================

class DriverRegistrationPage extends StatefulWidget {
  final User user;

  const DriverRegistrationPage({
    super.key,
    required this.user,
  });

  @override
  State<DriverRegistrationPage> createState() =>
      _DriverRegistrationPageState();
}

class _DriverRegistrationPageState
    extends State<DriverRegistrationPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final carController = TextEditingController();
  final plateController = TextEditingController();
  final licenseController = TextEditingController();

  bool loading = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    carController.dispose();
    plateController.dispose();
    licenseController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        carController.text.trim().isEmpty ||
        plateController.text.trim().isEmpty ||
        licenseController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ähli maglumatlary dolduryň'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseFirestore.instance
          .collection('driverApplications')
          .doc(widget.user.uid)
          .set({
        'uid': widget.user.uid,
        'name': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'car': carController.text.trim(),
        'plate': plateController.text.trim(),
        'license': licenseController.text.trim(),
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 50,
          ),
          title: const Text('Arza ugradyldy'),
          content: const Text(
            'Sürüji bolmak üçin arzaňyz kabul edildi. '
            'Administrator tarapyndan barlanar.',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('Bolýar'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Arza ugradylmady: $e')),
      );
    }

    if (mounted) setState(() => loading = false);
  }

  Widget field(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sürüji hasaby')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.directions_car,
            size: 65,
            color: Color(0xFF13A66B),
          ),
          const SizedBox(height: 15),
          const Text(
            'DZ TAXI sürüjisi boluň',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Maglumatlaryňyzy giriziň. Arzaňyz tassyklanmaga iberiler.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 25),
          field('Doly adyňyz', nameController, Icons.person),
          field('Telefon belgiňiz', phoneController, Icons.phone),
          field('Awtoulagyň görnüşi', carController, Icons.directions_car),
          field('Awtoulag belgisi', plateController, Icons.numbers),
          field('Sürüjilik şahadatnamasy', licenseController, Icons.badge),
          const SizedBox(height: 10),
          SizedBox(
            height: 55,
            child: FilledButton(
              onPressed: loading ? null : submit,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Arza ibermek'),
            ),
          ),
        ],
      ),
    );
  }
}
