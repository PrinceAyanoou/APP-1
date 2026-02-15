import 'package:flutter/material.dart';
import '../services/api.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final api = Api();
  bool loading = true;
  Map<String, dynamic>? profile;
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> ctrls = {
    'firstName': TextEditingController(),
    'lastName': TextEditingController(),
    'phone': TextEditingController(),
    'academic': TextEditingController(),
    'institution': TextEditingController(),
    'professional': TextEditingController(),
    'experience': TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final resp = await api.get('/profile');
      profile = resp.data;
      if (profile != null) {
        ctrls.forEach((k, c) => c.text = profile![k] ?? '');
      }
    } catch (e) {}
    setState(() => loading = false);
  }

  int completeness() {
    if (profile == null) return 0;
    final fields = ['firstName','lastName','phone','academic','institution','professional','experience'];
    final filled = fields.where((f) => (profile![f] ?? '') != '').length;
    return ((filled / fields.length) * 100).round();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final data = <String, dynamic>{};
    ctrls.forEach((k, c) => data[k] = c.text.trim());
    try {
      await api.post('/profile', data); // POST isn't implemented on backend; backend expects PUT — use patch via Dio
    } catch (e) {
      try {
        await api.patch('/profile', data);
      } catch (err) {
        // fallback to PUT through Dio directly
        await api.dio.put('/profile', data: data);
      }
    }
    await _load();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profil enregistré')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profil')),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(children: [
                  LinearProgressIndicator(value: completeness() / 100),
                  SizedBox(height: 8),
                  Text('Complétude: ${completeness()}%'),
                  SizedBox(height: 16),
                  ...ctrls.entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: TextFormField(controller: e.value, decoration: InputDecoration(labelText: e.key)),
                      )),
                  SizedBox(height: 12),
                  ElevatedButton(onPressed: _save, child: Text('Enregistrer'))
                ]),
              ),
            ),
    );
  }
}
