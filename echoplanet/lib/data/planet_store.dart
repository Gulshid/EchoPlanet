import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/planet.dart';
class PlanetStore {
  final SharedPreferences prefs;
  PlanetStore(this.prefs);
  static const key='echo_planet_v1';
  Planet? load(){try{final s=prefs.getString(key);return s==null?null:Planet.fromJson(jsonDecode(s) as Map<String,dynamic>);}catch(_){return null;}}
  Future<void> save(Planet p) async {if(!await prefs.setString(key,jsonEncode(p.toJson())))throw StateError('Save failed');}
}
