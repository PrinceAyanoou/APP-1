import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/applications_screen_v2.dart';
import 'screens/admin_screen.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return MaterialApp(
      title: 'APP-1',
      theme: ThemeData(primarySwatch: Colors.indigo),
      routes: {
        '/': (_) => WelcomeScreen(),
        '/login': (_) => LoginScreen(),
        '/home': (_) => HomeScreen(),
      },
      initialRoute: '/',
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('APP-1 — Gestion des stages')),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              child: Text('Se connecter / S\'inscrire')),
        ]),
      ),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final role = auth.role ?? 'USER';
    return Scaffold(
      appBar: AppBar(title: Text('APP-1 — Tableau de bord')),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ElevatedButton(
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => ProfileScreen())),
              child: Text('Profil')),
          SizedBox(height: 8),
          ElevatedButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => ApplicationsScreenV2())),
              child: Text('Mes demandes')),
          SizedBox(height: 8),
          if (role == 'ADMIN')
            ElevatedButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => AdminScreen())),
                child: Text('Admin — Valider')),
          SizedBox(height: 12),
          ElevatedButton(
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                Navigator.pushReplacementNamed(context, '/');
              },
              child: Text('Se déconnecter'))
        ]),
      ),
    );
  }
}
