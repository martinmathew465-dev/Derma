import 'package:admin_app/login%20(1).dart';
import 'package:flutter/material.dart';

class Fordpass extends StatefulWidget {
  const Fordpass({super.key});

  @override
  State<Fordpass> createState() => _FordpassState();
}

class _FordpassState extends State<Fordpass> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 225, 218, 218),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 137, 165, 179),
        title: Center(
          child: Text(
            'InputX',
            style: TextStyle(
              color: const Color.fromARGB(255, 21, 53, 109),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Form(
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(18.0),
                child: Text(
                  'Enter your email address to recieve a reset link and regain access to your account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color.fromARGB(255, 144, 139, 139),
                    fontSize: 13,
                  ),
                ),
              ),
              SizedBox(
                width: 500,
                height: 100,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    decoration: InputDecoration(
                      label: Text(
                        'Email address',
                        style: TextStyle(
                          color: const Color.fromARGB(255, 126, 123, 123),
                          fontSize: 15,
                        ),
                      ),
                      labelStyle: TextStyle(color: Colors.black),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      prefixIcon: Icon(Icons.email),
                    ),
                  ),
                ),
              ),
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateColor.resolveWith(
                    (states) => const Color.fromARGB(255, 137, 140, 234),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Login()),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Continue',
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
