import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/planet_store.dart';
import 'splash.dart';
class EchoPlanet extends StatelessWidget {
  final PlanetStore store;
  const EchoPlanet({super.key,required this.store});
  @override Widget build(BuildContext context)=>MaterialApp(title:'EchoPlanet',debugShowCheckedModeBanner:false,theme:echoTheme(),home:Splash(store:store));
}
