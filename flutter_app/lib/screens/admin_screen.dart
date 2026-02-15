import 'package:flutter/material.dart';
import '../services/api.dart';

class AdminScreen extends StatefulWidget {
  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final api = Api();
  bool loading = true;
  List items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final resp = await api.get('/applications');
      items = resp.data;
    } catch (e) {
      items = [];
    }
    setState(() => loading = false);
  }

  Future<void> _decide(int id, String status) async {
    await api.patch('/applications/$id/decision', {'status': status});
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Admin — Validation')),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final it = items[i];
                return Card(
                  child: ListTile(
                    title: Text(it['title'] ?? ''),
                    subtitle: Text('${it['type']} — ${it['status']} — ${it['applicant']?['email'] ?? ''}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(icon: Icon(Icons.check, color: Colors.green), onPressed: () => _decide(it['id'], 'APPROVED')),
                      IconButton(icon: Icon(Icons.close, color: Colors.red), onPressed: () => _decide(it['id'], 'REJECTED')),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}
