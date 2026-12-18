import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../domain/planet.dart';

const biomeColors = {
  Biome.barren: Color(0xffa88b65), Biome.ocean: Color(0xff155082),
  Biome.mountain: Color(0xffaab0ad), Biome.forest: Color(0xff42663c),
  Biome.city: Color(0xffbca278),
};

// Continuous spherical mesh, with interpolated biome colors and 3D noise.
class GlobePainter extends CustomPainter {
  final Planet planet;
  final double yaw, pitch, zoom, phase;
  GlobePainter(this.planet, this.yaw, this.pitch, this.zoom, this.phase);

  static double radius(Size size, double zoom) => size.shortestSide * .43 * zoom;
  static Tile? hit(Planet planet, Size size, Offset point, double yaw, double pitch, double zoom) {
    final p = (point - size.center(Offset.zero)) / radius(size, zoom);
    if (p.distanceSquared > 1) return null;
    final z = math.sqrt(1 - p.distanceSquared), y = -p.dy;
    final lat = math.asin((y * math.cos(pitch) + z * math.sin(pitch)).clamp(-1.0, 1.0).toDouble());
    final lon = math.atan2(p.dx, z * math.cos(pitch) - y * math.sin(pitch)) - yaw;
    double score(Tile t) => math.sin(lat)*math.sin(t.lat)+math.cos(lat)*math.cos(t.lat)*math.cos(lon-t.lon);
    return planet.tiles.reduce((a,b)=>score(a)>score(b)?a:b);
  }

  double hash(int x,int y,int z) {
    var n = (x*73856093 ^ y*19349663 ^ z*83492791 ^ planet.seed) & 0x7fffffff;
    n = ((n ^ (n >> 13))*1274126177) & 0x7fffffff;
    return n / 2147483647;
  }
  double noise(double x,double y,double z) {
    final a=x.floor(), b=y.floor(), c=z.floor();
    double smooth(double t)=>t*t*(3-2*t);
    double mix(double a,double b,double t)=>a+(b-a)*t;
    final u=smooth(x-a),v=smooth(y-b),w=smooth(z-c);
    double layer(int k)=>mix(mix(hash(a,b,k),hash(a+1,b,k),u),mix(hash(a,b+1,k),hash(a+1,b+1,k),u),v);
    return mix(layer(c),layer(c+1),w);
  }
  double detail(double x,double y,double z) => noise(x*5,y*5,z*5)*.55+noise(x*13,y*13,z*13)*.28+noise(x*35,y*35,z*35)*.12+noise(x*85,y*85,z*85)*.05;

  @override void paint(Canvas canvas, Size size) {
    final center=size.center(Offset.zero), r=radius(size,zoom);
    final paint=Paint();
    final random=math.Random(21);
    for(var i=0;i<95;i++) {
      final p=Offset(random.nextDouble()*size.width,random.nextDouble()*size.height);
      paint.color=Colors.white.withOpacity(.10+random.nextDouble()*.45);
      canvas.drawCircle(p,i%15==0?1.1:.45,paint);
    }
    final rect=Rect.fromCircle(center:center,radius:r);
    paint.shader=RadialGradient(colors:[const Color(0xff397fc1).withOpacity(.22),Colors.transparent],stops:const [.82,1]).createShader(Rect.fromCircle(center:center,radius:r*1.15));
    canvas.drawCircle(center,r*1.15,paint); paint.shader=null;
    final rows=<List<Tile>>[];
    for(final tile in planet.tiles) {
      if(rows.isEmpty || rows.last.first.lat!=tile.lat) rows.add(<Tile>[]);
      rows.last.add(tile);
    }
    Color rowColor(int row,double lon) {
      final tiles=rows[row]; final f=(lon/(2*math.pi)%1)*tiles.length;
      final i=f.floor()%tiles.length;
      return Color.lerp(biomeColors[tiles[i].biome],biomeColors[tiles[(i+1)%tiles.length].biome],f-f.floor())!;
    }
    Color surface(double lat,double lon,double x,double y,double z,double nx,double ny,double nz) {
      final d=detail(x,y,z);
      final row=((lat+math.pi/2)/math.pi*rows.length-.5+(d-.5)*2.4).clamp(0.0,rows.length-1.0).toDouble();
      final a=row.floor(), b=math.min(a+1,rows.length-1);
      final shifted=lon+(d-.5)*.18;
      var color=Color.lerp(rowColor(a,shifted),rowColor(b,shifted),row-a)!;
      final ocean=color.blue>color.red*1.25 && color.blue>color.green*1.1;
      if(ocean) {
        color=Color.lerp(const Color(0xff09294e),const Color(0xff347b98),(d*1.3).clamp(0.0,1.0).toDouble())!;
      } else {
        color=Color.lerp(color,const Color(0xff292f29),((1-d)*.38))!;
        color=Color.lerp(color,const Color(0xffded5ba),math.max(0.0,d-.45)*.65)!;
      }
      final ice=(lat.abs()-1.05+(d-.5)*.4).clamp(0.0,.35).toDouble()/.35;
      if(planet.temperature<35) color=Color.lerp(color,const Color(0xffd8e5ea),ice*.93)!;
      final cloud=detail(x*1.6+1.7,y*1.6-2,z*1.6+4);
      final moisture=(planet.water/45).clamp(0.0,1.0).toDouble();
      final cloudAlpha=((cloud-.51)*5).clamp(0.0,.88).toDouble()*moisture;
      color=Color.lerp(color,const Color(0xffe6edf2),cloudAlpha)!;
      final light=math.max(0.0,-nx*.56+ny*.48+nz*.67);
      final illumination=.07+.93*math.pow(light,.85).toDouble();
      color=Color.fromARGB(255,(color.red*illumination).round(),(color.green*illumination).round(),(color.blue*illumination).round());
      final rim=math.pow(1-nz.clamp(0.0,1.0),3).toDouble()*.42*light;
      return Color.lerp(color,const Color(0xff85c9fa),rim)!;
    }
    // Screen-space polar mesh maps every vertex back onto the rotating sphere.
    const rings=44, segments=144;
    final points=<Offset>[], colors=<Color>[], indices=<int>[];
    for(var j=0;j<=rings;j++) {
      final angle=j/rings*math.pi/2;
      final rho=math.sin(angle), nz=math.cos(angle);
      for(var i=0;i<=segments;i++) {
        final theta=i/segments*2*math.pi;
        final nx=rho*math.cos(theta), ny=rho*math.sin(theta);
        final y=ny*math.cos(pitch)+nz*math.sin(pitch);
        final z0=nz*math.cos(pitch)-ny*math.sin(pitch);
        final x=nx*math.cos(yaw)-z0*math.sin(yaw), z=z0*math.cos(yaw)+nx*math.sin(yaw);
        final lat=math.asin(y.clamp(-1.0,1.0).toDouble()), lon=math.atan2(x,z);
        points.add(center+Offset(nx*r,-ny*r));
        colors.add(surface(lat,lon,x,y,z,nx,ny,nz));
        if(j>0&&i>0) {
          final k=j*(segments+1)+i, p=k-segments-1;
          indices.addAll([k,p,p-1,k,p-1,k-1]);
        }
      }
    }
    canvas.save(); canvas.clipPath(Path()..addOval(rect));
    paint.color=Colors.white;
    canvas.drawVertices(ui.Vertices(ui.VertexMode.triangles,points,colors:colors,indices:indices),BlendMode.src,paint);
    canvas.restore();
  }
  @override bool shouldRepaint(covariant GlobePainter oldDelegate)=>true;
}
