import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/planet_store.dart';
import '../domain/planet.dart';
import 'globe.dart';

class Studio extends StatefulWidget {
  final PlanetStore store;
  const Studio({super.key, required this.store});
  @override State<Studio> createState()=>_StudioState();
}
class _StudioState extends State<Studio> with WidgetsBindingObserver {
  late Planet planet;
  double yaw=.6, pitch=.15, zoom=1, initialZoom=1;
  Offset? last;
  Biome? brush;
  Timer? saveDelay;
  bool saveFailed=false;
  @override void initState(){
    super.initState(); WidgetsBinding.instance.addObserver(this);
    planet=widget.store.load()??(Planet.empty('New Horizon',DateTime.now().millisecondsSinceEpoch)..generate());
    scheduleSave();
  }
  void scheduleSave(){saveDelay?.cancel();saveDelay=Timer(const Duration(milliseconds:300),save);}
  Future<void> save() async {try{await widget.store.save(planet);if(mounted&&saveFailed)setState(()=>saveFailed=false);}catch(_){if(mounted)setState(()=>saveFailed=true);}}
  void change(VoidCallback f){setState(f);scheduleSave();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.inactive||state==AppLifecycleState.paused){saveDelay?.cancel();save();}}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);saveDelay?.cancel();super.dispose();}
  Future<void> rename() async {
    var name=planet.name;
    final result=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Planet name'),content:TextFormField(initialValue:name,maxLength:28,onChanged:(v)=>name=v),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,name.trim()),child:const Text('Save'))]));
    if(mounted&&result!=null&&result.isNotEmpty)change(()=>planet.name=result);
  }
  Future<void> create() async {
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Create a new world?'),content:const Text('This replaces your current planet.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Create'))]));
    if(mounted&&ok==true)change((){planet=Planet.empty('New Horizon',DateTime.now().millisecondsSinceEpoch)..generate();brush=null;yaw=.6;pitch=.15;zoom=1;});
  }
  Widget globe(double height)=>SizedBox(height:height,child:LayoutBuilder(builder:(context,c){
    final size=Size(c.maxWidth,c.maxHeight);
    return ClipRect(child:GestureDetector(behavior:HitTestBehavior.opaque,
      onTapUp:(d){final selected=brush;if(selected==null)return;final tile=GlobePainter.hit(planet,size,d.localPosition,yaw,pitch,zoom);if(tile!=null)change(()=>planet.paint(tile,selected,.22));},
      onScaleStart:(d){initialZoom=zoom;last=d.localFocalPoint;},
      onScaleUpdate:(d){final delta=d.localFocalPoint-(last??d.localFocalPoint);setState((){if(d.pointerCount>1){zoom=(initialZoom*d.scale).clamp(.7,1.7).toDouble();}else{yaw=(yaw+delta.dx*.008)%(6.283185307);pitch=(pitch+delta.dy*.008).clamp(-1.5,1.5).toDouble();}});last=d.localFocalPoint;},
      child:RepaintBoundary(child:CustomPaint(painter:GlobePainter(planet,yaw,pitch,zoom,0),size:size))));
  }));
  Widget stat(String name,String value)=>Expanded(child:Column(children:[Text(value,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w600)),const SizedBox(height:4),Text(name,style:const TextStyle(color:muted,fontSize:12))]));
  Widget controls()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('Shape your world',style:TextStyle(fontSize:20,fontWeight:FontWeight.w600)),
    const SizedBox(height:8),const Text('Choose terrain, then tap the planet. Drag to rotate.',style:TextStyle(color:muted)),const SizedBox(height:14),
    Wrap(spacing:8,runSpacing:8,children:[ChoiceChip(label:const Text('Explore'),selected:brush==null,onSelected:(_)=>setState(()=>brush=null)),for(final b in [Biome.ocean,Biome.forest,Biome.mountain,Biome.barren]) ChoiceChip(avatar:CircleAvatar(backgroundColor:biomeColors[b],radius:7),label:Text(switch(b){Biome.ocean=>'Ocean',Biome.forest=>'Forest',Biome.mountain=>'Mountain',_=>'Desert'}),selected:brush==b,onSelected:(selected)=>setState(()=>brush=selected?b:null))]),
    const SizedBox(height:22),Row(children:[const Text('Temperature'),const Spacer(),Text('${planet.temperature.round()} °C',style:const TextStyle(color:mint))]),
    Slider(value:planet.temperature.clamp(-80.0,100.0).toDouble(),min:-80,max:100,onChanged:(v)=>change(()=>planet.temperature=v)),
    const SizedBox(height:8),SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:create,icon:const Icon(Icons.auto_awesome),label:const Text('Create new planet'))),
    const SizedBox(height:10),Center(child:Text(saveFailed?'Local save failed':'Saved on this device automatically',style:const TextStyle(color:muted,fontSize:12))),
  ]);
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('EchoPlanet',style:TextStyle(fontWeight:FontWeight.w700)),actions:[IconButton(onPressed:rename,tooltip:'Rename planet',icon:const Icon(Icons.edit_outlined)),IconButton(onPressed:()=>setState((){yaw=.6;pitch=.15;zoom=1;}),tooltip:'Reset view',icon:const Icon(Icons.center_focus_strong))]),body:SafeArea(child:LayoutBuilder(builder:(context,c){
    final wide=c.maxWidth>=760;
    final view=Column(mainAxisSize:MainAxisSize.min,children:[Text(planet.name,style:const TextStyle(fontSize:26,fontWeight:FontWeight.w600)),globe(wide?(c.maxHeight-140).clamp(250.0,600.0).toDouble():(c.maxWidth*.94).clamp(260.0,480.0).toDouble()),const Text('Drag to rotate • Pinch to zoom',style:TextStyle(color:muted,fontSize:12)),const SizedBox(height:22),Row(children:[stat('Water','${planet.water.round()}%'),stat('Temperature','${planet.temperature.round()}°C'),stat('Habitability','${planet.habitability.round()}%')])]);
    return SingleChildScrollView(padding:const EdgeInsets.fromLTRB(20,8,20,28),child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1150),child:wide?Row(crossAxisAlignment:CrossAxisAlignment.center,children:[Expanded(flex:6,child:view),const SizedBox(width:32),Expanded(flex:4,child:controls())]):Column(children:[view,const SizedBox(height:28),const Divider(),const SizedBox(height:20),controls()]))));
  })));
}
