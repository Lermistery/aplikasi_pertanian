import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/pages/login_page.dart';
import 'leaderboard_page.dart';

class HomePage extends StatefulWidget {
  final String userId;
  final String username;
  final int initialLevel;
  final int initialXP;

  const HomePage({
    super.key,
    required this.userId,
    required this.username,
    required this.initialLevel,
    required this.initialXP,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentLevel = 1;
  int currentXP = 0;
  int targetXP = 100;
  List tanamanList = [];
  bool isLoading = true;

  TextEditingController namaTanamanController = TextEditingController();
  TextEditingController lokasiController = TextEditingController();
  TextEditingController catatanController = TextEditingController();
  TimeOfDay? selectedReminderTime;

  final String baseUrl = "http://localhost/aplikasi_pertanian";

  @override
  void initState() {
    super.initState();
    currentLevel = widget.initialLevel;
    currentXP = widget.initialXP;
    targetXP = 100 + (currentLevel * 50);
    _getPlants();
  }

  String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  TimeOfDay stringToTimeOfDay(String timeStr) {
    final parts = timeStr.split(":");
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Map<String, dynamic> _cekStatusAir(
    String? lastWateredStr,
    String? reminderTimeStr,
  ) {
    if (lastWateredStr == null)
      return {
        "text": "Baru Tanam 🌱",
        "color": Colors.green,
        "canWater": false,
      };
    DateTime lastWatered = DateTime.parse(lastWateredStr);
    DateTime now = DateTime.now();
    Duration diff = now.difference(lastWatered);

    bool isReminderTime = false;
    if (reminderTimeStr != null) {
      TimeOfDay jadwal = stringToTimeOfDay(reminderTimeStr);
      if (now.hour > jadwal.hour ||
          (now.hour == jadwal.hour && now.minute >= jadwal.minute)) {
        if (lastWatered.day != now.day) isReminderTime = true;
      }
    }

    if (diff.inHours >= 24 || isReminderTime) {
      return {"text": "Butuh Air! 🥵", "color": Colors.red, "canWater": true};
    } else if (diff.inHours >= 12) {
      return {
        "text": "Mulai Kering 😐",
        "color": Colors.orange,
        "canWater": true,
      };
    } else {
      return {"text": "Segar 💧", "color": Colors.blue, "canWater": false};
    }
  }

  Future<void> _siramTanaman(String id) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/water_plant.php"),
        body: {"id": id},
      );
      if (response.statusCode == 200) {
        _getPlants();
        _tambahXP(10);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Segar kembali! +10 XP 💧"),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _saveProgress() async {
    try {
      await http.post(
        Uri.parse("$baseUrl/update_progress.php"),
        body: {
          "user_id": widget.userId,
          "level": currentLevel.toString(),
          "xp": currentXP.toString(),
        },
      );
    } catch (e) {
      print(e);
    }
  }

  void _tambahXP(int amount) {
    setState(() {
      currentXP += amount;
      if (currentXP >= targetXP) {
        currentLevel++;
        currentXP = currentXP - targetXP;
        targetXP += 50;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("🎉 LEVEL UP! Level $currentLevel"),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      _saveProgress();
    });
  }

  Future<void> _getPlants() async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/get_plants.php"),
        body: {"user_id": widget.userId},
      );
      if (response.statusCode == 200) {
        setState(() {
          tanamanList = jsonDecode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _addPlantToDB() async {
    String jamSiram = selectedReminderTime != null
        ? formatTimeOfDay(selectedReminderTime!)
        : "07:00";
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/add_plant.php"),
        body: {
          "user_id": widget.userId,
          "name": namaTanamanController.text,
          "location": lokasiController.text,
          "notes": catatanController.text,
          "reminder_time": jamSiram,
        },
      );
      if (response.statusCode == 200) {
        _getPlants();
        _tambahXP(20);
        Navigator.pop(context);
        _clearControllers();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Tanaman disimpan! +20 XP"),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _updatePlantDB(String id) async {
    String jamSiram = selectedReminderTime != null
        ? formatTimeOfDay(selectedReminderTime!)
        : "07:00";
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/edit_plant.php"),
        body: {
          "id": id,
          "name": namaTanamanController.text,
          "location": lokasiController.text,
          "notes": catatanController.text,
          "reminder_time": jamSiram,
        },
      );
      if (response.statusCode == 200) {
        _getPlants();
        Navigator.pop(context);
        _clearControllers();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Update Berhasil! ✅"),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _deletePlant(String id) async {
    await http.post(Uri.parse("$baseUrl/delete_plant.php"), body: {"id": id});
    _getPlants();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Tanaman dihapus."),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _clearControllers() {
    namaTanamanController.clear();
    lokasiController.clear();
    catatanController.clear();
    selectedReminderTime = null;
  }

  void _showInputModal({Map? existingData}) async {
    bool isEdit = existingData != null;
    if (isEdit) {
      namaTanamanController.text = existingData['name'];
      lokasiController.text = existingData['location'];
      catatanController.text = existingData['notes'];
      if (existingData['reminder_time'] != null)
        selectedReminderTime = stringToTimeOfDay(existingData['reminder_time']);
    } else {
      _clearControllers();
      selectedReminderTime = const TimeOfDay(hour: 7, minute: 0);
    }

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Row(
                children: [
                  Icon(
                    isEdit ? Icons.edit : Icons.edit_note,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 10),
                  Text(isEdit ? "Edit Tanaman" : "Catat Tanaman"),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaTanamanController,
                      decoration: const InputDecoration(
                        labelText: "Nama Tanaman",
                        prefixIcon: Icon(Icons.grass),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: lokasiController,
                      decoration: const InputDecoration(
                        labelText: "Lokasi Lahan",
                        prefixIcon: Icon(Icons.pin_drop),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.alarm, color: Colors.orange),
                              const SizedBox(width: 10),
                              Text(
                                selectedReminderTime != null
                                    ? "Ingatkan: ${formatTimeOfDay(selectedReminderTime!)}"
                                    : "Pilih Jam",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () async {
                              final TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime:
                                    selectedReminderTime ?? TimeOfDay.now(),
                              );
                              if (picked != null)
                                setStateModal(() {
                                  selectedReminderTime = picked;
                                });
                            },
                            child: const Text("Ubah"),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: catatanController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Catatan",
                        prefixIcon: Icon(Icons.note),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Batal",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () {
                    isEdit
                        ? _updatePlantDB(existingData['id'])
                        : _addPlantToDB();
                  },
                  child: Text(
                    isEdit ? "Update Data" : "Simpan Data",
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  final List<Map<String, dynamic>> bankSoal = [
    {
      "tanya": "Padi sebaiknya dipanen umur berapa?",
      "opsiA": "90 HST",
      "opsiB": "110-120 HST",
      "jawaban": "B",
    },
    {
      "tanya": "Pupuk Urea mengandung unsur?",
      "opsiA": "Nitrogen",
      "opsiB": "Kalium",
      "jawaban": "A",
    },
    {
      "tanya": "Wereng coklat menyerang bagian?",
      "opsiA": "Batang Padi",
      "opsiB": "Akar",
      "jawaban": "A",
    },
    {
      "tanya": "Sistem jajar legowo bertujuan?",
      "opsiA": "Optimasi Cahaya",
      "opsiB": "Hemat Air",
      "jawaban": "A",
    },
    {
      "tanya": "Jagung termasuk jenis?",
      "opsiA": "Palawija",
      "opsiB": "Sayuran",
      "jawaban": "A",
    },
    {
      "tanya": "PH Tanah ideal padi?",
      "opsiA": "4 - 5",
      "opsiB": "5.5 - 7",
      "jawaban": "B",
    },
    {
      "tanya": "Pestisida pembunuh jamur?",
      "opsiA": "Insektisida",
      "opsiB": "Fungisida",
      "jawaban": "B",
    },
    {
      "tanya": "Traktor tangan pakai BBM?",
      "opsiA": "Solar",
      "opsiB": "Bensin",
      "jawaban": "A",
    },
    {
      "tanya": "Gulma adalah?",
      "opsiA": "Tanaman Pengganggu",
      "opsiB": "Tanaman Hias",
      "jawaban": "A",
    },
    {
      "tanya": "Hidroponik pakai media?",
      "opsiA": "Tanah",
      "opsiB": "Air",
      "jawaban": "B",
    },
  ];

  void _bukaKuis() {
    int randomIndex = Random().nextInt(bankSoal.length);
    var randomSoal = bankSoal[randomIndex];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: const [
            Icon(Icons.psychology, color: Colors.orange),
            SizedBox(width: 10),
            Text("Kuis Tani Harian"),
          ],
        ),
        content: Text(
          randomSoal['tanya'],
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              _cekJawaban("A", randomSoal['jawaban']);
            },
            child: Text(randomSoal['opsiA']),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              Navigator.pop(context);
              _cekJawaban("B", randomSoal['jawaban']);
            },
            child: Text(
              randomSoal['opsiB'],
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _cekJawaban(String pil, String kunci) {
    if (pil == kunci) {
      _tambahXP(30);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Benar! +30 XP 🌟"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Yah salah..."),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // --- UI RESPONSIVE GRID ---
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isDesktop = screenWidth > 800;

    return Scaffold(
      backgroundColor:
          Colors.grey[100], // Background abu-abu muda biar card menonjol
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.eco, color: Colors.white, size: 32),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                "TaniApp",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _bukaKuis,
            icon: const Icon(Icons.quiz, color: Colors.yellow),
            tooltip: "Kuis",
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (c) =>
                    LeaderboardPage(currentUsername: widget.username),
              ),
            ),
            icon: const Icon(Icons.emoji_events, color: Colors.orangeAccent),
            tooltip: "Leaderboard",
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PopupMenuButton(
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  "$currentLevel",
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              itemBuilder: (c) => [
                PopupMenuItem(
                  enabled: false,
                  child: Text("Halo ${widget.username}"),
                ),
                PopupMenuItem(
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (c) => const LoginPage()),
                  ),
                  child: const Text("Logout"),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green,
        onPressed: () => _showInputModal(),
        label: const Text(
          "Tambah Tanam",
          style: TextStyle(color: Colors.white),
        ),
        icon: const Icon(Icons.add, color: Colors.white),
      ),

      body: Column(
        children: [
          // Header Gamifikasi (Full Width)
          Container(
            padding: const EdgeInsets.all(24),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Level $currentLevel",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          "$currentXP / $targetXP XP",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: currentXP / targetXP,
                      color: Colors.yellowAccent,
                      backgroundColor: Colors.green[800],
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : tanamanList.isEmpty
                ? const Center(
                    child: Text(
                      "Belum ada tanaman. Yuk mulai nanam!",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                :
                  // GRID VIEW RESPONSIVE (2 Kolom di Desktop, 1 Kolom di HP)
                  GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isDesktop ? 2 : 1, // Logic Grid Pintar
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: isDesktop
                          ? 2.5
                          : 1.8, // Atur tinggi kartu
                    ),
                    itemCount: tanamanList.length,
                    itemBuilder: (context, index) {
                      final item = tanamanList[index];
                      var statusAir = _cekStatusAir(
                        item['last_watered'],
                        item['reminder_time'],
                      );

                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: statusAir['color'].withOpacity(
                                        0.1,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.water_drop,
                                      color: statusAir['color'],
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['name'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.alarm,
                                              size: 16,
                                              color: Colors.grey,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              "Jadwal: ${item['reminder_time'] ?? '07:00'}",
                                              style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          statusAir['text'],
                                          style: TextStyle(
                                            color: statusAir['color'],
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Colors.blue,
                                        ),
                                        onPressed: () =>
                                            _showInputModal(existingData: item),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        onPressed: () =>
                                            _deletePlant(item['id']),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const Divider(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item['notes'].isEmpty
                                          ? "-"
                                          : item['notes'],
                                      style: const TextStyle(
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: statusAir['canWater']
                                          ? Colors.blue
                                          : Colors.grey.shade300,
                                      foregroundColor: statusAir['canWater']
                                          ? Colors.white
                                          : Colors.grey,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 12,
                                      ),
                                    ),
                                    onPressed: statusAir['canWater']
                                        ? () => _siramTanaman(item['id'])
                                        : null,
                                    icon: const Icon(Icons.shower, size: 18),
                                    label: const Text("SIRAM"),
                                  ),
                                ],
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
