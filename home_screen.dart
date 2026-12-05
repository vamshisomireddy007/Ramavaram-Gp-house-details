import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/sync_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ramavaram GP Dashboard')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: ListTile(
        leading: const Icon(Icons.sync),
        title: const Text('Synchronization / డేటా సమకాలీకరణ'),
        subtitle: const Text('Upload pending records when internet is available'),
        trailing: IconButton(icon: const Icon(Icons.refresh),
          onPressed: () => SyncService.instance.syncNow()),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.home_work),
        title: const Text('Household registration'),
        subtitle: const Text('Next module: connect household form to local database'),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.people),
        title: const Text('Family member registration'),
        subtitle: const Text('Next module: link members to Household ID'),
      )),
      OutlinedButton.icon(
        onPressed: () async {
          await Supabase.instance.client.auth.signOut();
          if (context.mounted) Navigator.of(context).pushReplacementNamed('/');
        },
        icon: const Icon(Icons.logout), label: const Text('Sign out / లాగ్ అవుట్'),
      ),
    ]),
  );
}
