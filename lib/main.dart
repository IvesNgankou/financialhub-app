import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'core/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise le formattage des dates en français.
  await initializeDateFormatting('fr_FR', null);

  // Remplace la ligne :
// await SupabaseService.instance.initialize();
// par :
  await SupabaseService.instance.initialize(
    url: const String.fromEnvironment('SUPABASE_URL',
        defaultValue: 'https://mhrrwrhqvanqzrmzcwih.supabase.co/rest/v1/'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY',
        defaultValue:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1ocnJ3cmhxdmFucXpybXpjd2loIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMwMDE0MjcsImV4cCI6MjA5ODU3NzQyN30.3FpPQkVL2Zl0HG6yU7vZsjrjlq3zsprkXGxeMv1BHZg'),
  );

  runApp(const ProviderScope(child: DepenseProApp()));
}
