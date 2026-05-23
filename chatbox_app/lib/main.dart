import 'package:flutter/material.dart';

import 'app_state.dart';
import 'ui/home_shell.dart';
import 'ui/settings/model_providers_page.dart';
import 'ui/settings/provider_config_page.dart';
import 'ui/settings/setting_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.loadFromLocal();
  runApp(ChatboxApp(state: state));
}

class ChatboxApp extends StatelessWidget {
  const ChatboxApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Chatbox',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF3B82F6),
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: Colors.white,
          dividerColor: const Color(0xFFE5E7EB),
        ),
        home: const HomeShell(),
        onGenerateRoute: (settings) {
          final name = settings.name;
          if (name == SettingPage.routeName) {
            return MaterialPageRoute<void>(
              builder: (_) => const SettingPage(),
              settings: settings,
            );
          }
          if (name == ModelProvidersPage.routeName) {
            return MaterialPageRoute<void>(
              builder: (_) => const ModelProvidersPage(),
              settings: settings,
            );
          }
          if (name == ProviderConfigPage.routeName) {
            final providerId = settings.arguments as String?;
            if (providerId == null) return null;
            return MaterialPageRoute<void>(
              builder: (_) => ProviderConfigPage(providerId: providerId),
              settings: settings,
            );
          }
          return null;
        },
      ),
    );
  }
}
