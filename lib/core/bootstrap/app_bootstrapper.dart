import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../injection_container.dart' as di;
import '../constants/app_constants.dart';

class AppBootstrapper {
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize Supabase
    await Supabase.initialize(
      url: AppConstants.baseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );

    // Crear cliente específico para el esquema media_library
    final mediaLibraryClient = SupabaseClient(
      AppConstants.baseUrl,
      AppConstants.supabaseAnonKey,
      postgrestOptions: const PostgrestClientOptions(schema: 'media_library'),
    );

    // Crear cliente específico para el esquema transactions
    final transactionsClient = SupabaseClient(
      AppConstants.baseUrl,
      AppConstants.supabaseAnonKey,
      postgrestOptions: const PostgrestClientOptions(schema: 'transactions'),
    );

    // Initialize dependency injection
    await di.init();

    // Register Supabase clients
    di.registerSupabaseClient(Supabase.instance.client);
    di.registerMediaLibraryClient(mediaLibraryClient);
    di.registerTransactionsClient(transactionsClient);
  }
}
