import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class LeaderboardPage extends StatefulWidget {
  final String currentUsername; // Biar kita tau mana "Saya"

  const LeaderboardPage({super.key, required this.currentUsername});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  List leaderboard = [];
  bool isLoading = true;

  final String baseUrl = "http://localhost/aplikasi_pertanian";

  @override
  void initState() {
    super.initState();
    _getLeaderboard();
  }

  Future<void> _getLeaderboard() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/get_leaderboard.php"),
      );
      if (response.statusCode == 200) {
        setState(() {
          leaderboard = jsonDecode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Peringkat Petani",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header Keren
                Container(
                  padding: const EdgeInsets.all(16),
                  width: double.infinity,
                  color: Colors.green.shade50,
                  child: Column(
                    children: const [
                      Icon(Icons.emoji_events, size: 60, color: Colors.orange),
                      SizedBox(height: 10),
                      Text(
                        "Top Petani Rajin",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                // List Peringkat
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: leaderboard.length,
                    separatorBuilder: (c, i) => const Divider(),
                    itemBuilder: (context, index) {
                      final user = leaderboard[index];
                      final int rank = index + 1;
                      final bool isMe =
                          user['username'] == widget.currentUsername;

                      // Tentukan Icon Medali
                      Widget? leadingIcon;
                      if (rank == 1)
                        leadingIcon = const Icon(
                          Icons.emoji_events,
                          color: Colors.amber,
                          size: 32,
                        ); // Emas
                      else if (rank == 2)
                        leadingIcon = const Icon(
                          Icons.emoji_events,
                          color: Colors.grey,
                          size: 30,
                        ); // Perak
                      else if (rank == 3)
                        leadingIcon = const Icon(
                          Icons.emoji_events,
                          color: Colors.brown,
                          size: 28,
                        ); // Perunggu
                      else
                        leadingIcon = CircleAvatar(
                          backgroundColor: Colors.green.shade100,
                          child: Text(
                            "$rank",
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );

                      return Container(
                        decoration: isMe
                            ? BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.green),
                              )
                            : null,
                        child: ListTile(
                          leading: leadingIcon,
                          title: Text(
                            user['username'],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isMe
                                  ? Colors.green.shade800
                                  : Colors.black,
                            ),
                          ),
                          subtitle: isMe
                              ? const Text(
                                  "Itu Kamu!",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                  ),
                                )
                              : null,
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "Level ${user['level']}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                "${user['xp']} XP",
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
