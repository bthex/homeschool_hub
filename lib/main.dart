import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'demo/repositories/demo_hub_repository.dart';
import 'models/family_onboarding_result.dart';
import 'pages/auth/landing_login_page.dart';
import 'pages/onboarding/family_onboarding_page.dart';
import 'repositories/hub_repository.dart';
import 'repositories/supabase_hub_repositroy.dart';
import 'widgets/homeschool_hub_shell.dart';

const String _kSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _kSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var supabaseReady = false;
  if (_kSupabaseUrl.isNotEmpty && _kSupabaseAnonKey.isNotEmpty) {
    try {
      await Supabase.initialize(url: _kSupabaseUrl, anonKey: _kSupabaseAnonKey);
      supabaseReady = true;
    } catch (_) {
      supabaseReady = false;
    }
  }

  runApp(HomeschoolHubApp(supabaseInitialized: supabaseReady));
}

class HomeschoolHubApp extends StatefulWidget {
  final bool supabaseInitialized;

  const HomeschoolHubApp({super.key, required this.supabaseInitialized});

  @override
  State<HomeschoolHubApp> createState() => _HomeschoolHubAppState();
}

enum _RootRoute { landing, onboarding, hub }

class _HomeschoolHubAppState extends State<HomeschoolHubApp> {
  final DemoHubRepository _demoRepository = DemoHubRepository();
  SupabaseHubRepository? _supabaseRepository;

  _RootRoute _route = _RootRoute.landing;
  bool _initialParentMode = false;
  String _signedInUser = '';
  bool _useCloudRepository = false;

  HubRepository get _activeRepository {
    if (_useCloudRepository && widget.supabaseInitialized) {
      _supabaseRepository ??= SupabaseHubRepository();
      return _supabaseRepository!;
    }
    return _demoRepository;
  }

  @override
  void dispose() {
    _supabaseRepository?.dispose();
    _demoRepository.dispose();
    super.dispose();
  }

  void _handleAuthenticated({
    required bool isParent,
    required String userIdentifier,
  }) {
    final isDemoLogin =
        userIdentifier.toLowerCase() == 'parent demo' ||
        userIdentifier.toLowerCase() == 'leo';

    setState(() {
      _signedInUser = userIdentifier;
      _initialParentMode = isParent;
      _useCloudRepository = widget.supabaseInitialized && !isDemoLogin;
      _route = isParent && userIdentifier.toLowerCase() != 'parent demo'
          ? _RootRoute.onboarding
          : _RootRoute.hub;
    });
  }

  Future<void> _handleOnboardingComplete(FamilyOnboardingResult result) async {
    await _activeRepository.applyOnboarding(result);
    if (!mounted) return;
    setState(() {
      _initialParentMode = true;
      _route = _RootRoute.hub;
    });
  }

  void _signOut() {
    setState(() {
      _signedInUser = '';
      _useCloudRepository = false;
      _route = _RootRoute.landing;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget currentHome;
    switch (_route) {
      case _RootRoute.landing:
        currentHome = LandingLoginPage(onAuthenticated: _handleAuthenticated);
        break;
      case _RootRoute.onboarding:
        currentHome = FamilyOnboardingPage(
          initialParentIdentifier: _signedInUser,
          onComplete: _handleOnboardingComplete,
          onCancel: () => setState(() => _route = _RootRoute.hub),
        );
        break;
      case _RootRoute.hub:
        currentHome = HomeschoolHubShell(
          repository: _activeRepository,
          initialParentMode: _initialParentMode,
          onOpenFamilySetup: () =>
              setState(() => _route = _RootRoute.onboarding),
          onSignOut: _signOut,
        );
        break;
    }

    return MaterialApp(
      title: 'Homeschool Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: currentHome,
    );
  }
}
