import 'package:flutter_test/flutter_test.dart';
import 'package:echo_planet/domain/planet.dart';
void main(){
 test('world begins empty',(){final p=Planet.empty('Test',42);expect(p.fraction(Biome.barren),1);expect(p.population,0);});
 test('terrain is deterministic',(){final a=Planet.empty('A',42)..generate();final b=Planet.empty('B',42)..generate();expect(a.tiles.map((t)=>t.biome),b.tiles.map((t)=>t.biome));expect(a.water,greaterThan(0));});
 test('paint updates water',(){final p=Planet.empty('A',42);p.paint(p.tiles.first,Biome.ocean,.3);expect(p.water,greaterThan(0));});
 test('time and save round trip',(){final p=Planet.empty('A',42)..generate();p.colonize();p.advance();final restored=Planet.fromJson(p.toJson());expect(restored.toJson(),p.toJson());expect(restored.year,1);});
 test('harsh climate reduces habitability',(){final p=Planet.empty('A',42)..generate();final h=p.habitability;p.temperature=100;expect(p.habitability,lessThan(h));});
}
