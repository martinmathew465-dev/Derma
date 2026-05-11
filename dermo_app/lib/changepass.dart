import 'package:flutter/material.dart';

class Changepfp extends StatefulWidget {
  const Changepfp({super.key});

  @override
  State<Changepfp> createState() => _ChangepfpState();
}

class _ChangepfpState extends State<Changepfp> {
  bool obscureOldPassword = true;
  bool obscureNewPassword = true;
  bool obscureConfirmPassword = true;

  /// 🎨 THEME
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  InputDecoration customDecoration({
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade500),

      filled: true,
      fillColor: const Color(0xFF101010),

      contentPadding: const EdgeInsets.symmetric(vertical: 18),

      prefixIcon: Icon(Icons.lock_outline, color: orange),

      suffixIcon: IconButton(
        onPressed: onToggle,
        icon: Icon(
          obscure ? Icons.visibility_off : Icons.visibility,
          color: Colors.grey,
        ),
      ),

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

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: card,

        iconTheme: IconThemeData(color: orange),

        title: Text(
          "Change Password",
          style: TextStyle(color: orange, fontWeight: FontWeight.bold),
        ),
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(22),

              border: Border.all(color: orange.withOpacity(0.2)),

              boxShadow: [
                BoxShadow(
                  color: orange.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),

            child: Column(
              children: [
                /// ICON
                Container(
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: const Color(0xFF101010),
                    shape: BoxShape.circle,
                    border: Border.all(color: orange.withOpacity(0.2)),
                  ),

                  child: Icon(Icons.lock_reset, size: 40, color: orange),
                ),

                const SizedBox(height: 20),

                Text(
                  "Update Your Password",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: orange,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Create a strong password to keep your account secure.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                ),

                const SizedBox(height: 30),

                /// OLD PASSWORD
                TextFormField(
                  obscureText: obscureOldPassword,
                  style: const TextStyle(color: Colors.white),

                  decoration: customDecoration(
                    hint: "Old Password",
                    obscure: obscureOldPassword,

                    onToggle: () {
                      setState(() {
                        obscureOldPassword = !obscureOldPassword;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 18),

                /// NEW PASSWORD
                TextFormField(
                  obscureText: obscureNewPassword,
                  style: const TextStyle(color: Colors.white),

                  decoration: customDecoration(
                    hint: "New Password",
                    obscure: obscureNewPassword,

                    onToggle: () {
                      setState(() {
                        obscureNewPassword = !obscureNewPassword;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 18),

                /// CONFIRM PASSWORD
                TextFormField(
                  obscureText: obscureConfirmPassword,
                  style: const TextStyle(color: Colors.white),

                  decoration: customDecoration(
                    hint: "Confirm Password",
                    obscure: obscureConfirmPassword,

                    onToggle: () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 35),

                /// UPDATE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),

                    onPressed: () {},

                    child: const Text(
                      "Update Password",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
