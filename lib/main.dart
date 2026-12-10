import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const UzzSSHApp());

class UzzSSHApp extends StatelessWidget {
  const UzzSSHApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UzzSSH',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        primaryColor: Colors.green,
      ),
      home: const HomePage(),
    );
  }
}

// ===== MODEL =====
class SshConfig {
  String name, host, username, password, payload, proxyHost;
  int port, proxyPort;
  String transport;
  bool usePayload;
  SshConfig({
    required this.name,
    this.host = '',
    this.port = 22,
    this.username = '',
    this.password = '',
    this.transport = 'SSH',
    this.usePayload = true,
    this.payload = '[method] / HTTP/1.1[crlf]Host: bug.com[crlf]User-Agent: [ua][crlf][crlf]',
    this.proxyHost = '',
    this.proxyPort = 443,
  });

  // Expand placeholder payload -> HTTP request asli
  String expandPayload() {
    var p = payload;
    p = p.replaceAll('[method]', 'GET');
    p = p.replaceAll('[crlf]', '\r\n');
    p = p.replaceAll('[ua]', 'Mozilla/5.0 (Android) UzzSSH');
    p = p.replaceAll('[host]', host);
    p = p.replaceAll('[bug]', proxyHost.isEmpty ? host : proxyHost);
    return p;
  }

  Map<String, dynamic> toJson() {
    return{
        'name': name, 'host': host, 'port': port,
        'username': username, 'password': password,
        'transport': transport, 'usePayload': usePayload,
        'payload': payload, 'proxyHost': proxyHost,
        'proxyPort': proxyPort,
      };
  }
  factory SshConfig.fromJson(Map<String, dynamic> j) => SshConfig(
        name: j['name'] ?? '',
        host: j['host'] ?? '',
        port: (j['port'] ?? 22) as int,
        username: j['username'] ?? '',
        password: j['password'] ?? '',
        transport: j['transport'] ?? 'SSH',
        usePayload: j['usePayload'] ?? true,
        payload: j['payload'] ?? '',
        proxyHost: j['proxyHost'] ?? '',
        proxyPort: (j['proxyPort'] ?? 443) as int,
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<SshConfig> configs = [
    SshConfig(name: 'Config 1', host: 'sg1.example.com', username: 'user1', proxyHost: 'bug.com'),
  ];
  int selected = 0;
  bool connected = false;
  String status = 'TIDAK TERHUBUNG';
  String log = '';
  int seconds = 0, pingMs = 0;
  double down = 0, up = 0;
  Timer? timer;
  final rnd = Random();

  void addLog(String
