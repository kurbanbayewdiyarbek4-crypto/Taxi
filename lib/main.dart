
import 'package:flutter/material.dart';

void main() => runApp(const DZTaxi());

class DZTaxi extends StatelessWidget {
  const DZTaxi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DZ TAXI',
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final destination = TextEditingController();
  final price = TextEditingController(text: '20');

  String car = 'Ykdysady';
  bool privateRide = true;

  @override
  void dispose() {
    destination.dispose();
    price.dispose();
    super.dispose();
  }

  void orderTaxi() {
    final place = destination.text.trim();
    final amount = double.tryParse(price.text.trim());

    if (place.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maglumatlary dogry giriziň'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('DZ TAXI'),
        content: Text(
          'Barmaly ýeri: $place\n'
          'Baha: $amount TMT\n'
          'Ulag: $car\n'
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
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Bahany siz teklip ediň',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text('Rahatyny biz görkezeli.'),
          const SizedBox(height: 25),

          TextField(
            controller: destination,
            decoration: const InputDecoration(
              labelText: 'Barmaly ýeriňiz',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Teklip edýän bahaňyz (TMT)',
              prefixIcon: Icon(Icons.payments),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Awtoulag görnüşi',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            children: ['Ykdysady', 'Comfort', 'Business']
                .map((item) => ChoiceChip(
                      label: Text(item),
                      selected: car == item,
                      onSelected: (_) {
                        setState(() => car = item);
                      },
                    ))
                .toList(),
          ),

          const SizedBox(height: 15),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Diňe özüm üçin ulag'),
            subtitle: const Text('Başga ýolagçy goşulmasyn'),
            value: privateRide,
            onChanged: (value) {
              setState(() => privateRide = value);
            },
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 55,
            child: FilledButton(
              onPressed: orderTaxi,
              child: const Text('SÜRÜJI GÖZLE'),
            ),
          ),
        ],
      ),
    );
  }
}
