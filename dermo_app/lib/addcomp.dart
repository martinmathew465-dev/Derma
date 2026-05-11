import 'package:flutter/material.dart';

class Addcomp extends StatefulWidget {
  const Addcomp({super.key});

  @override
  State<Addcomp> createState() => _AddcompState();
}

class _AddcompState extends State<Addcomp> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            Container(
              height: 910,
              width: 410,
              color: Colors.green,
              child: Column(
                children: [
                  Container(
                    height: 250,
                    width: 410,
                    color: const Color.fromARGB(255, 0, 0, 0),
                    child: Center(
                      child: Text(
                        "_.Complaint page",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 25,
                          color: const Color.fromARGB(255, 255, 119, 0),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: 660,
                    width: 410,
                    color: const Color.fromARGB(255, 0, 0, 0),
                    child: Column(
                      children: [
                        Container(
                          height: 440,
                          width: 370,
                          //color: const Color.fromARGB(255, 255, 255, 255),
                          child: Column(
                            children: [
                              SizedBox(height: 20),
                              Padding(
                                padding: EdgeInsetsGeometry.fromLTRB(
                                  0,
                                  0,
                                  260,
                                  0,
                                ),
                                child: Text(
                                  "Title",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: const Color.fromARGB(
                                      255,
                                      190,
                                      189,
                                      189,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 13),
                              Padding(
                                padding: EdgeInsetsGeometry.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  0,
                                ),
                                child: TextField(
                                  decoration: InputDecoration(
                                    label: Text(
                                      "title",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 15),
                              Padding(
                                padding: EdgeInsetsGeometry.fromLTRB(
                                  0,
                                  0,
                                  220,
                                  0,
                                ),
                                child: Text(
                                  "Complant",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: const Color.fromARGB(
                                      255,
                                      190,
                                      189,
                                      189,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 13),
                              Padding(
                                padding: EdgeInsetsGeometry.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  0,
                                ),
                                child: TextField(
                                  decoration: InputDecoration(
                                    label: Text(
                                      "enter your Complaint",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 15),

                              SizedBox(height: 25),
                              SizedBox(
                                width: 330,
                                child: ElevatedButton(
                                  onPressed: () {},

                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 15),
                                    backgroundColor: const Color.fromARGB(
                                      255,
                                      234,
                                      169,
                                      77,
                                    ),
                                  ),
                                  child: Text(
                                    "SUBMIT",
                                    style: TextStyle(
                                      color: const Color.fromARGB(
                                        255,
                                        98,
                                        97,
                                        97,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
