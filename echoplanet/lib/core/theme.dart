import 'package:flutter/material.dart';
const mint=Color(0xFF83F5C5);
const ink=Color(0xFF080E1C);
ThemeData echoTheme()=>ThemeData(useMaterial3:true,brightness:Brightness.dark,scaffoldBackgroundColor:ink,colorScheme:ColorScheme.fromSeed(seedColor:mint,brightness:Brightness.dark,surface:const Color(0xFF121C2D)),fontFamily:null,appBarTheme:const AppBarTheme(backgroundColor:ink),sliderTheme:const SliderThemeData(trackHeight:3),inputDecorationTheme:const InputDecorationTheme(border:OutlineInputBorder()));
