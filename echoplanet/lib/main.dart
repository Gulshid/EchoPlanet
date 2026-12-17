import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/planet_store.dart';
import 'features/app.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs=await SharedPreferences.getInstance();
  runApp(EchoPlanet(store:PlanetStore(prefs)));
}
