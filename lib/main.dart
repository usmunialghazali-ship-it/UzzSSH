import 'package:flutter/material.dart';

void main() => runApp(UzzSSHApp());

class UzzSSHApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isConnected = false;
  String log = "Siap connect...";

  void toggleConnect() {
    setState(() {
      isConnected = !isConnected;
      log = isConnected ? "Connected! SSH Tunnel Aktif" : "Disconnected";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0F172A),
      appBar: AppBar(
        title: Text("UZZ SSH", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
        backgroundColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(color: Color(0xFF1E293B), borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  TextField(decoration: InputDecoration(labelText: "Host / IP", border: OutlineInputBorder(), prefixIcon: Icon(Icons.dns))),
                  SizedBox(height: 12),
                  TextField(decoration: InputDecoration(labelText: "Username", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
                  SizedBox(height: 12),
                  TextField(obscureText: true, decoration: InputDecoration(labelText: "Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
                ],
              ),
            ),
            SizedBox(height: 30),
            GestureDetector(
              onTap: toggleConnect,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isConnected ? Colors.green : Colors.red,
                  boxShadow: [BoxShadow(color: (isConnected ? Colors.green : Colors.red).withOpacity(0.5), blurRadius: 30, spreadRadius: 5)],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(isConnected ? Icons.stop : Icons.power_settings_new, size: 60, color: Colors.white),
                      SizedBox(height: 8),
                      Text(isConnected ? "STOP" : "CONNECT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 30),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(12)),
              child: Text(log, style: TextStyle(color: Colors.greenAccent, fontFamily: 'monospace')),
            ),
          ],
        ),
      ),
    );
  }
}
