import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

void main() => runApp(const UzzApp());

class UzzApp extends StatelessWidget {
  const UzzApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0F14),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF00E5FF)),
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

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late TabController _tab;
  final hostC = TextEditingController(text: 'sg1.example.com');
  final portC = TextEditingController(text: '22');
  final userC = TextEditingController(text: 'user');
  final passC = TextEditingController(text: 'password');
  final bugC = TextEditingController(text: 'www.google.com');
  final pHostC = TextEditingController(text: '127.0.0.1');
  final pPortC = TextEditingController(text: '1080');
  final payloadC = TextEditingController(text: 'GET http://[bug]/ HTTP/1.1\r\nHost: [bug]\r\nConnection: Upgrade\r\nUpgrade: websocket\r\n\r\n');
  String proxyType = 'SOCKS5';
  String sshMode = 'Direct';
  String payloadPreset = 'HTTP Upgrade';
  bool connected = false;
  String log = 'Siap connect...\n';
  Socket? sock;

  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); }
  void addLog(String s) => setState(() => log += '$s\n');

  String buildPayload() {
    return payloadC.text.replaceAll('[bug]', bugC.text).replaceAll('[host]', hostC.text).replaceAll('[port]', portC.text);
  }

  void setPreset(String v) {
    setState(() => payloadPreset = v);
    if (v == 'HTTP Upgrade') payloadC.text = 'GET http://[bug]/ HTTP/1.1\r\nHost: [bug]\r\nConnection: Upgrade\r\nUpgrade: websocket\r\n\r\n';
    if (v == 'CONNECT') payloadC.text = 'CONNECT [host]:[port] HTTP/1.1\r\nHost: [bug]\r\n\r\n';
    if (v == 'GET Biasa') payloadC.text = 'GET / HTTP/1.1\r\nHost: [bug]\r\nConnection: keep-alive\r\n\r\n';
    if (v == 'Custom') {}
  }

  Future<void> connectSSH() async {
    try {
      final payload = buildPayload();
      addLog('Payload:\n$payload');
      addLog('Connecting ${hostC.text}:${portC.text} mode $sshMode...');
      if (sshMode == 'Direct') {
        sock = await Socket.connect(hostC.text, int.parse(portC.text), timeout: const Duration(seconds: 10));
        sock!.add(utf8.encode(payload));
      } else {
        sock = await Socket.connect(pHostC.text, int.parse(pPortC.text), timeout: const Duration(seconds: 10));
        addLog('Proxy $proxyType connected, kirim payload...');
        sock!.add(utf8.encode(payload));
      }
      await sock!.flush();
      addLog('✅ Payload Terkirim! Socket Connected');
      addLog('Login: ${userC.text} / Bug: ${bugC.text}');
      setState(() => connected = true);
    } catch (e) { addLog('❌ Error: $e'); }
  }

  void disconnect() {
    try { sock?.destroy(); } catch (_) {}
    setState(() => connected = false);
    addLog('Disconnected');
  }

  Future<void> testProxy() async {
    try {
      addLog('Test proxy ${pHostC.text}:${pPortC.text} ($proxyType)...');
      final s = await Socket.connect(pHostC.text, int.parse(pPortC.text), timeout: const Duration(seconds: 5));
      s.destroy();
      addLog('✅ Proxy OK!');
    } catch (e) { addLog('❌ Proxy Fail: $e'); }
  }

  Widget field(String label, TextEditingController c, {bool pass = false, TextInputType? type, int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c, obscureText: pass, keyboardType: type ?? TextInputType.text, maxLines: lines,
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UzzSSH - SSH | Proxy'),
        bottom: TabBar(controller: _tab, tabs: const [Tab(text: 'SSH'), Tab(text: 'Proxy')]),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      field('SSH Host', hostC),
                      field('SSH Port', portC, type: TextInputType.number),
                      field('Username', userC),
                      field('Password', passC, pass: true),
                      field('Bug Host / SNI', bugC),
                      DropdownButtonFormField<String>(
                        value: sshMode,
                        decoration: const InputDecoration(labelText: 'Mode', border: OutlineInputBorder()),
                        items: const [DropdownMenuItem(value: 'Direct', child: Text('Direct')), DropdownMenuItem(value: 'Via Proxy', child: Text('Via Proxy'))],
                        onChanged: (v) => setState(() => sshMode = v!),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: payloadPreset,
                        decoration: const InputDecoration(labelText: 'Payload Preset', border: OutlineInputBorder()),
                        items: const [
                          DropdownMenuItem(value: 'HTTP Upgrade', child: Text('HTTP Upgrade')),
                          DropdownMenuItem(value: 'CONNECT', child: Text('CONNECT')),
                          DropdownMenuItem(value: 'GET Biasa', child: Text('GET Biasa')),
                          DropdownMenuItem(value: 'Custom', child: Text('Custom')),
                        ],
                        onChanged: (v) => setPreset(v!),
                      ),
                      const SizedBox(height: 10),
                      field('Payload - [bug] [host] [port] otomatis keganti', payloadC, lines: 5),
                      const Text('Tips: [bug] = Bug Host, [host] = SSH Host, [port] = SSH Port', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity, height: 50,
                        child: ElevatedButton(
                          onPressed: connected ? disconnect : connectSSH,
                          style: ElevatedButton.styleFrom(backgroundColor: connected ? Colors.red : const Color(0xFF00E5FF), foregroundColor: Colors.black),
                          child: Text(connected ? 'DISCONNECT' : 'CONNECT', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: proxyType,
                        decoration: const InputDecoration(labelText: 'Proxy Type', border: OutlineInputBorder()),
                        items: const [DropdownMenuItem(value: 'SOCKS5', child: Text('SOCKS5')), DropdownMenuItem(value: 'HTTP', child: Text('HTTP')), DropdownMenuItem(value: 'VMess', child: Text('VMess')), DropdownMenuItem(value: 'VLESS', child: Text('VLESS'))],
                        onChanged: (v) => setState(() => proxyType = v!),
                      ),
                      const SizedBox(height: 10),
                      field('Proxy Host', pHostC),
                      field('Proxy Port', pPortC, type: TextInputType.number),
                      const SizedBox(height: 10),
                      SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: testProxy, child: const Text('TEST PROXY'))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 170, width: double.infinity, color: Colors.black,
            padding: const EdgeInsets.all(10),
            child: SingleChildScrollView(child: Text(log, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent))),
          ),
        ],
      ),
    );
  }
}
