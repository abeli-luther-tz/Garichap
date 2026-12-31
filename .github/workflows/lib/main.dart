import 'package:flutter/material.dart';

void main() => runApp(const GariChapApp());

class GariChapApp extends StatelessWidget {
  const GariChapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GariChap',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B3C8A)),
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
  int _index = 0;
  final List<String> _requests = [];

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeTab(),
      SpareRequestPage(
        onSubmit: (request) {
          setState(() {
            _requests.add(request);
            _index = 0;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Request imetumwa kwa maduka ya spares')),
          );
        },
      ),
      const CarWashPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('GariChap', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0B3C8A),
        foregroundColor: Colors.white,
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.build), label: 'Spares'),
          NavigationDestination(icon: Icon(Icons.local_car_wash), label: 'Car Wash'),
        ],
      ),
    );
  }

  Widget _homeTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Karibu GariChap',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Tuma request ya spare, au book car wash karibu yako.'),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _menuCard(Icons.build, 'Tuma Request\n ya Spare', () {
                setState(() => _index = 1);
              }),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _menuCard(Icons.local_car_wash, 'Car Wash\nKaribu Yako', () {
                setState(() => _index = 2);
              }),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Request Zangu',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (_requests.isEmpty)
          const Text('Bado hujatuma request yoyote.')
        else
          ..._requests.map(
            (r) => Card(
              child: ListTile(
                leading: const Icon(Icons.build_circle),
                title: Text(r),
                subtitle: const Text('Inasubiri bei kutoka madukani'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _menuCard(IconData icon, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFF7A00),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 10),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class SpareRequestPage extends StatefulWidget {
  final ValueChanged<String> onSubmit;
  const SpareRequestPage({super.key, required this.onSubmit});

  @override
  State<SpareRequestPage> createState() => _SpareRequestPageState();
}

class _SpareRequestPageState extends State<SpareRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _car = TextEditingController();
  final _year = TextEditingController();
  final _spare = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _car.dispose();
    _year.dispose();
    _spare.dispose();
    _phone.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: (v) =>
            v == null || v.trim().isEmpty ? 'Jaza sehemu hii' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Tuma Request ya Spare',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _field(_car, 'Aina ya gari, mfano Toyota IST', Icons.directions_car),
          _field(_year, 'Mwaka wa gari, mfano 2005', Icons.calendar_today,
              keyboard: TextInputType.number),
          _field(_spare, 'Spare unayotaka, mfano shock absorber', Icons.build),
          _field(_phone, 'Namba yako ya simu', Icons.phone,
              keyboard: TextInputType.phone),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                widget.onSubmit(
                    '${_spare.text} - ${_car.text} (${_year.text})');
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A00),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('TUMA REQUEST'),
          ),
        ],
      ),
    );
  }
}

class CarWashPage extends StatelessWidget {
  const CarWashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final washes = [
      ['Chap Chap Car Wash', 'Kinondoni', 'TSh 5,000'],
      ['Mbezi Beach Car Wash', 'Mbezi Beach', 'TSh 7,000'],
      ['Sinza Auto Spa', 'Sinza', 'TSh 10,000'],
      ['Temeke Car Wash', 'Temeke', 'TSh 5,000'],
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Car Wash Karibu Yako',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...washes.map(
          (w) => Card(
            child: ListTile(
              leading: const Icon(Icons.local_car_wash,
                  color: Color(0xFF0B3C8A), size: 36),
              title: Text(w[0],
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${w[1]} - ${w[2]}'),
              trailing: FilledButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Ume-book ${w[0]}')),
                  );
                },
                child: const Text('Book'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
