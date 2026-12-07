import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dartssh2/dartssh2.dart';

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
  // SSH
  final hostC = TextEditingController(text: 'sg1.example.com');
  final portC = TextEditingController(text: '22');
  final userC = TextEditingController(text: 'user');
  final passC = TextEditingController(text: 'password');
  final bugC = TextEditingController(text: 'www.google.com');
  // Proxy
  final pHostC = TextEditingController(text: '127.0.0.1');
  final pPortC = TextEditingController(text: '1080');
  String proxyType = 'SOCKS5';
  String sshMode = 'Direct';
  bool connected = false;
  String log = 'Siap connect...\n';
  SSHClient? client;
  SSHSession? session;

  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); }
  void addLog(String s) => setState(() => log += '$s\n');

  Future<void> connect
