import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:user_app/forget_password.dart';
import 'package:user_app/indexpage.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool rememberMe = false;
  bool isLoading = false;

  final supabase = Supabase.instance.client;

  /// 🎨 THEME
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  Future<void> loginUser() async {
    try {
      setState(() {
        isLoading = true;
      });

      // 1. Authenticate with Supabase Auth
      final authResponse = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final user = authResponse.user;

      if (user == null) {
        throw Exception("Login failed");
      }

      // 2. Fetch Dermatologist data
      final data = await supabase
          .from('tbl_dermatologist')
          .select()
          .eq('dermatologist_id', user.id)
          .maybeSingle();

      if (data == null) {
        throw Exception("Dermatologist profile not found");
      }

      // 3. Status Check Logic
      final String status = (data['dermatologist_status'] ?? "pending")
          .toString()
          .toLowerCase();

      if (status == "inactive") {
        // Sign out if blocked
        await supabase.auth.signOut();
        if (mounted) {
          showSnackBar("Your account has been blocked by admin", Colors.red);
        }
      } else if (status == "pending") {
        // Sign out if still pending approval
        await supabase.auth.signOut();
        if (mounted) {
          showSnackBar("Your account is still pending approval", Colors.orange);
        }
      } else if (status == "active") {
        // Navigate only if active
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const IndexPage()),
          );
        }
      } else {
        // Safety check for any other value
        await supabase.auth.signOut();
        if (mounted) {
          showSnackBar("Unauthorized access status", Colors.red);
        }
      }
    } catch (e) {
      if (mounted) {
        showSnackBar(e.toString(), Colors.black);
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  InputDecoration customInputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade500),

      prefixIcon: Icon(icon, color: orange),

      suffixIcon: suffixIcon,

      filled: true,
      fillColor: const Color(0xFF101010),

      contentPadding: const EdgeInsets.symmetric(vertical: 18),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade800),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: orange, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),

            child: Column(
              children: [
                const SizedBox(height: 30),

                /// LOGO
                Container(
                  height: 90,
                  width: 90,

                  decoration: BoxDecoration(
                    color: const Color(0xFF101010),
                    borderRadius: BorderRadius.circular(25),

                    border: Border.all(color: orange.withOpacity(0.3)),
                  ),

                  child: Icon(Icons.health_and_safety, size: 45, color: orange),
                ),

                const SizedBox(height: 20),

                /// TITLE
                Text(
                  "DermaCare",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: orange,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Welcome back! Login to continue",
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 15),
                ),

                const SizedBox(height: 35),

                /// LOGIN CARD
                Container(
                  padding: const EdgeInsets.all(22),

                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(24),

                    border: Border.all(color: orange.withOpacity(0.2)),

                    boxShadow: [
                      BoxShadow(
                        color: orange.withOpacity(0.08),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: Column(
                    children: [
                      /// EMAIL
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: Colors.white),

                        decoration: customInputDecoration(
                          hint: "Email Address",
                          icon: Icons.email_outlined,
                        ),
                      ),

                      const SizedBox(height: 18),

                      /// PASSWORD
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        style: const TextStyle(color: Colors.white),

                        decoration: customInputDecoration(
                          hint: "Password",
                          icon: Icons.lock_outline,

                          suffixIcon: IconButton(
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,

                              color: Colors.grey,
                            ),

                            onPressed: () => setState(
                              () => obscurePassword = !obscurePassword,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// REMEMBER + FORGOT
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: rememberMe,
                                activeColor: orange,

                                onChanged: (value) =>
                                    setState(() => rememberMe = value!),
                              ),

                              const Text(
                                "Remember me",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),

                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ForgetPassword(),
                                ),
                              );
                            },

                            child: Text(
                              "Forgot Password?",
                              style: TextStyle(
                                color: orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// LOGIN BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 52,

                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),

                          onPressed: isLoading ? null : loginUser,

                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "Log In",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                /// SIGNUP
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(color: Colors.grey),
                    ),

                    TextButton(
                      onPressed: () {},

                      child: Text(
                        "Sign Up",
                        style: TextStyle(
                          color: orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
