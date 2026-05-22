import 'package:flutter/material.dart';

import '../../injection_container.dart' as di;

class AppBootstrapper {
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize dependency injection
    await di.init();
  }
}
