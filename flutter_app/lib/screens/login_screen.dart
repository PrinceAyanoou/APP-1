import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _isLogin = true;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Authentification')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          TextField(controller: _emailCtrl, decoration: InputDecoration(labelText: 'Email')),
          TextField(controller: _pwCtrl, decoration: InputDecoration(labelText: 'Mot de passe'), obscureText: true),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: auth.loading
                ? null
                : () async {
                    final email = _emailCtrl.text.trim();
                    final pw = _pwCtrl.text.trim();
                    final ok = _isLogin ? await ref.read(authProvider.notifier).login(email, pw) : await ref.read(authProvider.notifier).register(email, pw);
                    if (!ok) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Échec — vérifie les identifiants')));
                    else Navigator.of(context).pushReplacementNamed('/home');
                  },
            child: auth.loading ? CircularProgressIndicator(color: Colors.white) : Text(_isLogin ? 'Se connecter' : 'S\'inscrire'),
          ),
          TextButton(onPressed: () => setState(() => _isLogin = !_isLogin), child: Text(_isLogin ? 'Créer un compte' : 'J\'ai déjà un compte'))
        ]),
      ),
    );
  }
}
