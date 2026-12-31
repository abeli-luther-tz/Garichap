import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: const FirebaseOptions(
    apiKey: 'WEKA_API_KEY_HAPA',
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
      Text(login ? 'Karibu tena' : 'Jisajili', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      if (!login) ...[
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Jina lako', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Namba ya simu', border: OutlineInputBorder())),
        const SizedBox(height: 12),
      ],
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password (herufi 6+)', border: OutlineInputBorder())),
      const SizedBox(height: 20),
      FilledButton(onPressed: busy ? null : go, child: Text(busy ? 'Subiri...' : login ? 'Ingia' : 'Jisajili')),
      TextButton(onPressed: () => setState(() => login = !login),
        child: Text(login ? 'Huna akaunti? Jisajili' : 'Una akaunti? Ingia')),
    ]));
}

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
class _HomeState extends State<Home> {
  int tab = 0; Position? me; String filter = 'Zote';
  @override void initState() { super.initState(); myPos().then((p) { if (mounted) setState(() => me = p); }); }
  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('GariChap'), actions: [
      IconButton(icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut())]),
    body: [businesses(), requests(), addBusiness()][tab],
   
