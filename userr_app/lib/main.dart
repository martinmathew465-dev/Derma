import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:userr_app/home.dart';
import 'package:userr_app/indexpage.dart';
import 'package:userr_app/login.dart';
import 'package:userr_app/register.dart';

import 'package:flutter/material.dart';

Future<void> main() async {
  await Supabase.initialize(
    url: 'https://vhnszlapdonlbprggqce.supabase.co',
    anonKey: 'sb_publishable_KKtoP1fwB3nNDNqrAc207A_APFnJkIC',
  );
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: Login());
  }
}
