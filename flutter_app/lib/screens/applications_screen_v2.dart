import 'package:flutter/material.dart';
import '../services/api.dart';

class ApplicationsScreenV2 extends StatefulWidget {
  @override
  _ApplicationsScreenV2State createState() => _ApplicationsScreenV2State();
}

class _ApplicationsScreenV2State extends State<ApplicationsScreenV2> {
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Demande envoyée')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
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
                TextField(
                    controller: _title,
                    decoration: InputDecoration(labelText: 'Titre')),
                DropdownButton<String>(
                  value: _type,
                  items: ['ACADEMIC', 'PROFESSIONAL']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v!),
                ),
                TextField(
                    controller: _message,
                    decoration:
                        InputDecoration(labelText: 'Message (optionnel)')),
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
                      final created =
                          a['createdAt']?.toString()?.split('T')?.first ?? '';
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
