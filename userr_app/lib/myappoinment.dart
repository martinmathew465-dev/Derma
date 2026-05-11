import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Myappoinment extends StatefulWidget {
  const Myappoinment({super.key});

  @override
  State<Myappoinment> createState() => _MyappoinmentState();
}

class _MyappoinmentState extends State<Myappoinment> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> appointments = [];
  bool isLoading = true;

  static const Color bg = Color(0xFF0B0B0B);
  static const Color card = Color(0xFF171717);
  static const Color orange = Color(0xFFFF6A00);

  @override
  void initState() {
    super.initState();
    fetchAppointments();
  }

  String formatMyDate(String? date) {
    if (date == null || date.isEmpty) return "N/A";
    return date.split('T')[0];
  }

  String formatMyTime(String? time) {
    if (time == null || time.isEmpty) return "N/A";

    try {
      List<String> parts = time.split(':');
      if (parts.length >= 2) {
        int hour = int.parse(parts[0]);
        int minute = int.parse(parts[1]);

        String period = hour >= 12 ? "PM" : "AM";
        int displayHour = hour % 12;
        if (displayHour == 0) displayHour = 12;

        String minuteStr = minute < 10 ? "0$minute" : "$minute";
        return "$displayHour:$minuteStr $period";
      }
    } catch (e) {
      return time;
    }
    return time;
  }

  Future<void> fetchAppointments() async {
    try {
      final userId = supabase.auth.currentUser!.id;

      final data = await supabase
          .from('tbl_appoinment')
          .select('''
        *,
        tbl_dermatologist(dermatologist_name,dermatologist_photo)
      ''')
          .eq('user_id', userId);

      setState(() {
        appointments = List<Map<String, dynamic>>.from(data);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Accepted":
        return Colors.green;
      case "Rejected":
        return Colors.red;
      default:
        return orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        title: const Text("My Appointments"),
        backgroundColor: card,
        foregroundColor: orange,
        elevation: 0,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : appointments.isEmpty
          ? const Center(
              child: Text(
                "No Appointments Found",
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final item = appointments[index];
                final doctor = item['tbl_dermatologist'] ?? {};
                final status = item['appoinment_status'] ?? "Pending";

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: orange.withOpacity(0.2)),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.black,
                            backgroundImage:
                                doctor['dermatologist_photo'] != null
                                ? NetworkImage(doctor['dermatologist_photo'])
                                : null,
                            child: doctor['dermatologist_photo'] == null
                                ? Icon(Icons.person, color: orange)
                                : null,
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              doctor['dermatologist_name'] ?? "Unknown Doctor",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: getStatusColor(status).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: getStatusColor(status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Text(
                        "Date: ${formatMyDate(item['appoinment_date'])}",
                        style: const TextStyle(color: Colors.white70),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        "Time: ${formatMyTime(item['appoinment_time'])}",
                        style: const TextStyle(color: Colors.white70),
                      ),

                      const SizedBox(height: 10),

                      if (status == "Pending")
                        Text(
                          "Waiting for doctor response...",
                          style: TextStyle(color: orange),
                        )
                      else if (status == "Accepted")
                        const Text(
                          "Appointment Accepted ✔",
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      else if (status == "Rejected")
                        const Text(
                          "Appointment Rejected ❌",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
