import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/planet_store.dart';
import '../domain/planet.dart';
import 'studio.dart';
import 'globe.dart';

class Splash extends StatefulWidget {
  final PlanetStore store;
  const Splash({super.key, required this.store});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  late final Planet preview;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    preview = Planet.empty('Echo', 12)..generate();
    timer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, a, b) => Studio(store: widget.store),
        transitionsBuilder: (_, a, b, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }
  @override
  void dispose() { timer?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(body: DecoratedBox(
    decoration: const BoxDecoration(gradient: RadialGradient(colors: [Color(0xFF20334C), ink], radius: .85)),
    child: SafeArea(child: SizedBox.expand(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('YOUR OWN WORLD', style: TextStyle(color: mint, fontSize: 11, letterSpacing: 3)),
        SizedBox(width: 270, height: 270, child: CustomPaint(painter: GlobePainter(preview, 0.6, .2, 1, 0))),
        const Text('EchoPlanet', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -1.8)),
        const SizedBox(height: 10),
        const Text('A universe begins with you.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 15)),
        const SizedBox(height: 36),
        const SizedBox(width: 100, child: LinearProgressIndicator()),
        const SizedBox(height: 14),
        const Text('CREATING YOUR WORLD', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.6)),
      ]),
    )))),
  ));
}
