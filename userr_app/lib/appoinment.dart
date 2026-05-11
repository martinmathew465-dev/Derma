import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class Appoinment extends StatefulWidget {
  final String dermatologistId;

  const Appoinment(this.dermatologistId, {super.key});

  @override
  State<Appoinment> createState() => _AppoinmentState();
}

class _AppoinmentState extends State<Appoinment> {
  final supabase = Supabase.instance.client;

  String photo = "";
  String doctorName = "";
  String doctorexp = "";

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  static const Color bg = Color(0xFF0B0B0B);
  static const Color card = Color(0xFF171717);
  static const Color orange = Color(0xFFFF6A00);

  Future<void> fetchAppoin() async {
    try {
      final response = await supabase
          .from('tbl_dermatologist')
          .select()
          .eq('dermatologist_id', widget.dermatologistId)
          .single();

      setState(() {
        photo = response['dermatologist_photo'] ?? "";
        doctorName = response['dermatologist_name'] ?? "";
        doctorexp = response['dermatologist_experience'].toString();
      });
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> selectTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );

    if (picked != null) {
      setState(() => selectedTime = picked);
    }
  }

  Future<void> bookAppointment() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("User not logged in")));
        return;
      }

      if (selectedDate == null || selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select date and time")),
        );
        return;
      }

      await supabase.from('tbl_appoinment').insert({
        'user_id': user.id,
        'dermatologist_id': widget.dermatologistId,
        'appoinment_date': selectedDate!.toIso8601String(),
        'appoinment_time': "${selectedTime!.hour}:${selectedTime!.minute}",
        'appoinment_status': 'Pending',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Appointment Booked Successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Booking Failed: $e")));
    }
  }

  @override
  void initState() {
    super.initState();
    fetchAppoin();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        title: const Text("Book Appointment"),
        backgroundColor: card,
        foregroundColor: orange,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            /// DOCTOR CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: orange.withOpacity(0.3)),
              ),

              child: Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundImage: photo.isNotEmpty
                        ? NetworkImage(photo)
                        : null,
                    backgroundColor: Colors.black,
                    child: photo.isEmpty
                        ? Icon(Icons.person, color: orange)
                        : null,
                  ),
                  const SizedBox(width: 12),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctorName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "$doctorexp years experience",
                        style: TextStyle(color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "Select Schedule",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: orange,
              ),
            ),

            const SizedBox(height: 10),

            /// DATE
            ListTile(
              tileColor: card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: Icon(Icons.calendar_month, color: orange),
              title: Text(
                selectedDate == null
                    ? "Choose Date"
                    : selectedDate.toString().split(" ")[0],
                style: const TextStyle(color: Colors.white),
              ),
              onTap: selectDate,
            ),

            const SizedBox(height: 10),

            /// TIME
            ListTile(
              tileColor: card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: Icon(Icons.access_time, color: orange),
              title: Text(
                selectedTime == null
                    ? "Choose Time"
                    : selectedTime!.format(context),
                style: const TextStyle(color: Colors.white),
              ),
              onTap: selectTime,
            ),

            const SizedBox(height: 30),

            /// BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: bookAppointment,
                child: const Text(
                  "Confirm Booking",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
