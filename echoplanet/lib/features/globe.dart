import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../domain/planet.dart';
class Projected {
  final Tile tile; final Offset point; final double z;
  Projected(this.tile,this.point,this.z);
}
List<Projected> project(Planet planet,Size size,double yaw,double pitch,double zoom){
  final center=size.center(Offset.zero);final radius=size.shortestSide*.40*zoom;
  final out=<Projected>[];
  for(final t in planet.tiles){final x=math.cos(t.lat)*math.sin(t.lon+yaw),y=math.sin(t.lat),z=math.cos(t.lat)*math.cos(t.lon+yaw);final yy=y*math.cos(pitch)-z*math.sin(pitch),zz=y*math.sin(pitch)+z*math.cos(pitch);if(zz>0)out.add(Projected(t,center+Offset(x*radius,-yy*radius),zz));}
  out.sort((a,b)=>a.z.compareTo(b.z));return out;
}
const biomeColors={Biome.barren:Color(0xFFB28D71),Biome.ocean:Color(0xFF2779BD),Biome.mountain:Color(0xFFB9C8D7),Biome.forest:Color(0xFF3EAF83),Biome.city:Color(0xFFFFCD78)};
class GlobePainter extends CustomPainter {
  final Planet planet;final double yaw,pitch,zoom;final double phase;
  GlobePainter(this.planet,this.yaw,this.pitch,this.zoom,this.phase);
  @override void paint(Canvas canvas,Size size){
    final c=size.center(Offset.zero),r=size.shortestSide*.40*zoom;final p=Paint();final random=math.Random(21);
    canvas.save();canvas.clipRect(Offset.zero&size);
    for(var i=0;i<130;i++){final pos=Offset(random.nextDouble()*size.width,random.nextDouble()*size.height);p.color=Colors.white.withOpacity(.12+random.nextDouble()*.42);canvas.drawCircle(pos,i%12==0?1.5:.65,p);}
    p.shader=RadialGradient(colors:[const Color(0xFF58D8D6).withOpacity(.20),Colors.transparent],stops:const [.65,1]).createShader(Rect.fromCircle(center:c,radius:r*1.25));canvas.drawCircle(c,r*1.25,p);p.shader=null;
    // Subtle orbital guides and atmospheric scattering.
    p.style=PaintingStyle.stroke;p.strokeWidth=.7;
    p.color=const Color(0xFF83C9DB).withOpacity(.15);
    canvas.drawCircle(c,r*1.12,p);canvas.drawCircle(c,r*1.21,p);
    p.style=PaintingStyle.fill;
    canvas.save();canvas.clipPath(Path()..addOval(Rect.fromCircle(center:c,radius:r)));p.color=const Color(0xFF384B57);canvas.drawCircle(c,r,p);
    for(final item in project(planet,size,yaw,pitch,zoom)){
      final base=biomeColors[item.tile.biome]!;final shade=(.47+.53*item.z).clamp(0,1).toDouble();p.color=Color.lerp(const Color(0xFF142334),base,shade)!;
      canvas.drawOval(Rect.fromCenter(center:item.point,width:r*.105*(.45+.55*item.z),height:r*.113),p);
      if(item.tile.biome==Biome.mountain&&item.z>.35){final s=r*.022;p.color=Colors.white.withOpacity(.48);canvas.drawPath(Path()..moveTo(item.point.dx-s,item.point.dy+s)..lineTo(item.point.dx,item.point.dy-s*1.5)..lineTo(item.point.dx+s,item.point.dy+s)..close(),p);}
      if(item.tile.biome==Biome.city&&item.z>.35){p.color=const Color(0xFFFFE4A3);canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center:item.point,width:r*.027,height:r*.045),const Radius.circular(2)),p);}
    }
    p.shader=RadialGradient(center:const Alignment(-.42,-.48),radius:1.1,colors:[Colors.white.withOpacity(.15),Colors.transparent,Colors.black.withOpacity(.72)],stops:const [0,.48,1]).createShader(Rect.fromCircle(center:c,radius:r));canvas.drawCircle(c,r,p);p.shader=null;
    if(planet.weather!=Weather.clear){final rain=math.Random(77);for(var i=0;i<45;i++){final x=c.dx-r+rain.nextDouble()*2*r,y=c.dy-r+((rain.nextDouble()+phase)%1)*2*r;p.color=Colors.white.withOpacity(.27);if(planet.weather==Weather.snow){canvas.drawCircle(Offset(x,y),1.5,p);}else{canvas.drawLine(Offset(x,y),Offset(x-3,y+9),p);}}}
    canvas.restore();p.color=const Color(0xFF8CF5E4).withOpacity(.62);p.style=PaintingStyle.stroke;p.strokeWidth=1.2;canvas.drawCircle(c,r,p);p.style=PaintingStyle.fill;canvas.restore();
  }
  @override bool shouldRepaint(covariant GlobePainter oldDelegate)=>true;
}
