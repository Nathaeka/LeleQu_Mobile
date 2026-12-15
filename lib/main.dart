import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_theme.dart';
import 'package:lelequ/features/auth/screens/login_page.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/shared/layouts/app_shell.dart';

void main() {
  runApp(const LeleQuApp());
}

class _DirectNoIndicatorScrollBehavior extends MaterialScrollBehavior {
  const _DirectNoIndicatorScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}

class LeleQuApp extends StatefulWidget {
  const LeleQuApp({super.key});

  @override
  State<LeleQuApp> createState() => _LeleQuAppState();
}

class _LeleQuAppState extends State<LeleQuApp> {
  UserModel? _currentUser;

  void _handleLoginSuccess(UserModel user) {
    setState(() {
      _currentUser = user;
    });
  }

  void _handleLogout() {
    setState(() {
      _currentUser = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeleQu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scrollBehavior: const _DirectNoIndicatorScrollBehavior(),
      home: _currentUser == null
          ? LoginPage(onLoginSuccess: _handleLoginSuccess)
          : AppShell(
              currentUser: _currentUser!,
              onLogout: _handleLogout,
            ),
    );
  }
}
