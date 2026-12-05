import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/local_db.dart';
import 'services/sync_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDb.instance.database;

  // Configure with --dart-define values. App can still open offline.
  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
    await SyncService.instance.start();
  }
  runApp(const RamavaramApp());
}

class RamavaramApp extends StatelessWidget {
  const RamavaramApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Ramavaram GP Survey',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xff176b45), useMaterial3: true),
    home: supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty
        ? const LoginScreen()
        : const SetupRequiredScreen(),
  );
}

class SetupRequiredScreen extends StatelessWidget {
  const SetupRequiredScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'Ramavaram GP Household Survey\\n\\nThe app shell is ready. Configure Supabase URL and anon key using the setup guide to enable OTP login and cloud synchronization.',
        textAlign: TextAlign.center,
      ),
    )),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    return session == null ? const LoginScreen() : const HomeScreen();
  }
}
