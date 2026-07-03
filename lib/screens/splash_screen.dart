import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double opacityLogoManoEntonada = 0.0;

  final _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();

    Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => opacityLogoManoEntonada = 1.0);
      }
    });

    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // 5 segundos para que luzca la hermosa animación de entrada
    await Future.delayed(const Duration(seconds: 5));

    if (!mounted) return;

    try {
      String? token = await _storage.read(key: 'token');

      if (token != null) {
        Navigator.pushReplacementNamed(context, '/suscriptoresyf');
      } else {
        Navigator.pushReplacementNamed(context, '/loginScreen');
      }
    } catch (e) {
      Navigator.pushReplacementNamed(context, '/loginScreen');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F2F7),
      body: Stack(
        children: [
          Center(
            child: AnimatedOpacity(
              opacity: opacityLogoManoEntonada,
              duration: const Duration(seconds: 1),
              child: Image.asset(
                'assets/images/logo_manoentonadas.png',
                width: 250,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
