import 'package:flutter/material.dart';import 'package:flutter/material.dart';















































































}  }    );            ),              ]),                )                  ),                    },                      );                        ),                          trailing: Text(a['createdAt']?.toString()?.split('T')?.first ?? ''),                          subtitle: Text('${a['type']} — ${a['status']}'),                          title: Text(a['title'] ?? ''),                        child: ListTile(                      return Card(                      final a = apps[i];                    itemBuilder: (_, i) {                    itemCount: apps.length,                  child: ListView.builder(                Expanded(                SizedBox(height: 12),                ElevatedButton(onPressed: _submit, child: Text('Envoyer la demande')),                SizedBox(height: 8),                TextField(controller: _messageCtrl, decoration: InputDecoration(labelText: 'Message (optionnel)')),                DropdownButton<String>(value: _type, items: ['ACADEMIC', 'PROFESSIONAL'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => _type = v!)),                TextField(controller: _titleCtrl, decoration: InputDecoration(labelText: 'Intitulé')),              child: Column(children: [              padding: EdgeInsets.all(12),          : Padding(          ? Center(child: CircularProgressIndicator())      body: loading      appBar: AppBar(title: Text('Mes demandes')),    return Scaffold(  Widget build(BuildContext context) {  @override  }    }      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content = Text('Erreur: profil incomplet ou autre')));    } catch (e) {      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Demande envoyée')));      await _load();      _messageCtrl.clear();      _titleCtrl.clear();      await api.post('/applications', {'title': _titleCtrl.text.trim(), 'type': _type, 'message': _messageCtrl.text.trim()});    try {  Future<void> _submit() async {  }    setState(() => loading = false);    } catch (e) {}      apps = resp.data;      final resp = await api.get('/applications');    try {    setState(() => loading = true);  Future<void> _load() async {  }    _load();    super.initState();  void initState() {  @override  final _messageCtrl = TextEditingController();  String _type = 'ACADEMIC';  final _titleCtrl = TextEditingController();  bool loading = true;  List<dynamic> apps = [];  final api = Api();class _ApplicationsScreenState extends State<ApplicationsScreen> {}  _ApplicationsScreenState createState() => _ApplicationsScreenState();  @overrideclass ApplicationsScreen extends StatefulWidget {import '../services/api.dart';import '../services/api.dart';

class ApplicationsScreen extends StatefulWidget {
  @override
  _ApplicationsScreenState createState() => _ApplicationsScreenState();
}
import 'package:flutter/material.dart';
import '../services/api.dart';

class ApplicationsScreen extends StatefulWidget {
  @override
  _ApplicationsScreenState createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  final api = Api();
  bool loading = true;
  List apps = [];

  final _title = TextEditingController();
  String _type = 'ACADEMIC';
  final _message = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final resp = await api.get('/applications');
      apps = resp.data ?? [];
    } catch (e) {
      apps = [];
    }
    setState(() => loading = false);
  }

  Future<void> _submit() async {
    try {
      await api.post('/applications', {
        'title': _title.text.trim(),
        'type': _type,
        'message': _message.text.trim()
      });
      _title.clear();
      _message.clear();
      await _load();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Demande envoyée')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mes demandes')),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(8),
              child: Column(children: [
                TextField(controller: _title, decoration: InputDecoration(labelText: 'Titre')),
                DropdownButton<String>(
                  value: _type,
                  items: ['ACADEMIC', 'PROFESSIONAL']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v!),
                ),
                TextField(controller: _message, decoration: InputDecoration(labelText: 'Message (optionnel)')),
                SizedBox(height: 8),
                ElevatedButton(onPressed: _submit, child: Text('Soumettre'))
              ]),
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: loading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: apps.length,
                    itemBuilder: (_, i) {
                      final a = apps[i];
                      final created = a['createdAt']?.toString()?.split('T')?.first ?? '';
                      return ListTile(
                        title: Text(a['title'] ?? ''),
                        subtitle: Text('${a['type']} — ${a['status']}'),
                        trailing: Text(created),
                      );
                    },
                  ),
          )
        ]),
      ),
    );
  }
}
    }
