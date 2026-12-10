import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF101418),
        cardColor: const Color(0xFF1A1F24),
      ),
      home: const HomePage(),
    );
  }
}

class SshConfig {
  String name, host, username, password, payload, bug;
  int port;
  SshConfig({required this.name, required this.host, required this.port, required this.username, required this.password, this.payload = '', this.bug = ''});
  Map<String, dynamic> toJson() => {'name': name, 'host': host, 'port': port, 'username': username, 'password': password, 'payload': payload, 'bug': bug};
  factory SshConfig.fromJson(Map<String, dynamic> j) => SshConfig(name: j['name'] ?? '', host: j['host'] ?? '', port: j['port'] ?? 22, username: j['username'] ?? '', password: j['password'] ?? '', payload: j['payload'] ?? '', bug: j['bug'] ?? '');
  String expandPayload() => payload.replaceAll('[host]', host).replaceAll('[bug]', bug).replaceAll('[port]', port.toString());
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<SshConfig> configs = [];
  int selected = -1;
  bool connected = false;
  String status = 'DISCONNECTED';
  int seconds = 0, pingMs = 0;
  double down = 0, up = 0;
  String log = '';
  Timer? timer;
  final rnd = Random();
  bool autoPing = true;

  String fmtDurasi() {
    if (!connected && seconds == 0) return '-';
    final h = (seconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void addLog(String s) {
    setState(() {
      log = '${DateTime.now().toString().substring(11, 19)} $s\n$log';
    });
  }

  void connect() {
    if (selected < 0) { addLog('Pilih / buat config dulu!'); return; }
    final c = configs[selected];
    setState(() { connected = true; status = 'CONNECTED'; seconds = 0; });
    addLog('Menghubungkan ke ${c.host}:${c.port}...');
    addLog('Payload: ${c.expandPayload()}');
    addLog('Terhubung ke ${c.name}!');
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        seconds++;
        if (autoPing) pingMs = 20 + rnd.nextInt(80);
        down = 1 + rnd.nextDouble() * 5;
        up = 0.5 + rnd.nextDouble() * 2;
      });
    });
  }

  void disconnect() {
    timer?.cancel();
    setState(() { connected = false; status = 'DISCONNECTED'; });
    addLog('Terputus.');
  }

  void pingNow() {
    if (selected < 0) { addLog('Belum ada config!'); return; }
    setState(() => pingMs = 20 + rnd.nextInt(80));
    addLog('Ping: $pingMs ms');
  }

  Future<void> showConfigDialog({SshConfig? edit, int? index}) async {
    final n = TextEditingController(text: edit?.name ?? '');
    final h = TextEditingController(text: edit?.host ?? '');
    final p = TextEditingController(text: edit == null ? '22' : edit.port.toString());
    final u = TextEditingController(text: edit?.username ?? '');
    final pw = TextEditingController(text: edit?.password ?? '');
    final pl = TextEditingController(text: edit?.payload ?? '');
    final b = TextEditingController(text: edit?.bug ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(edit == null ? 'BUAT CONFIG' : 'EDIT CONFIG'),
        content: SingleChildScrollView(
          child: Column(children: [
            TextField(controller: n, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: h, decoration: const InputDecoration(labelText: 'Host')),
            TextField(controller: p, decoration: const InputDecoration(labelText: 'Port'), keyboardType: TextInputType.number),
            TextField(controller: u, decoration: const InputDecoration(labelText: 'Username')),
            TextField(controller: pw, decoration: const InputDecoration(labelText: 'Password')),
            TextField(controller: b, decoration: const InputDecoration(labelText: 'Bug / SNI')),
            TextField(controller: pl, decoration: const InputDecoration(labelText: 'Payload')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('BATAL')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('SIMPAN')),
        ],
      ),
    );
    if (ok != true) return;
    final c = SshConfig(name: n.text, host: h.text, port: int.tryParse(p.text) ?? 22, username: u.text, password: pw.text, payload: pl.text, bug: b.text);
    setState(() {
      if (index != null) { configs[index] = c; } else { configs.add(c); selected = configs.length - 1; }
    });
    addLog('Config ${c.name} disimpan.');
  }

  Future<void> importConfig() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('IMPORT'),
        content: TextField(controller: ctrl, maxLines: 5, decoration: const InputDecoration(hintText: 'Paste JSON config di sini')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('BATAL')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('IMPORT')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final j = jsonDecode(ctrl.text);
      final c = SshConfig.fromJson(j);
      setState(() { configs.add(c); selected = configs.length - 1; });
      addLog('Import berhasil: ${c.name}');
    } catch (e) { addLog('Import gagal: $e'); }
  }

  void deleteConfig() {
    if (selected < 0) return;
    setState(() { addLog('Hapus ${configs[selected].name}'); configs.removeAt(selected); selected = configs.isEmpty ? -1 : 0; });
  }
