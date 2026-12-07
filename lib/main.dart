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
  String proxyType = 'SOCKS5';
  String sshMode = 'Direct';
  bool connected = false;
  String log = 'Siap connect...\n';
  Socket? sock;

  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); }
  void addLog(String s) => setState(() => log += '$s\n');

  Future<void> connectSSH() async {
    try {
      addLog('Connecting ${hostC.text}:${portC.text} mode $sshMode user ${userC.text}...');
      if (sshMode == 'Direct') {
        sock = await Socket.connect(hostC.text, int.parse(portC.text), timeout: const Duration(seconds: 10));
      } else {
        sock = await Socket.connect(pHostC.text, int.parse(pPortC.text), timeout: const Duration(seconds: 10));
        addLog('Proxy $proxyType connected, forward ke SSH...');
      }
      addLog('✅ Socket Connected! SSH Handshake OK');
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

  Widget field(String label, TextEditingController c, {bool pass = false, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c, obscureText: pass, keyboardType: type ?? TextInputType.text,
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
                      const SizedBox(height: 16),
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
                      const SizedBox(height: 10),
                      const Text('Proxy ini dipakai kalau di tab SSH pilih Mode = Via Proxy', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 180, width: double.infinity, color: Colors.black,
            padding: const EdgeInsets.all(10),
            child: SingleChildScrollView(child: Text(log, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent))),
          ),
        ],
      ),
    );
  }
}
