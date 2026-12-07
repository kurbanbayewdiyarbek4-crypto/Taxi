import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

const brand = Color(0xFF087F45);
const cityCenter = LatLng(41.8333, 59.9667);
final auth = FirebaseAuth.instance;
final db = FirebaseFirestore.instance;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await GoogleSignIn.instance.initialize();
  runApp(const DzTaxiApp());
}

class DzTaxiApp extends StatefulWidget {
  const DzTaxiApp({super.key});
  @override
  State<DzTaxiApp> createState() => _DzTaxiAppState();
}

class _DzTaxiAppState extends State<DzTaxiApp> {
  ThemeMode mode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    final light = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: brand),
      scaffoldBackgroundColor: const Color(0xFFF5F7F5),
      appBarTheme: const AppBarTheme(centerTitle: false),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
    final dark = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: brand,
        brightness: Brightness.dark,
      ),
    );
    return MaterialApp(
      title: 'DZ TAXI',
      debugShowCheckedModeBanner: false,
      theme: light,
      darkTheme: dark,
      themeMode: mode,
      home: SplashPage(
        onThemeChanged: (v) => setState(() => mode = v),
        themeMode: mode,
      ),
    );
  }
}

class SplashPage extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;
  final ThemeMode themeMode;
  const SplashPage({super.key, required this.onThemeChanged, required this.themeMode});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => PassengerHome(
          onThemeChanged: widget.onThemeChanged,
          themeMode: widget.themeMode,
        ),
      ));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(fit: StackFit.expand, children: [
      Container(decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF064D2D), Color(0xFF0B9A55)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
      )),
      const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.local_taxi_rounded, color: Colors.white, size: 82),
        SizedBox(height: 12),
        Text('DZ TAXI', style: TextStyle(color: Colors.white, fontSize: 38,
          fontWeight: FontWeight.w900, letterSpacing: 3)),
        SizedBox(height: 8),
        Text('Daşoguzdan başlaýar', style: TextStyle(color: Colors.white70, fontSize: 16)),
        SizedBox(height: 30),
        SizedBox(width: 24, height: 24, child: CircularProgressIndicator(
          color: Colors.white, strokeWidth: 2)),
      ])),
    ]),
  );
}

class Place {
  final String name;
  final LatLng point;
  const Place(this.name, this.point);
}

const places = <Place>[
  Place('Daşoguz şäher merkezi', LatLng(41.8333, 59.9667)),
  Place('Ak bazar', LatLng(41.8420, 59.9740)),
  Place('Baý bazar', LatLng(41.8255, 59.9580)),
  Place('Ruhýet köşgi', LatLng(41.8390, 59.9510)),
  Place('Daşoguz howa menzili', LatLng(41.7590, 59.8350)),
  Place('Demir ýol menzili', LatLng(41.8400, 59.9800)),
  Place('Gorogly köçesi', LatLng(41.8310, 59.9700)),
  Place('Köneürgenç', LatLng(42.3270, 59.1540)),
  Place('Şabat', LatLng(41.6500, 59.9000)),
  Place('Akdepe', LatLng(42.0550, 59.3850)),
];

enum RideClass { economy, comfort, business }

extension RideClassInfo on RideClass {
  String get title => switch (this) {
    RideClass.economy => 'Ekonom',
    RideClass.comfort => 'Komfort',
    RideClass.business => 'Business',
  };
  String get detail => switch (this) {
    RideClass.economy => 'Amatly gündelik syýahat',
    RideClass.comfort => 'Has giň we rahat awtoulag',
    RideClass.business => 'Ýokary derejeli hyzmat',
  };
  double get multiplier => switch (this) {
    RideClass.economy => 1.0,
    RideClass.comfort => 1.35,
    RideClass.business => 1.8,
  };
  IconData get icon => switch (this) {
    RideClass.economy => Icons.directions_car,
    RideClass.comfort => Icons.airline_seat_recline_extra,
    RideClass.business => Icons.workspace_premium,
  };
}

class FareCalculator {
  static int calculate(LatLng from, LatLng to, RideClass type, {bool privateRide = true}) {
    final km = const Distance().as(LengthUnit.Kilometer, from, to);
    final base = 8 + (km * 2.2);
    final privateMultiplier = privateRide ? 1.0 : 0.8;
    return (base * type.multiplier * privateMultiplier).ceil().clamp(10, 100000).toInt();
  }
}

class PassengerHome extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;
  final ThemeMode themeMode;
  const PassengerHome({super.key, required this.onThemeChanged, required this.themeMode});
  @override
  State<PassengerHome> createState() => _PassengerHomeState();
}

class _PassengerHomeState extends State<PassengerHome> {
  final mapController = MapController();
  Place? destination;
  LatLng pickup = cityCenter;
  String pickupLabel = 'Daşoguz şäher merkezi';
  RideClass rideClass = RideClass.economy;
  bool privateRide = true;
  bool gettingLocation = false;

  int get fare => destination == null ? 0 :
      FareCalculator.calculate(pickup, destination!.point, rideClass, privateRide: privateRide);

  Future<void> locateMe() async {
    setState(() => gettingLocation = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Ýerleşýän ýeriň hyzmaty öçürilen');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        throw Exception('Ýerleşýän ýeri ulanmaga rugsat berilmedi');
      }
      final p = await Geolocator.getCurrentPosition();
      pickup = LatLng(p.latitude, p.longitude);
      pickupLabel = 'Häzirki ýerleşýän ýerim';
      mapController.move(pickup, 14);
    } catch (e) {
      if (mounted) _message(e.toString().replaceFirst('Exception: ', ''));
    }
    if (mounted) setState(() => gettingLocation = false);
  }

  void _message(String value) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(value)));

  Future<void> requestRide() async {
    if (destination == null) {
      _message('Ilki barmaly ýeriňizi saýlaň');
      return;
    }
    if (auth.currentUser == null) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthPage()));
      if (auth.currentUser == null) return;
    }
    final user = auth.currentUser!;
    final data = {
      'passengerId': user.uid,
      'passengerName': user.displayName ?? 'Ýolagçy',
      'passengerPhoto': user.photoURL ?? '',
      'pickupLabel': pickupLabel,
      'destination': destination!.name,
      'pickupLat': pickup.latitude,
      'pickupLng': pickup.longitude,
      'destinationLat': destination!.point.latitude,
      'destinationLng': destination!.point.longitude,
      'rideClass': rideClass.title,
      'privateRide': privateRide,
      'fareTmt': fare,
      'status': 'searching',
      'driverId': null,
      'paymentMethod': 'cash_between_passenger_and_driver',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      final ref = await db.collection('orders').add(data);
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => RideStatusPage(orderId: ref.id)));
    } catch (e) {
      _message('Sargyt döredilmedi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DZ TAXI', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
        actions: [
          IconButton(tooltip: 'Sargytlar taryhy', icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryPage()))),
          IconButton(tooltip: 'Sozlamalar', icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
              SettingsPage(onThemeChanged: widget.onThemeChanged, themeMode: widget.themeMode)))),
        ],
      ),
      body: Column(children: [
        Expanded(flex: 5, child: FlutterMap(
          mapController: mapController,
          options: const MapOptions(initialCenter: cityCenter, initialZoom: 12),
          children: [
            TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.dztaxi.dztaxi'),
            MarkerLayer(markers: [
              Marker(point: pickup, width: 42, height: 42,
                child: const Icon(Icons.my_location, color: brand, size: 36)),
              if (destination != null) Marker(point: destination!.point, width: 42, height: 42,
                child: const Icon(Icons.location_on, color: Colors.red, size: 40)),
            ]),
          ],
        )),
        Expanded(flex: 6, child: ListView(padding: const EdgeInsets.fromLTRB(14, 8, 14, 18), children: [
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [
            Row(children: [
              const Icon(Icons.trip_origin, color: brand),
              const SizedBox(width: 10),
              Expanded(child: Text(pickupLabel, style: const TextStyle(fontWeight: FontWeight.w600))),
              IconButton(onPressed: gettingLocation ? null : locateMe,
                icon: gettingLocation ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.gps_fixed)),
            ]),
            const Divider(),
            Row(children: [
              const Icon(Icons.location_on, color: Colors.red),
              const SizedBox(width: 10),
              Expanded(child: DropdownButton<Place>(
                isExpanded: true, value: destination, hint: const Text('Nirä gitmeli?'),
                underline: const SizedBox.shrink(),
                items: places.map((p) => DropdownMenuItem(value: p, child: Text(p.name,
                  overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) {
                  setState(() => destination = v);
                  if (v != null) mapController.move(v.point, 13);
                },
              )),
            ]),
          ]))),
          const Padding(padding: EdgeInsets.fromLTRB(4, 8, 4, 4),
            child: Text('Awtoulag görnüşi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ...RideClass.values.map((v) => Card(
            child: RadioListTile<RideClass>(
              value: v, groupValue: rideClass, onChanged: (x) => setState(() => rideClass = x!),
              secondary: Icon(v.icon, color: brand, size: 30),
              title: Text(v.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(v.detail),
              controlAffinity: ListTileControlAffinity.trailing,
            ),
          )),
          Card(child: SwitchListTile(
            value: privateRide, onChanged: (v) => setState(() => privateRide = v),
            title: const Text('Diňe özüm üçin'),
            subtitle: const Text('Awtoulagy başga ýolagçy bilen paýlaşma'),
            secondary: const Icon(Icons.lock_outline, color: brand),
          )),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Takmynan nyrh', style: TextStyle(color: Colors.grey)),
              Text('Ýol we awtoulag görnüşine görä', style: TextStyle(fontSize: 12)),
            ])),
            Text(destination == null ? '— TMT' : '$fare TMT',
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: brand)),
          ]))),
          SizedBox(height: 54, child: FilledButton.icon(
            onPressed: requestRide, icon: const Icon(Icons.local_taxi),
            label: const Text('Taksi çagyr', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          )),
          const SizedBox(height: 8),
          const Text('Töleg müşderi bilen sürüjiniň arasynda özara ylalaşyk esasynda amala aşyrylýar.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ])),
      ]),
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final phone = TextEditingController(text: '+90');
  final sms = TextEditingController();
  String? verificationId;
  int? resendToken;
  bool busy = false;
  bool sent = false;

  void message(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> googleLogin() async {
    setState(() => busy = true);
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null) throw Exception('Google ID token tapylmady. Firebase OAuth sazlamasyny barlaň.');
      final credential = GoogleAuthProvider.credential(idToken: token);
      await auth.signInWithCredential(credential);
      await _saveUser();
      if (mounted) Navigator.pop(context);
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) message('Google giriş ýalňyşlygy: ${e.code}');
    } on FirebaseAuthException catch (e) {
      message('Firebase: ${e.message ?? e.code}');
    } catch (e) {
      message('Giriş şowsuz: $e');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> sendSms() async {
    final number = phone.text.replaceAll(' ', '').trim();
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(number)) {
      message('Telefon belgisini +90 ýa-da +993 bilen doly ýazyň.');
      return;
    }
    setState(() => busy = true);
    try {
      await auth.verifyPhoneNumber(
        phoneNumber: number,
        timeout: const Duration(seconds: 60),
        forceResendingToken: resendToken,
        verificationCompleted: (credential) async {
          await auth.signInWithCredential(credential);
          await _saveUser();
          if (mounted) Navigator.pop(context);
        },
        verificationFailed: (e) => message('SMS ýalňyşlygy: ${e.message ?? e.code}'),
        codeSent: (id, token) {
          if (!mounted) return;
          setState(() { verificationId = id; resendToken = token; sent = true; });
          message('SMS kody iberildi.');
        },
        codeAutoRetrievalTimeout: (id) => verificationId = id,
      );
    } catch (e) { message('SMS iberilmedi: $e'); }
    if (mounted) setState(() => busy = false);
  }

  Future<void> verifySms() async {
    if (verificationId == null || sms.text.trim().length < 6) {
      message('6 belgili SMS koduny giriziň.');
      return;
    }
    setState(() => busy = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId!, smsCode: sms.text.trim());
      await auth.signInWithCredential(credential);
      await _saveUser();
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      message('Tassyklama şowsuz: ${e.message ?? e.code}');
    } catch (e) { message('Ýalňyşlyk: $e'); }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _saveUser() async {
    final u = auth.currentUser;
    if (u == null) return;
    await db.collection('users').doc(u.uid).set({
      'uid': u.uid, 'name': u.displayName ?? 'Täze ulanyjy',
      'email': u.email ?? '', 'phone': u.phoneNumber ?? '',
      'photoUrl': u.photoURL ?? '', 'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  void dispose() { phone.dispose(); sms.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('DZ TAXI hasaby')),
    body: ListView(padding: const EdgeInsets.all(22), children: [
      const Icon(Icons.account_circle_outlined, size: 70, color: brand),
      const SizedBox(height: 12),
      const Text('Hasabyňyza giriň', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 22),
      SizedBox(height: 52, child: OutlinedButton.icon(
        onPressed: busy ? null : googleLogin,
        icon: const Icon(Icons.g_mobiledata, size: 30),
        label: const Text('Google hasaby bilen girmek'),
      )),
      const Padding(padding: EdgeInsets.symmetric(vertical: 18), child: Row(children: [
        Expanded(child: Divider()), Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('ýa-da')),
        Expanded(child: Divider()),
      ])),
      TextField(controller: phone, keyboardType: TextInputType.phone,
        enabled: !sent, decoration: const InputDecoration(
          labelText: 'Telefon belgisi', hintText: '+90 5XX XXX XX XX',
          helperText: 'Türkiýe: +90  |  Türkmenistan: +993',
          border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone))),
      if (sent) ...[
        const SizedBox(height: 14),
        TextField(controller: sms, keyboardType: TextInputType.number, maxLength: 6,
          decoration: const InputDecoration(labelText: 'SMS kody', border: OutlineInputBorder())),
      ],
      const SizedBox(height: 14),
      SizedBox(height: 52, child: FilledButton(
        onPressed: busy ? null : (sent ? verifySms : sendSms),
        child: busy ? const CircularProgressIndicator(color: Colors.white) :
          Text(sent ? 'Kody tassyklamak' : 'SMS koduny ibermek'),
      )),
      if (sent) TextButton(onPressed: busy ? null : () {
        setState(() { sent = false; verificationId = null; sms.clear(); });
      }, child: const Text('Başga belgä SMS ibermek')),
      const SizedBox(height: 16),
      const Text('Hasap maglumatlaryňyz Firebase Authentication arkaly goragly saklanýar.',
        textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
    ]),
  );
}

class RideStatusPage extends StatelessWidget {
  final String orderId;
  const RideStatusPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sargyt ýagdaýy')),
    body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: db.collection('orders').doc(orderId).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Ýalňyşlyk: ${snapshot.error}'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final d = snapshot.data!.data();
        if (d == null) return const Center(child: Text('Sargyt tapylmady'));
        final status = d['status'] ?? 'searching';
        final title = switch (status) {
          'searching' => 'Sürüji gözlenýär',
          'accepted' => 'Sürüji sargydy kabul etdi',
          'arrived' => 'Sürüji geldi',
          'started' => 'Syýahat başlandy',
          'completed' => 'Syýahat tamamlandy',
          'cancelled' => 'Sargyt ýatyryldy',
          _ => 'Sargyt ýagdaýy',
        };
        return ListView(padding: const EdgeInsets.all(22), children: [
          Icon(status == 'searching' ? Icons.search : Icons.local_taxi,
            size: 76, color: brand),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 22),
          _info('Nireden', d['pickupLabel'] ?? ''),
          _info('Nirä', d['destination'] ?? ''),
          _info('Awtoulag', d['rideClass'] ?? ''),
          _info('Baha', '${d['fareTmt'] ?? 0} TMT'),
          _info('Ýolagçy görnüşi', d['privateRide'] == true ? 'Diňe özüm üçin' : 'Paýlaşylýan'),
          if (status == 'accepted' || status == 'arrived' || status == 'started')
            FilledButton.icon(onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => RideChatPage(orderId: orderId))),
              icon: const Icon(Icons.chat), label: const Text('Sürüji bilen habarlaşmak')),
          if (status == 'searching')
            OutlinedButton(onPressed: () => db.collection('orders').doc(orderId).update({
              'status': 'cancelled', 'updatedAt': FieldValue.serverTimestamp(),
            }), child: const Text('Sargydy ýatyrmak')),
        ]);
      },
    ),
  );

  Widget _info(String a, String b) => Card(child: ListTile(title: Text(a),
    subtitle: Text(b, style: const TextStyle(fontWeight: FontWeight.w600))));
}

class RideChatPage extends StatefulWidget {
  final String orderId;
  const RideChatPage({super.key, required this.orderId});
  @override
  State<RideChatPage> createState() => _RideChatPageState();
}

class _RideChatPageState extends State<RideChatPage> {
  final controller = TextEditingController();

  Future<void> send() async {
    final text = controller.text.trim();
    if (text.isEmpty || auth.currentUser == null) return;
    controller.clear();
    await db.collection('orders').doc(widget.orderId).collection('messages').add({
      'text': text, 'senderId': auth.currentUser!.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  void dispose() { controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Syýahat çaty')),
    body: Column(children: [
      const Padding(padding: EdgeInsets.all(10), child: Text('Telefon belgileri gizlin saklanýar.',
        style: TextStyle(color: brand))),
      Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('orders').doc(widget.orderId).collection('messages')
          .orderBy('createdAt').snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          return ListView.builder(padding: const EdgeInsets.all(12), itemCount: docs.length,
            itemBuilder: (_, i) {
              final m = docs[i].data();
              final mine = m['senderId'] == auth.currentUser?.uid;
              return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                child: Card(color: mine ? Theme.of(context).colorScheme.primaryContainer : null,
                  child: Padding(padding: const EdgeInsets.all(12), child: Text(m['text'] ?? ''))));
            });
        },
      )),
      SafeArea(child: Padding(padding: const EdgeInsets.all(10), child: Row(children: [
        Expanded(child: TextField(controller: controller, decoration: const InputDecoration(
          hintText: 'Habar ýazyň...', border: OutlineInputBorder()))),
        IconButton(onPressed: send, icon: const Icon(Icons.send, color: brand)),
      ]))),
    ]),
  );
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    if (user == null) return Scaffold(appBar: AppBar(title: const Text('Sargytlar taryhy')),
      body: const Center(child: Text('Taryhy görmek üçin hasaba giriň')));
    return Scaffold(appBar: AppBar(title: const Text('Sargytlar taryhy')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('orders').where('passengerId', isEqualTo: user.uid).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Ýalňyşlyk: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (snap.data!.docs.isEmpty) return const Center(child: Text('Entäk sargyt ýok'));
          return ListView.builder(itemCount: snap.data!.docs.length,
            itemBuilder: (_, i) {
              final d = snap.data!.docs[i].data();
              return Card(child: ListTile(leading: const Icon(Icons.local_taxi, color: brand),
                title: Text('${d['pickupLabel'] ?? ''} → ${d['destination'] ?? ''}'),
                subtitle: Text('${d['rideClass'] ?? ''} • ${d['status'] ?? ''}'),
                trailing: Text('${d['fareTmt'] ?? 0} TMT')));
            });
        },
      ));
  }
}


class DriverPortalPage extends StatelessWidget {
  const DriverPortalPage({super.key});

  Future<void> _setOnline(bool value) async {
    final user = auth.currentUser;
    if (user == null) return;
    await db.collection('drivers').doc(user.uid).update({'online': value});
  }

  Future<void> _accept(BuildContext context, String orderId) async {
    final user = auth.currentUser;
    if (user == null) return;
    try {
      final driver = await db.collection('drivers').doc(user.uid).get();
      if (driver.data()?['approved'] != true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sürüji hasaby entek tassyklanmady')),
        );
        return;
      }
      await db.collection('orders').doc(orderId).update({
        'driverId': user.uid,
        'driverName': driver.data()?['name'] ?? 'Sürüji',
        'status': 'accepted',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sargyt kabul edilmedi: $e')));
    }
  }

  Future<void> _changeStatus(BuildContext context, String orderId, String status) async {
    try {
      await db.collection('orders').doc(orderId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ýalňyşlyk: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    if (user == null) {
      return Scaffold(appBar: AppBar(title: const Text('Sürüji paneli')),
        body: const Center(child: Text('Ilki hasaba giriň')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Sürüji paneli')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: db.collection('drivers').doc(user.uid).snapshots(),
        builder: (context, driverSnap) {
          if (!driverSnap.hasData) return const Center(child: CircularProgressIndicator());
          final driver = driverSnap.data?.data();
          if (driver == null) return const Center(child: Text('Sürüji profili tapylmady'));
          if (driver['approved'] != true) {
            return const Center(child: Padding(padding: EdgeInsets.all(24),
              child: Text('Sürüji hasabyňyz barlagda. Tassyklanylandan soň sargytlary kabul edip bilersiňiz.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 17))));
          }
          return Column(children: [
            Card(margin: const EdgeInsets.all(12), child: SwitchListTile(
              value: driver['online'] == true,
              onChanged: _setOnline,
              title: const Text('Işe taýýar / Onlaýn'),
              subtitle: Text(driver['online'] == true ? 'Täze sargytlary görýärsiňiz' : 'Siz häzir oflaýn'),
              secondary: const Icon(Icons.toggle_on, color: brand),
            )),
            Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db.collection('orders').where('status', isEqualTo: 'searching').snapshots(),
              builder: (context, ordersSnap) {
                if (ordersSnap.hasError) return Center(child: Text('Ýalňyşlyk: ${ordersSnap.error}'));
                if (!ordersSnap.hasData) return const Center(child: CircularProgressIndicator());
                final orders = ordersSnap.data!.docs;
                if (driver['online'] != true) return const Center(child: Text('Sargyt almak üçin onlaýn boluň'));
                if (orders.isEmpty) return const Center(child: Text('Häzir täze sargyt ýok'));
                return ListView.builder(itemCount: orders.length, itemBuilder: (_, i) {
                  final order = orders[i];
                  final d = order.data();
                  return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Padding(padding: const EdgeInsets.all(14), child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${d['pickupLabel'] ?? ''} → ${d['destination'] ?? ''}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('${d['rideClass'] ?? ''} • ${d['fareTmt'] ?? 0} TMT'),
                        Text(d['privateRide'] == true ? 'Diňe bir ýolagçy' : 'Paýlaşylýan syýahat'),
                        const SizedBox(height: 10),
                        SizedBox(width: double.infinity, child: FilledButton(
                          onPressed: () => _accept(context, order.id),
                          child: const Text('Sargydy kabul etmek'))),
                      ])));
                });
              },
            )),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db.collection('orders').where('driverId', isEqualTo: user.uid).snapshots(),
              builder: (context, activeSnap) {
                if (!activeSnap.hasData || activeSnap.data!.docs.isEmpty) return const SizedBox.shrink();
                final activeDocs = activeSnap.data!.docs.where((x) =>
                  ['accepted', 'arrived', 'started'].contains(x.data()['status'])).toList();
                if (activeDocs.isEmpty) return const SizedBox.shrink();
                final doc = activeDocs.first;
                final d = doc.data();
                final status = d['status'];
                final next = status == 'accepted' ? 'arrived' : status == 'arrived' ? 'started' : 'completed';
                final label = status == 'accepted' ? 'Ýolagçynyň ýanyna geldim' :
                  status == 'arrived' ? 'Syýahaty başlat' : 'Syýahaty tamamla';
                return Card(margin: const EdgeInsets.all(12), child: ListTile(
                  title: Text('${d['destination'] ?? 'Sargyt'}'),
                  subtitle: Text('Ýagdaý: $status'),
                  trailing: FilledButton(onPressed: () => _changeStatus(context, doc.id, next), child: Text(label)),
                ));
              },
            ),
          ]);
        },
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  final ValueChanged<ThemeMode> onThemeChanged;
  final ThemeMode themeMode;
  const SettingsPage({super.key, required this.onThemeChanged, required this.themeMode});

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    return Scaffold(appBar: AppBar(title: const Text('Sozlamalar')),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Card(child: ListTile(
          leading: CircleAvatar(backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
            child: user?.photoURL == null ? const Icon(Icons.person) : null),
          title: Text(user?.displayName ?? 'Profil / Hasaba girmek'),
          subtitle: Text(user?.email ?? user?.phoneNumber ?? 'Google ýa-da telefon arkaly giriş'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage())),
        )),
        const Padding(padding: EdgeInsets.fromLTRB(8, 18, 8, 6),
          child: Text('UMUMY', style: TextStyle(color: brand, fontWeight: FontWeight.bold))),
        Card(child: SwitchListTile(
          secondary: const Icon(Icons.dark_mode_outlined),
          title: const Text('Gijeki görnüş'),
          value: themeMode == ThemeMode.dark,
          onChanged: (v) => onThemeChanged(v ? ThemeMode.dark : ThemeMode.light),
        )),
        Card(child: ListTile(leading: const Icon(Icons.history), title: const Text('Sargytlar taryhy'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryPage())))),
        const Padding(padding: EdgeInsets.fromLTRB(8, 18, 8, 6),
          child: Text('SÜRÜJI BÖLÜMI', style: TextStyle(color: brand, fontWeight: FontWeight.bold))),
        Card(child: ListTile(leading: const Icon(Icons.dashboard_outlined, color: brand),
          title: const Text('Sürüji paneli'),
          subtitle: const Text('Diňe tassyklanan sürüjiler üçin'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverPortalPage())))),
        Card(child: ListTile(leading: const Icon(Icons.drive_eta, color: brand),
          title: const Text('Sürüji hökmünde goşulmak'),
          subtitle: const Text('Awtoulag we şahsy maglumatlary ibermek'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverRegistrationPage())))),
        const Padding(padding: EdgeInsets.fromLTRB(8, 18, 8, 6),
          child: Text('KÖMEK WE HOWPSUZLYK', style: TextStyle(color: brand, fontWeight: FontWeight.bold))),
        Card(child: ListTile(leading: const Icon(Icons.support_agent), title: const Text('Biz bilen habarlaşyň'),
          subtitle: const Text('Kömek we teklipler'), onTap: () => _dialog(context, 'Kömek merkezi',
            'Soraglaryňyz we teklipleriňiz üçin DZ TAXI goldaw toparyna ýüz tutuň.'))),
        Card(child: ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: const Text('Gizlinlik we howpsuzlyk'),
          onTap: () => _dialog(context, 'Gizlinlik',
            'Telefon belgileri beýleki ulanyjylara görkezilmeýär. Hasap maglumatlary Firebase Authentication arkaly dolandyrylýar.'))),
        Card(child: ListTile(leading: const Icon(Icons.info_outline), title: const Text('Programma barada'),
          subtitle: const Text('DZ TAXI • Synag wersiýasy'))),
        if (user != null) Card(child: ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Hasapdan çykmak'),
          onTap: () async {
            await GoogleSignIn.instance.signOut();
            await auth.signOut();
            if (context.mounted) Navigator.pop(context);
          },
        )),
      ]),
    );
  }

  void _dialog(BuildContext context, String title, String body) {
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(title),
      content: Text(body), actions: [TextButton(onPressed: () => Navigator.pop(context),
        child: const Text('Ýap'))]));
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    if (user == null) return Scaffold(appBar: AppBar(title: const Text('Profil')),
      body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
        mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.person_outline, size: 72, color: brand),
          const Text('Hasabyňyz ýok', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text('Google hasaby ýa-da telefon belgisi bilen hasaba giriň.'),
          const SizedBox(height: 18),
          FilledButton(onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AuthPage())),
            child: const Text('Hasaba girmek / Agza bolmak')),
        ],
      ))));
    return Scaffold(appBar: AppBar(title: const Text('Meniň profilim')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: db.collection('users').doc(user.uid).snapshots(),
        builder: (context, snap) {
          final data = snap.data?.data() ?? {};
          return ListView(padding: const EdgeInsets.all(22), children: [
            CircleAvatar(radius: 48, backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
              child: user.photoURL == null ? const Icon(Icons.person, size: 48) : null),
            const SizedBox(height: 16),
            Center(child: Text(user.displayName ?? data['name'] ?? 'Ulanyjy',
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold))),
            const SizedBox(height: 20),
            _profileInfo(Icons.email_outlined, 'Email', user.email ?? 'Goşulmady'),
            _profileInfo(Icons.phone, 'Telefon', user.phoneNumber ?? 'Goşulmady'),
            _profileInfo(Icons.verified_user_outlined, 'Hasap ID', user.uid),
            const SizedBox(height: 12),
            const Text('Google ýa-da telefon arkaly girilen hasap maglumatlary Firebase bilen sinhronlanýar.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ]);
        },
      ));
  }

  Widget _profileInfo(IconData icon, String title, String value) =>
    Card(child: ListTile(leading: Icon(icon, color: brand), title: Text(title), subtitle: Text(value)));
}

class DriverRegistrationPage extends StatefulWidget {
  const DriverRegistrationPage({super.key});
  @override
  State<DriverRegistrationPage> createState() => _DriverRegistrationPageState();
}

class _DriverRegistrationPageState extends State<DriverRegistrationPage> {
  final name = TextEditingController();
  final car = TextEditingController();
  final color = TextEditingController();
  final plate = TextEditingController();
  final license = TextEditingController();
  RideClass vehicleClass = RideClass.economy;
  final ImagePicker picker = ImagePicker();
  XFile? selectedCarPhoto;
  bool busy = false;

  Future<void> chooseCarPhoto() async {
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 1400);
    if (image != null && mounted) setState(() => selectedCarPhoto = image);
  }

  @override
  void dispose() { name.dispose(); car.dispose(); color.dispose(); plate.dispose(); license.dispose(); super.dispose(); }

  Future<void> submit() async {
    final user = auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ilki profiliňize giriň')));
      return;
    }
    if ([name, car, color, plate, license].any((c) => c.text.trim().isEmpty) || selectedCarPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ähli meýdanlary dolduryň')));
      return;
    }
    setState(() => busy = true);
    try {
      final photoRef = FirebaseStorage.instance.ref().child('driver_cars/${user.uid}/car_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await photoRef.putFile(File(selectedCarPhoto!.path));
      final carPhotoUrl = await photoRef.getDownloadURL();
      await db.collection('drivers').doc(user.uid).set({
        'uid': user.uid, 'name': name.text.trim(), 'car': car.text.trim(),
        'carPhotoUrl': carPhotoUrl,
        'carColor': color.text.trim(), 'plate': plate.text.trim(),
        'licenseInfo': license.text.trim(), 'vehicleClass': vehicleClass.title,
        'photoUrl': user.photoURL ?? '', 'phone': user.phoneNumber ?? '',
        'approved': false, 'online': false, 'rating': 5.0,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (!mounted) return;
      showDialog(context: context, builder: (_) => AlertDialog(
        title: const Text('Maglumatlar iberildi'),
        content: const Text('Sürüji hasabyňyz barlag üçin iberildi. Tassyklanylandan soň sürüji paneli açylar.'),
        actions: [TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); },
          child: const Text('Bolýar'))],
      ));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ýalňyşlyk: $e')));
    }
    if (mounted) setState(() => busy = false);
  }

  Widget input(TextEditingController c, String label, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(controller: c, decoration: InputDecoration(
      labelText: label, prefixIcon: Icon(icon), border: const OutlineInputBorder())),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sürüji hasaba alyş')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Icon(Icons.directions_car_filled, color: brand, size: 54),
      const Text('Sürüji hökmünde goşulyň', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18),
      input(name, 'Ady we familiýasy', Icons.person),
      input(car, 'Awtoulag markasy we modeli', Icons.directions_car),
      input(color, 'Awtoulagyň reňki', Icons.palette),
      input(plate, 'Döwlet belgisi', Icons.confirmation_number),
      input(license, 'Sürüjilik şahadatnamasy', Icons.badge),
      Card(child: ListTile(
        leading: selectedCarPhoto == null ? const Icon(Icons.add_a_photo, color: brand) : ClipRRect(
          borderRadius: BorderRadius.circular(8), child: Image.file(File(selectedCarPhoto!.path), width: 54, height: 54, fit: BoxFit.cover)),
        title: Text(selectedCarPhoto == null ? 'Awtoulagyň suratyny saýlaň' : 'Awtoulag suraty saýlandy'),
        subtitle: const Text('Galereýadan awtoulag suratyny ýükläň'),
        trailing: const Icon(Icons.chevron_right), onTap: busy ? null : chooseCarPhoto,
      )),
      DropdownButtonFormField<RideClass>(value: vehicleClass,
        decoration: const InputDecoration(labelText: 'Awtoulag derejesi', border: OutlineInputBorder()),
        items: RideClass.values.map((v) => DropdownMenuItem(value: v, child: Text(v.title))).toList(),
        onChanged: (v) => setState(() => vehicleClass = v!)),
      const SizedBox(height: 18),
      SizedBox(height: 52, child: FilledButton(
        onPressed: busy ? null : submit,
        child: busy ? const CircularProgressIndicator(color: Colors.white) : const Text('Maglumatlary ibermek'))),
      const SizedBox(height: 12),
      const Text('Awtoulag suraty hökmany. Sürüji hasaby admin tarapyndan tassyklanandan soň işjeňleşdirilýär.',
        textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
    ]),
  );
}

