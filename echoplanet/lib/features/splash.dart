import 'dart:async';
import 'package:flutter/material.dart';
import '../data/planet_store.dart';
import '../domain/planet.dart';
import 'studio.dart';
import 'globe.dart';
class Splash extends StatefulWidget {
  final PlanetStore store;
  const Splash({super.key,required this.store});
  @override State<Splash> createState()=>_SplashState();
}
class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController animation;
  late final Planet preview;
  Timer? timer;
  @override void initState(){super.initState();preview=Planet.empty('Echo',12)..generate();animation=AnimationController(vsync:this,duration:const Duration(seconds:12))..repeat();timer=Timer(const Duration(milliseconds:2300),(){if(mounted)Navigator.of(context).pushReplacement(PageRouteBuilder(pageBuilder:(_,a,b)=>Studio(store:widget.store),transitionsBuilder:(_,a,b,child)=>FadeTransition(opacity:a,child:child)));});}
  @override void dispose(){timer?.cancel();animation.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[SizedBox(width:260,height:260,child:AnimatedBuilder(animation:animation,builder:(_,__)=>CustomPaint(painter:GlobePainter(preview,animation.value*6.283,.2,1,0)))),const Text('E C H O P L A N E T',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800)),const SizedBox(height:12),const Text('A universe begins with you.',style:TextStyle(color:Colors.white54)),const SizedBox(height:32),const SizedBox(width:90,child:LinearProgressIndicator())])));
}
