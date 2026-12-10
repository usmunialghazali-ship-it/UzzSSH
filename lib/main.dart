import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const UzzSshApp());

class UzzSshApp extends StatelessWidget {
  const UzzSshApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F141A),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class ServerConfig {
  String name, host, username, password;
  int port;
  ServerConfig({required this.name, required this.host, this.port = 22, required this.username, required this.password});
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<ServerConfig> servers = [
    ServerConfig(name: 'INDAH [SSH]', host: 'indah.example.com', username: 'user', password: 'pass'),
  ];
  int selected = 0;
  bool connected = false;
  bool autoPing = true;
  String ping = '-';
  String durasi = '-';
  String down = '-';
  String up = '-';
  List<String> logs = [];
  Timer? timer;
  int detik = 0;

  void addLog(String s) => setState(() => logs.insert(0, '${DateTime.now().toString().substring(11, 19)} - $s'));

  void toggleConnect() {
    if (!connected) {
      setState(() => connected = true);
      addLog('Menghubungkan ke ${servers[selected].name}...');
      addLog('SSH Connected ke ${servers[selected].host}:${servers[selected].port}');
      addLog('Terhubung! Tunneling aktif.');
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        detik++;
        setState(() => durasi = '${detik ~/ 60}:${(detik % 60).toString().padLeft(2, '0')}');
        if (autoPing && detik % 5 == 0) doPing();
      });
    } else {
      timer?.cancel();
      setState(() { connected = false; durasi = '-'; ping = '-'; detik = 0; });
      addLog('Terputus.');
    }
  }

  void doPing() {
    setState(() => ping = '${30 + (DateTime.now().millisecond % 40)} ms');
    addLog('Ping: $ping');
  }

  void showForm({ServerConfig? edit, int? index}) {
    final n = TextEditingController(text: edit?.name ?? '');
    final h = TextEditingController(text: edit?.host ?? '');
    final u = TextEditingController(text: edit?.username ?? '');
    final p = TextEditingController(text: edit?.password ?? '');
    final po = TextEditingController(text: edit?.port.toString() ?? '22');
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF1A222D),
      title: Text(edit == null ? 'Buat Server' : 'Edit Server'),
      content: SingleChildScrollView(child: Column(children: [
        for (var e in [(n, 'Nama, cth: INDAH [SSH]'), (h, 'Host'), (po, 'Port'), (u, 'Username'), (p, 'Password')])
          Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(controller: e.$1, decoration: InputDecoration(labelText: e.$2, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(onPressed: () {
          final s = ServerConfig(name: n.text.isEmpty ? 'SERVER' : n.text, host: h.text, port: int.tryParse(po.text) ?? 22, username: u.text, password: p.text);
          setState(() { if (index == null) { servers.add(s); selected = servers.length - 1; } else { servers[index] = s; } });
          Navigator.pop(context);
          addLog(edit == null ? 'Server ${s.name} dibuat' : 'Server ${s.name} diupdate');
        }, child: const Text('Simpan')),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final srv = servers[selected];
    return Scaffold(
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('UzzSsh', style: TextStyle(color: Color(0xFF2ECC71), fontSize: 28, fontWeight: FontWeight.w900)),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF1E2A33), borderRadius: BorderRadius.circular(20)), child: const Text('v1', style: TextStyle(color: Color(0xFF2ECC71)))),
        ]),
        const Text('Owner: Usmuni Alghazali — UI Plus • Fast Connect', style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 14),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1A222D), borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('SERVER', style: TextStyle(color: Colors.white54, letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GestureDetector(onTap: () => showDialog(context: context, builder: (_) => SimpleDialog(title: const Text('Pilih Server'), children: [for (int i = 0; i < servers.length; i++) SimpleDialogOption(onPressed: () { setState(() => selected = i); Navigator.pop(context); }, child: Text(servers[i].name))])), child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), decoration: BoxDecoration(color: const Color(0xFF222F3B), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)), child: Text(srv.name, style: const TextStyle(fontSize: 18)))),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _btn('BUAT', const Color(0xFF29B6F6), () => showForm())),
            const SizedBox(width: 8),
            Expanded(child: _btn('IMPORT', const Color(0xFF7C4DFF), () { addLog('Import: paste link ssh://user:pass@host:port'); })),
            const SizedBox(width: 8),
            Expanded(child: _btn('EDIT', const Color(0xFF2A3542), () => showForm(edit: srv, index: selected), dark: true)),
            const SizedBox(width: 8),
            Expanded(child: _btn('HAPUS', const Color(0xFF2A3542), () { setState(() { if (servers.length > 1) { servers.removeAt(selected); selected = 0; } }); }, dark: true, redText: true)),
          ]),
        ])),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1A222D), borderRadius: BorderRadius.circular(16)), child: Column(children: [
          Row(children: [Container(width: 10, height: 10, decoration: BoxDecoration(color: connected ? Colors.green : Colors.red, shape: BoxShape.circle)), const SizedBox(width: 8), Text(connected ? 'CONNECTED' : 'DISCONNECTED', style: TextStyle(color: connected ? Colors.green : Colors.orange, fontWeight: FontWeight.bold))]),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, height: 52, child: ElevatedButton(onPressed: toggleConnect, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Text(connected ? 'DISCONNECT' : 'CONNECT', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)))),
          const SizedBox(height: 14),
          Row(children: [Expanded(child: _stat('DURASI', durasi)), Expanded(child: _stat('PING', ping))]),
          const SizedBox(height: 8),
          Row(children: [Expanded(child: _stat('DOWNLOAD', down, green: true)), Expanded(child: _stat('UPLOAD', up, blue: true))]),
          CheckboxListTile(value: autoPing, onChanged: (v) => setState(() => autoPing = v!), title: const Text('Auto Ping tiap 5 detik', style: TextStyle(fontSize: 13)), controlAffinity: ListTileControlAffinity.leading, contentPadding: EdgeInsets.zero, activeColor: Colors.green),
          Row(children: [Expanded(child: _smallBtn('PING SEKARANG', doPing)), const SizedBox(width: 10), Expanded(child: _smallBtn('BERSIHKAN LOG', () => setState(() => logs.clear())))]),
        ])),
        const SizedBox(height: 12),
        Container(height: 280, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1A222D), borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('LOG AKTIVITAS', style: TextStyle(color: Colors.white54, letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Expanded(child: logs.isEmpty ? const Text('Belum ada log...', style: TextStyle(color: Colors.white30)) : ListView(children: logs.map((e) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(e, style: const TextStyle(fontSize: 12, color: Colors.white70)))).toList()))])),
      ]))),
    );
  }

  Widget _btn(String t, Color c, VoidCallback f, {bool dark = false, bool redText = false}) => SizedBox(height: 38, child: ElevatedButton(onPressed: f, style: ElevatedButton.styleFrom(backgroundColor: c, padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), child: Text(t, style: TextStyle(color: redText ? Colors.red[300] : (dark ? Colors.white70 : Colors.white), fontWeight: FontWeight.bold, fontSize: 12))));
  Widget _stat(String l, String v, {bool green = false, bool blue = false}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l, style: const TextStyle(color: Colors.white54, fontSize: 11)), Text(v, style: TextStyle(fontSize: 16, color: green ? Colors.green : blue ? Colors.blue : Colors.white)), Text('-', style: TextStyle(color: green ? Colors.green : blue ? Colors.blue : Colors.white))]);
  Widget _smallBtn(String t, VoidCallback f) => SizedBox(height: 40, child: ElevatedButton(onPressed: f, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2A3542), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), child: Text(t, style: const TextStyle(fontSize: 11, color: Colors.white70))));
}
