import 'package:admin_app/addgallery.dart';
import 'package:admin_app/addpro.dart';
import 'package:admin_app/addstock.dart';
import 'package:admin_app/dermolist.dart';
import 'package:admin_app/home.dart';
import 'package:admin_app/login%20(1).dart';
import 'package:admin_app/myproduct.dart';
import 'package:admin_app/register.dart';
import 'package:admin_app/subcate.dart';
import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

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
