import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ping Monitor',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        cardColor: const Color(0xFF1E293B),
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
  List<Map<String, dynamic>> servers = [
    {'name': 'Google', 'host': '8.8.8.8', 'online': true},
    {'name': 'Cloudflare', 'host': '1.1.1.1', 'online': true},
    {'name': 'Server Lokal', 'host': '192.168.1.1', 'online': false},
  ];
  List<String> logs = [];
  bool autoPing = false;
  bool isPinging = false;
  Timer? timer;

  int get up => servers.where((s) => s['online'] == true).length;
  int get down => servers.length - up;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _log(String msg) {
    setState(() => logs.insert(0, '${DateTime.now().toString().substring(11, 19)} $msg'));
  }

  Future<void> doPingAll() async {
    if (isPinging) return;
    setState(() => isPinging = true);
    _log('Memulai ping ${servers.length} server...');
    for (var s in servers) {
      await Future.delayed(const Duration(milliseconds: 400));
      // Simulasi ping, ganti dengan ping asli kalau mau
      bool ok = DateTime.now().millisecond % 2 == 0 ? true : s['online'] == true;
      setState(() => s['online'] = ok);
      _log('${s['name']} (${s['host']}) : ${ok ? 'ONLINE' : 'OFFLINE'}');
    }
    setState(() => isPinging = false);
    _log('Ping selesai.');
  }

  void showForm({Map<String, dynamic>? edit, int? index}) {
    final nameC = TextEditingController(text: edit?['name'] ?? '');
    final hostC = TextEditingController(text: edit?['host'] ?? '');
    final isEdit = edit != null;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(isEdit ? 'EDIT SERVER' : 'TAMBAH SERVER', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameC, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Nama Server', labelStyle: TextStyle(color: Colors.grey))),
            TextField(controller: hostC, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Host / IP', labelStyle: TextStyle(color: Colors.grey))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('BATAL')),
          ElevatedButton(
            onPressed: () {
              if (nameC.text.isEmpty || hostC.text.isEmpty) return;
              setState(() {
                if (isEdit) {
                  servers[index!] = {'name': nameC.text, 'host': hostC.text, 'online': servers[index]['online']};
                  _log('Edit server: ${nameC.text}');
                } else {
                  servers.add({'name': nameC.text, 'host': hostC.text, 'online': false});
                  _log('Tambah server: ${nameC.text}');
                }
              });
              Navigator.pop(ctx);
            },
            child: Text(isEdit ? 'SIMPAN' : 'TAMBAH'),
          ),
        ],
      ),
    );
  }

  Widget _btn(String t, Color c, VoidCallback f, {bool dark = false}) {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: f,
      style: ElevatedButton.styleFrom(backgroundColor: c),
      child: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
  );
  }
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed:
