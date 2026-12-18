import 'dart:math' as math;

enum Biome { barren, ocean, mountain, forest, city }
enum Weather { clear, rain, storm, snow }
class Tile {
  final double lat, lon;
  Biome biome;
  Tile(this.lat, this.lon, this.biome);
}
class Planet {
  String name;
  int seed, year, population;
  double temperature, gravity, water, life, technology;
  Weather weather;
  final List<Tile> tiles;
  final List<String> events;
  Planet({required this.name, required this.seed, this.year=0, this.population=0,
    this.temperature=20, this.gravity=1, this.water=0, this.life=0, this.technology=0,
    this.weather=Weather.clear, required this.tiles, List<String>? events}): events=events??[];
  factory Planet.empty(String name,int seed) {
    final tiles=<Tile>[];
    for(var r=0;r<30;r++) {
      final lat=-math.pi/2+(r+.5)*math.pi/30;
      final n=math.max(3,(60*math.cos(lat)).round());
      for(var c=0;c<n;c++) {tiles.add(Tile(lat,c*2*math.pi/n,Biome.barren));}
    }
    return Planet(name:name,seed:seed,tiles:tiles);
  }
  double fraction(Biome b)=>tiles.where((t)=>t.biome==b).length/tiles.length;
  double get habitability => (100-(temperature-22).abs()*1.6-(gravity-1).abs()*40-(water-40).abs()*.8-(weather==Weather.storm?12:0)).clamp(0,100).toDouble();
  void log(String s){events.insert(0,'Y$year · $s');if(events.length>80)events.removeLast();}
  void paint(Tile center,Biome biome,double brush){
    for(final t in tiles){final dot=math.sin(t.lat)*math.sin(center.lat)+math.cos(t.lat)*math.cos(center.lat)*math.cos(t.lon-center.lon);if(dot>=math.cos(brush))t.biome=biome;}
    water=fraction(Biome.ocean)*100;
  }
  void generate(){
    final r=math.Random(seed);
    final waves=List.generate(14, (i)=>(r.nextDouble()*2-1,r.nextDouble()*2-1,r.nextDouble()*2-1,r.nextDouble()*2*math.pi));
    for(final t in tiles){
      final x=math.cos(t.lat)*math.sin(t.lon), y=math.sin(t.lat), z=math.cos(t.lat)*math.cos(t.lon);
      var h=0.0;
      for(var i=0;i<waves.length;i++){
        final w=waves[i], f=i<5?3.5:i<10?8.0:17.0;
        h+=math.sin((x*w.$1+y*w.$2+z*w.$3)*f+w.$4)*(i < 5 ? 0.32 : (i < 10 ? 0.12 : 0.045));
      }
      t.biome=h<.04?Biome.ocean:h>.65?Biome.mountain:t.lat.abs()>1.0||h<.18?Biome.barren:Biome.forest;
    }
    water=fraction(Biome.ocean)*100;log('Continents and oceans formed');
  }
  bool colonize(){final candidates=tiles.where((t)=>t.biome==Biome.forest||t.biome==Biome.barren).toList();if(candidates.isEmpty||habitability<25)return false;final t=candidates[math.Random(seed+year+population).nextInt(candidates.length)];t.biome=Biome.city;population+=100;log('A settlement was founded');return true;}
  void advance(){
    year++;final h=habitability/100;final forest=fraction(Biome.forest);
    life=(life+(forest*2+water/100)*h-(1-h)*.35).clamp(0,100).toDouble();
    if(population>0){if(fraction(Biome.city)==0){population=0;log('All settlements were lost');}else{final growth=(population*(h-.38)*.07).round();population=math.min(1000000000,math.max(0, population+growth));technology=(technology+h*life/100*.55).clamp(0,100).toDouble();}}
    if(year%10==0){final r=math.Random(seed+year);final t=tiles[r.nextInt(tiles.length)];if(h>.65&&life>3&&t.biome==Biome.barren){t.biome=Biome.forest;log('New vegetation evolved');}else if(h<.35&&t.biome==Biome.forest){t.biome=Biome.barren;log('Vegetation declined');}}
    if(year%25==0)log('Epoch complete · ${habitability.round()}% habitability');
  }
  Map<String,dynamic> toJson()=>{'name':name,'seed':seed,'year':year,'population':population,'temperature':temperature,'gravity':gravity,'water':water,'life':life,'technology':technology,'weather':weather.index,'tiles':tiles.map((t)=>t.biome.index).toList(),'events':events};
  factory Planet.fromJson(Map<String,dynamic> j){final p=Planet.empty(j['name'] as String,j['seed'] as int);p.year=j['year'] as int;p.population=j['population'] as int;p.temperature=(j['temperature'] as num).toDouble();p.gravity=(j['gravity'] as num).toDouble();p.water=(j['water'] as num).toDouble();p.life=(j['life'] as num).toDouble();p.technology=(j['technology'] as num).toDouble();p.weather=Weather.values[j['weather'] as int];final ts=j['tiles'] as List;if(ts.length!=p.tiles.length)throw const FormatException('Invalid terrain');for(var i=0;i<ts.length;i++){p.tiles[i].biome=Biome.values[ts[i] as int];}p.events.addAll(List<String>.from(j['events'] as List));return p;}
}
