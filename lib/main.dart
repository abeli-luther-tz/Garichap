import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: const FirebaseOptions(
    apiKey: 'AIzaSyD7BDB_SqtFrw-zQG-RVgP8OBjE0-14d2M',
    appId: '1:930273893688:android:201282bdb2c461debcf5cd',
    messagingSenderId: '930273893688',
    projectId: 'garichap-3da94',
    storageBucket: 'garichap-3da94.firebasestorage.app',
  ));
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Root()));
}

class Root extends StatelessWidget {
  const Root({super.key});
  @override Widget build(BuildContext c) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (_, s) => s.connectionState == ConnectionState.waiting
      ? const Scaffold(body: Center(child: CircularProgressIndicator()))
      : s.hasData ? const Home() : const AuthPage());
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override State<AuthPage> createState() => _AuthPageState();
}
class _AuthPageState extends State<AuthPage> {
  final name = TextEditingController(), phone = TextEditingController();
  final email = TextEditingController(), pass = TextEditingController();
  bool login = true, busy = false;
  Future<void> go() async {
    setState(() => busy = true);
    try {
      if (login) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.text.trim(), password: pass.text);
      } else {
        final r = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email.text.trim(), password: pass.text);
        await FirebaseFirestore.instance.collection('users').doc(r.user!.uid).set({
          'name': name.text.trim(), 'phone': phone.text.trim(), 'email': email.text.trim(),
          'createdAt': FieldValue.serverTimestamp()});
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'Imeshindikana')));
    }
    if (mounted) setState(() => busy = false);
  }
  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('GariChap')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Icon(Icons.directions_car, size: 70, color: Colors.blue),
      const SizedBox(height: 16),
      Text
      
Future<Position?> myPos() async {
  if (!await Geolocator.isLocationServiceEnabled()) return null;
  var p = await Geolocator.checkPermission();
  if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
  if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return null;
  return Geolocator.getCurrentPosition();
}
String dist(Position? me, Map d) {
  if (me == null || d['lat'] == null) return '';
  final m = Geolocator.distanceBetween(me.latitude, me.longitude, (d['lat'] as num).toDouble(), (d['lng'] as num).toDouble());
  return m < 1000 ? '${m.round()} m' : '${(m / 1000).toStringAsFixed(1)} km';
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override State<Home> createState() => _HomeState();
}
class
      
  Widget requests() {
    final ctrl = TextEditingController();
    return Column(children: [
      Padding(padding: const EdgeInsets.all(12), child: Row(children: [
        Expanded(child: TextField(controller: ctrl, decoration: const InputDecoration(
          hintText: 'Mfano: Nahitaji bumper ya IST, niko Mbezi', border: OutlineInputBorder()))),
        const SizedBox(width: 8),
        FilledButton(onPressed: () async {
          if (ctrl.text.trim().isEmpty) return;
          final p = await myPos();
          await FirebaseFirestore.instance.collection('requests').add({
            'text': ctrl.text.trim(), 'customerId': FirebaseAuth.instance.currentUser!.uid,
            'lat': p?.latitude, 'lng': p?.longitude, 'createdAt': FieldValue.serverTimestamp()});
          ctrl.clear();
        }, child: const Text('Tuma')),
      ])),
      Expanded(child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('requests').orderBy('createdAt', descending: true).snapshots(),
        builder: (_, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          if (s.data!.docs.isEmpty) return const Center(child: Text('Hakuna maombi bado'));
          return ListView(children: s.data!.docs.map((d) {
            final m = d.data() as Map<String, dynamic>;
            return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(leading: const Icon(Icons.campaign, color: Colors
                                                  
