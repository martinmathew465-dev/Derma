import 'dart:math';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:user_app/Register.dart';
import 'package:user_app/appoinment.dart';
import 'package:user_app/docterregis.dart';
import 'package:user_app/home.dart';
import 'package:user_app/loginn.dart';
import 'package:user_app/register.dart' hide Register;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  await Supabase.initialize(
    url: 'https://vhnszlapdonlbprggqce.supabase.co',
    anonKey: 'sb_publishable_KKtoP1fwB3nNDNqrAc207A_APFnJkIC',
  );
  runApp(MainApp());
}

final supabase = Supabase.instance.client;

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: Login());
  }
}
