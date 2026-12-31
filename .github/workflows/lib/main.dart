import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

void main() => runApp(const GarichapApp());

const projectId = 'garichap';
const url =
    'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/biashara';

class Biashara {
  final String jina, aina, eneo, simu, huduma;
  Biashara(this.jina, this.aina, this.eneo, this.simu, this.huduma);
}

Future<List<Biashara>> pakiaBiashara() async {
  final client = HttpClient();
  final req = await client.getUrl(Uri.parse(url));
  final res = await req.close();
  final body = await res.transform(utf8.decoder).join();
  client.close();
  final data = jsonDecode(body);
  final docs = (data['documents'] as List?) ?? [];
  String v(Map f, String k) => f[k]?['stringValue'] ?? '';
  return docs.map((d) {
    final f = d['fields'] as Map;
    return Biashara(v(f, 'jina'), v(f, 'aina'), v(f, 'eneo'),
        v(f, 'simu'), v(f, 'huduma'));
  }).toList();
}

Future<bool> sajiliBiashara(Biashara b) async {
  final client = HttpClient();
  final req = await client.postUrl(Uri.parse(url));
  req.headers.contentType = ContentType.json;
  req.write(jsonEncode({
    'fields': {
      'jina': {'stringValue': b.jina},
      'aina': {'stringValue': b.aina},
      'eneo': {'stringValue': b.eneo},
      'simu': {'stringValue': b.simu},
      'huduma': {'stringValue': b.huduma},
    }
  }));
  final res = await req.close();
  await res.drain();
  client.close();
  return res.statusCode == 200;
}

class GarichapApp extends StatelessWidget {
  const GarichapApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: '
