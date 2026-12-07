import 'package:flutter/material.dart';

void main() => runApp(UzzSSHApp());

class SshConfig {
  String remarks, address, port, username, password, payload;
  String responseStatus, responsePosition, proxyType, tlsType;
  SshConfig({
    required this.remarks,
    required this.address,
    required this.port,
    required this.username,
    required this.password,
    required this.payload,
    required this.responseStatus,
    required this.responsePosition,
    required this.proxyType,
    required this.tlsType,
  });
}

class UzzSSHApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: Colors.white),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<SshConfig> configs = [];
  int selected = -1;
  bool connected = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('UZZ SSH', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.add, size: 30),
            onPressed: () async {
              final result = await Navigator.push(
                context, MaterialPageRoute(builder: (_) => AddSshPage()),
              );
              if (result != null) setState(() { configs.add(result); selected = configs.length - 1; });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (configs.isEmpty)
            Expanded(child: Center(child: Text('Belum ada config.\nPencet + di atas buat Add SSH', textAlign: TextAlign.center)))
          else
            Expanded(
              child: ListView.builder(
                itemCount: configs.length,
                itemBuilder: (c, i) {
                  final cfg = configs[i];
                  return ListTile(
                    leading: Radio(value: i, groupValue: selected, onChanged: (v) => setState(() => selected = v as int)),
                    title: Text(cfg.remarks.isEmpty ? cfg.address : cfg.remarks, style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${cfg.address}:${cfg.port} • ${cfg.username}'),
                    trailing: Icon(Icons.edit, size: 18),
                    onTap: () => setState(() => selected = i),
                  );
                },
              ),
            ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text(connected ? 'Terhubung' : 'Terputus', style: TextStyle(color: connected ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                SizedBox(
                  width: double.infinity, height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                    onPressed: selected == -1 ? null : () => setState(() => connected = !connected),
                    child: Text(connected ? 'DISCONNECT' : 'CONNECT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AddSshPage extends StatefulWidget {
  @override
  _AddSshPageState createState() => _AddSshPageState();
}

class _AddSshPageState extends State<AddSshPage> {
  final remarks = TextEditingController();
  final address = TextEditingController();
  final port = TextEditingController(text: '22');
  final username = TextEditingController();
  final password = TextEditingController();
  final payload = TextEditingController(text: 'GET / HTTP/1.1[crlf]Host: [host][crlf][crlf]');

  String responseStatus = '200 Connection established';
  String responsePosition = 'pre_request';
  String proxyType = 'none';
  String tlsType = 'none';

  InputDecoration deco(String label) => InputDecoration(
    labelText: label,
    filled: true, fillColor: Color(0xFFE8E8E8),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: Text('Add SSH'),
        actions: [
          IconButton(icon: Icon(Icons.help_outline), onPressed: () {}),
          IconButton(icon: Icon(Icons.check), onPressed: () {
            if (address.text.isEmpty || username.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Address & Username wajib diisi')));
              return;
            }
            Navigator.pop(context, SshConfig(
              remarks: remarks.text, address: address.text, port: port.text,
              username: username.text, password: password.text, payload: payload.text,
              responseStatus: responseStatus, responsePosition: responsePosition,
              proxyType: proxyType, tlsType: tlsType,
            ));
          }),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: remarks, decoration: deco('Remarks')),
          SizedBox(height: 12),
          Row(children: [
            Expanded(flex: 2, child: TextField(controller: address, decoration: deco('Address'))),
            SizedBox(width: 10),
            Expanded(child: TextField(controller: port, keyboardType: TextInputType.number, decoration: deco('Port'))),
          ]),
          SizedBox(height: 12),
          TextField(controller: username, decoration: deco('Username')),
          SizedBox(height: 12),
          TextField(controller: password, obscureText: true, decoration: deco('Password')),
          SizedBox(height: 20),
          TextField(controller: payload, maxLines: 4, decoration: deco('Payload (HTTP Request Header)')),
          SizedBox(height: 12),
          DropdownButtonFormField(value: responseStatus, decoration: deco('Response status'), items: ['200 Connection established','101 Switching Protocols','200 OK'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => responseStatus = v!)),
          SizedBox(height: 12),
          DropdownButtonFormField(value: responsePosition, decoration: deco('Response position'), items: ['pre_request','post_request'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => responsePosition = v!)),
          SizedBox(height: 12),
          DropdownButtonFormField(value: proxyType, decoration: deco('Proxy type'), items: ['none','http','socks5'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => proxyType = v!)),
          SizedBox(height: 12),
          DropdownButtonFormField(value: tlsType, decoration: deco('TLS type'), items: ['none','tls','ssl'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => tlsType = v!)),
        ]),
      ),
    );
  }
}
