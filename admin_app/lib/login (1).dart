import 'package:admin_app/addpro.dart';
import 'package:admin_app/createac.dart';
import 'package:admin_app/fordpass.dart';
import 'package:admin_app/home.dart';
import 'package:flutter/material.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  Future<void> login() async {
    try {
      final authResponse = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final user = authResponse.user;
      if (user == null) throw Exception("Login failed");

      final response = await supabase
          .from('tbl_admin')
          .select()
          .eq('admin_id', user.id)
          .single();
      if (response != null) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => dash()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        title: Center(
          child: Text(
            'InputX',
            style: TextStyle(
              color: const Color.fromARGB(255, 255, 189, 35),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 500,
              height: 180,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: TextFormField(
                      decoration: InputDecoration(
                        label: Text(
                          'Email Address',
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
                  Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: TextFormField(
                      decoration: InputDecoration(
                        label: Text(
                          'Password',
                          style: TextStyle(
                            color: const Color.fromARGB(255, 126, 123, 123),
                            fontSize: 15,
                          ),
                        ),
                        labelStyle: TextStyle(color: Colors.black),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        suffixIcon: Icon(
                          Icons.visibility_off,
                          color: Colors.grey,
                        ),
                        prefixIcon: Icon(Icons.lock),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(
                        Icons.check_box_outline_blank,
                        color: const Color.fromARGB(255, 158, 158, 158),
                      ),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Remember me',
                      style: TextStyle(
                        fontSize: 13,
                        color: const Color.fromARGB(255, 255, 185, 44),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Fordpass()),
                        );
                      },
                      child: Text(
                        'Forgot password',
                        style: TextStyle(
                          color: Color.fromARGB(255, 255, 181, 7),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateColor.resolveWith(
                  (states) => const Color.fromARGB(255, 245, 158, 36),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => dash()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Log in',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Don't have an account?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color.fromARGB(255, 119, 115, 115),
                  fontSize: 13,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Createac()),
                );
              },
              child: Text(
                'Sign Up here',
                style: TextStyle(color: const Color.fromARGB(255, 90, 97, 90)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: TextFormField(),
            ),
            Text(
              'Or Continue With Account',
              style: TextStyle(
                color: const Color.fromARGB(255, 124, 118, 118),
                fontSize: 13,
              ),
            ),
            SizedBox(
              width: 80,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Icon(Icons.facebook, color: Colors.orangeAccent),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Icon(Icons.apple, color: Colors.orangeAccent),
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
