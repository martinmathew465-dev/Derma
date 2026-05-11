import 'package:admin_app/addpro.dart';
import 'package:flutter/material.dart';

class UserList extends StatefulWidget {
  const UserList({super.key});

  @override
  State<UserList> createState() => _UserListState();
}

class _UserListState extends State<UserList> {
  List<Map<String, dynamic>> userlist1 = [];

  @override
  void initState() {
    super.initState();
    fetchuserlist();
  }

  Future<void> fetchuserlist() async {
    final response = await supabase
        .from('tbl_user')
        .select('*,tbl_type(type_name)');

    setState(() {
      userlist1 = List<Map<String, dynamic>>.from(response);
    });
  }

  Future<void> updateUserStatus(dynamic uid, String status) async {
    await supabase
        .from('tbl_user')
        .update({'user_status': status})
        .eq('user_id', uid);

    fetchuserlist();

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("User marked as $status")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),

      appBar: AppBar(
        title: const Text("User Management"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.orangeAccent,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Manage Users",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent,
              ),
            ),

            const SizedBox(height: 20),

            /// LIST
            Expanded(
              child: userlist1.isEmpty
                  ? const Center(
                      child: Text(
                        "No users found",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      itemCount: userlist1.length,
                      itemBuilder: (context, index) {
                        final user = userlist1[index];

                        final typeData = user['tbl_type'];
                        String typeName = typeData is Map
                            ? typeData['type_name']
                            : "N/A";

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.4),
                            ),
                          ),

                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              /// LEFT SIDE
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor: Colors.grey[800],
                                    backgroundImage: user['user_photo'] != null
                                        ? NetworkImage(user['user_photo'])
                                        : null,
                                    child: user['user_photo'] == null
                                        ? const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),

                                  const SizedBox(width: 12),

                                  /// DETAILS
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user['user_name'] ?? '',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      Text(
                                        user['user_email'] ?? '',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                        ),
                                      ),

                                      Text(
                                        "Type: $typeName",
                                        style: const TextStyle(
                                          color: Colors.white70,
                                        ),
                                      ),

                                      Text(
                                        "Status: ${user['user_status'] ?? 'pending'}",
                                        style: const TextStyle(
                                          color: Colors.orangeAccent,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              /// ACTIONS
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.check,
                                      color: Colors.green,
                                    ),
                                    onPressed: () => updateUserStatus(
                                      user['user_id'],
                                      'active',
                                    ),
                                  ),

                                  IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => updateUserStatus(
                                      user['user_id'],
                                      'inactive',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
