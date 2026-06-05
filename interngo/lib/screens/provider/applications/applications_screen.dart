// Re-export the full applications screen
export 'applications_received_screen.dart';

// Alias for use in provider_main.dart
import 'package:flutter/material.dart';
import 'applications_received_screen.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ApplicationsReceivedScreen();
  }
}
