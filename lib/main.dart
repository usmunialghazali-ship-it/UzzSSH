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
  String name, host, username, password, payload, bug, proxyHost;
  int port, proxyPort;
  bool slowDns, useCustom;
  SshConfig({required this.name, required this.host, required this.port, required this.username, required this.password, this.payload = '', this.bug = '', this.proxyHost = '', this.proxyPort = 8080, this.slowDns = false, this.useCustom = false});
  Map<String, dynamic> toJson() => {'name': name, 'host': host, 'port': port, 'username': username, 'password': password, 'payload': payload, 'bug': bug, 'proxyHost': proxyHost, 'proxyPort': proxyPort, 'slowDns': slowDns, 'useCustom': useCustom};
  factory SshConfig.fromJson(Map<String, dynamic> j) => SshConfig(name: j['name'] ?? '', host: j['host'] ?? '', port: j['port'] ?? 22, username: j['username'] ?? '', password: j['password'] ?? '', payload: j['payload'] ?? '', bug: j['bug'] ?? '', proxyHost: j['proxyHost'] ?? '', proxyPort: j['proxyPort'] ?? 8080, slowDns: j['slowDns'] ?? false, useCustom: j['useCustom'] ?? false);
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
    final ph = TextEditingController(text: edit?.proxyHost ?? '');
    final pp = TextEditingController(text: edit == null ? '8080' : edit.proxyPort.toString());
    String metode = 'SSH';
    bool slow = edit?.slowDns ?? false;
    bool custom = edit?.useCustom ?? false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(edit == null ? 'BUAT CONFIG' : 'EDIT CONFIG'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: n, decoration: const InputDecoration(labelText: 'Nama config')),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  isExpanded: true, value: metode,
                  items: const [DropdownMenuItem(value: 'SSH', child: Text('SSH')), DropdownMenuItem(value: 'VLESS', child: Text('VLESS')), DropdownMenuItem(value: 'VMESS', child: Text('VMESS'))],
                  onChanged: (v) => setD(() => metode = v ?? 'SSH'),
                ),
                TextField(controller: h, decoration: const InputDecoration(labelText: 'Host SSH')),
                TextField(controller: p, decoration: const InputDecoration(labelText: 'Port'), keyboardType: TextInputType.number),
                TextField(controller: u, decoration: const InputDecoration(labelText: 'Username / UUID')),
                TextField(controller: pw, decoration: const InputDecoration(labelText: 'Password')),
                CheckboxListTile(value: slow, title: const Text('Transport SlowDNS'), onChanged: (v) => setD(() => slow = v ?? false)),
                CheckboxListTile(value: custom, title: const Text('Gunakan payload dan proxy kustom'), onChanged: (v) => setD(() => custom = v ?? false)),
                if (custom) ...[
                  TextField(controller: pl, decoration: const InputDecoration(labelText: 'Payload (bug host)')),
                  TextField(controller: b, decoration: const InputDecoration(labelText: 'Bug / SNI')),
                  TextField(controller: ph, decoration: const InputDecoration(labelText: 'Proxy / bug IP')),
                  TextField(controller: pp, decoration: const InputDecoration(labelText: 'Port proxy'), keyboardType: TextInputType.number),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('BATAL')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('SIMPAN')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final c = SshConfig(name: n.text, host: h.text, port: int.tryParse(p.text) ?? 22, username: u.text, password: pw.text, payload: pl.text, bug: b.text, proxyHost: ph.text, proxyPort: int.tryParse(pp.text) ?? 8080, slowDns: slow, useCustom: custom);
    setState(() {
      if (index != null) { configs[index] = c; } else { configs.add(c); selected = configs.length - 1; }
    });
    addLog('Config ${c.name} disimpan. Proxy: ${c.proxyHost}:${c.proxyPort} SlowDNS: $slow');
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
    final n = configs[selected].name;
    setState(() {
      configs.removeAt(selected);
      selected = configs.isEmpty ? -1 : 0;
    });
    addLog('Hapus $n');
  }
    @override
  Widget build(BuildContext context) {
    final c = selected >= 0 ? configs[selected] : null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E8E3E),
        title: const Text('KLMPK VPN'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('SERVER'),
                    const SizedBox(height: 6),
                    Text(c == null ? 'Belum ada config' : '${c.name} - ${c.host}'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: ElevatedButton(onPressed: () => showConfigDialog(), child: const Text('BUAT'))),
                        const SizedBox(width: 6),
                        Expanded(child: ElevatedButton(onPressed: importConfig, child: const Text('IMPORT'))),
                        const SizedBox(width: 6),
                        Expanded(child: ElevatedButton(onPressed: selected < 0 ? null : () => showConfigDialog(edit: c, index: selected), child: const Text('EDIT'))),
                        const SizedBox(width: 6),
                        Expanded(child: ElevatedButton(onPressed: deleteConfig, child: const Text('HAPUS'))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButton<int>(
                      isExpanded: true,
                      value: selected < 0 ? null : selected,
                      hint: const Text('Pilih Server'),
                      items: List.generate(configs.length, (i) => DropdownMenuItem(value: i, child: Text(configs[i].name))),
                      onChanged: (v) => setState(() => selected = v ?? -1),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: connected ? disconnect : connect,
                child: Text(connected ? 'DISCONNECT' : 'CONNECT'),
              ),
            ),
                        const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _stat('DURASI', fmtDurasi())),
                Expanded(child: _stat('PING', pingMs == 0 ? '-' : '$pingMs ms')),
                Expanded(child: _stat('DOWNLOAD', connected ? '${down.toStringAsFixed(2)} Mbps' : '-')),
                Expanded(child: _stat('UPLOAD', connected ? '${up.toStringAsFixed(2)} Mbps' : '-')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Checkbox(value: autoPing, onChanged: (v) => setState(() => autoPing = v ?? true)),
                const Text('Auto Ping'),
                const Spacer(),
                ElevatedButton(onPressed: pingNow, child: const Text('PING SEKARANG')),
                const SizedBox(width: 6),
                ElevatedButton(onPressed: () => setState(() => log = ''), child: const Text('BERSIHKAN LOG')),
              ],
            ),
            const SizedBox(height: 8),
            const Text('LOG AKTIVITAS:'),
            const SizedBox(height: 4),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                color: Colors.black,
                child: SingleChildScrollView(child: Text(log.isEmpty ? 'Belum ada log...' : log)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 10)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
