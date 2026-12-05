
import 'package:flutter/material.dart';

void main() {
  runApp(const DzTaxiApp());
}

class DzTaxiApp extends StatelessWidget {
  const DzTaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DZ TAXI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF159447),
        ),
        useMaterial3: true,
      ),
      home: const TaxiHomePage(),
    );
  }
}

class TaxiHomePage extends StatefulWidget {
  const TaxiHomePage({super.key});

  @override
  State<TaxiHomePage> createState() => _TaxiHomePageState();
}

class _TaxiHomePageState extends State<TaxiHomePage> {
  final destinationController = TextEditingController();
  final priceController = TextEditingController(text: '20');

  String selectedCar = 'Ykdysady';
  bool privateRide = true;

  @override
  void dispose() {
    destinationController.dispose();
    priceController.dispose();
    super.dispose();
  }

  void searchDriver() {
    final destination = destinationController.text.trim();
    final price = double.tryParse(priceController.text.trim());

    if (destination.isEmpty || price == null || price < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Barmaly ýeri we iň az 10 TMT baha giriziň',
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('DZ TAXI'),
        content: Text(
          'Barmaly ýeri: $destination\n'
          'Teklip edilen baha: ${price.toStringAsFixed(0)} TMT\n'
          'Ulag: $selectedCar\n'
          'Şahsy ulag: ${privateRide ? "Hawa" : "Ýok"}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ýap'),
          ),
        ],
      ),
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
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 15),
            const Text(
              'Bahany siz teklip ediň',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Rahatyny biz görkezeli.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),

            TextField(
              controller: destinationController,
              decoration: const InputDecoration(
                labelText: 'Barmaly ýeriňiz',
                prefixIcon: Icon(Icons.location_on),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Teklip edýän bahaňyz (TMT)',
                prefixIcon: Icon(Icons.payments),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Awtoulag görnüşi',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              children: [
                'Ykdysady',
                'Comfort',
                'Business',
              ].map((car) {
                return ChoiceChip(
                  label: Text(car),
                  selected: selectedCar == car,
                  onSelected: (selected) {
                    setState(() {
                      selectedCar = car;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Diňe özüm üçin ulag'),
              subtitle: const Text(
                'Başga ýolagçy goşulmasyn',
              ),
              value: privateRide,
              onChanged: (value) {
                setState(() {
                  privateRide = value;
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 55,
              child: FilledButton(
                onPressed: searchDriver,
                child: const Text(
                  'SÜRÜJI GÖZLE',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
