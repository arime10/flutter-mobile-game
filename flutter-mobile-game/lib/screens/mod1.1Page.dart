import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Mod1_1Page extends StatefulWidget {
  final VoidCallback? onComplete;

  const Mod1_1Page({super.key, this.onComplete});

  @override
  State<Mod1_1Page> createState() => _Mod1_1PageState();
}

class _Mod1_1PageState extends State<Mod1_1Page> {
  List<Map<String, dynamic>> playerList = [];
  int currentPlayerIndex = 0;
  int kalanRound = 35;
  int puan = 0;
  int kalanSure = 10;
  Timer? timer;

  // Kutuların doğruluk ID’leri
  final List<Map<String, dynamic>> kutuIDleri = [
  {'team_id': 12},     {'country_id': 1002}, {'team_id': 30},     {'country_id': 1003}, {'team_id': 1003},
{'team_id': 1004},   {'team_id': 1005},    {'team_id': 1006},   {'team_id': 1007},    {'team_id': 1008},
{'country_id': 1004},{'team_id': 1009},     {'team_id': 1010},   {'country_id': 18},   {'team_id': 1011},
{'country_id': 11},  {'country_id': 1006}, {'team_id': 27},     {'team_id': 1013},    {'country_id': 1007},
{'team_id': 1014},   {'country_id': 12},   {'country_id': 1008},{'team_id': 1015},     {'country_id': 20},
];

  List<bool> kutuGorunurluk = List.generate(25, (index) => true);

  // Resimlerin dosya yolları
  final List<String> resimDosyalari = List.generate(
      25,
          (index) => 'assets/kutular/image${index + 1}.png'
  );

  @override
  void initState() {
    super.initState();
    fetchPlayers();
  }

  Future<void> fetchPlayers() async {
    final response = await http.get(Uri.parse("http://10.0.2.2:3000/players1_1")); // Android emülatörü için 10.0.2.2

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      setState(() {
        playerList = data.map((e) => e as Map<String, dynamic>).toList();
      });
      startTimer();
    } else {
      print("Veri alınamadı: ${response.statusCode}");
    }
  }

  void turuAtla() {
    timer?.cancel();
    if (kalanRound <= 1 || currentPlayerIndex >= playerList.length - 1) {
      ilerleSiradakiOyuncuya(); // Aynı oyun sonu ekranına yönlendir
    } else {
      setState(() {
        currentPlayerIndex++;
        kalanRound--;
      });
      startTimer();
    }
  }

  void startTimer() {
    timer?.cancel();
    kalanSure = 10;
    timer = Timer.periodic(Duration(seconds: 1), (t) {
      setState(() {
        kalanSure--;
        if (kalanSure <= 0) {
          ilerleSiradakiOyuncuya();
        }
      });
    });
  }

  Future<bool> sendScoreToServer(String name, int point) async {
    final url = Uri.parse("http://10.0.2.2:3000/HighScore");

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'point': point}),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        print("Puan gönderilemedi: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Hata oluştu: $e");
      return false;
    }
  }
  Future<bool> puaniBackendeGonder(String name, int puan) async {
    final url = Uri.parse("http://10.0.2.2:3000/HighScore");

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'point': puan}),
      );

      return response.statusCode == 201;
    } catch (e) {
      print("Puan gönderme hatası: $e");
      return false;
    }
  }

  void showNameInputDialog() {
    TextEditingController nameController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("Oyun Bitti"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Toplam Puanınız: $puan"),
            SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "İsminizi Girin",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              String enteredName = nameController.text.trim();
              if (enteredName.isEmpty) {
                // İsim boşsa uyarı verebilirsin veya işlem yapma
                return;
              }

              puaniBackendeGonder(enteredName, puan).then((success) {
                if (success) {
                  Navigator.pop(context); // Dialogu kapat

                  setState(() {
                    currentPlayerIndex = 0;
                    kalanRound = 35;
                    puan = 0;
                    kutuGorunurluk = List.generate(25, (index) => true);
                    startTimer();
                  });
                } else {
                  // Backend gönderimi başarısızsa hata mesajı gösterebilirsin
                  // Örnek:
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Puan kaydedilemedi, lütfen tekrar deneyin.")),
                  );
                }
              });
            },
            child: Text("Kaydet ve Tekrar Oyna"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Dialogu kapat
              Navigator.pop(context); // Ana menüye dön
            },
            child: Text("Ana Menüye Dön"),
          ),
        ],
      ),
    );
  }





  void ilerleSiradakiOyuncuya() {
    timer?.cancel();

    if (kalanRound <= 1 || currentPlayerIndex >= playerList.length - 1) {
      // Oyun bitti, isim al ve puanı gönder
      TextEditingController nameController = TextEditingController();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: Text("Oyun Bitti"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Toplam Puanınız: $puan"),
              SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "İsminizi Girin",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                String enteredName = nameController.text.trim();
                if (enteredName.isEmpty) {
                  // İsim boşsa uyarı verebilirsin veya işlem yapma
                  return;
                }

                puaniBackendeGonder(enteredName, puan).then((success) {
                  if (success) {
                    Navigator.pop(context); // Dialogu kapat

                    setState(() {
                      currentPlayerIndex = 0;
                      kalanRound = 35;
                      puan = 0;
                      kutuGorunurluk = List.generate(25, (index) => true);
                      startTimer();
                    });
                  } else {
                    // Backend gönderimi başarısızsa hata mesajı gösterebilirsin
                    // Örnek:
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Puan kaydedilemedi, lütfen tekrar deneyin.")),
                    );
                  }
                });
              },
              child: Text("Kaydet ve Tekrar Oyna"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Dialogu kapat
                Navigator.pop(context); // Ana menüye dön
              },
              child: Text("Ana Menüye Dön"),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        currentPlayerIndex++;
        kalanRound--;
      });
      startTimer();
    }
  }


  void Function()? onComplete;

  void kutuyaTikla(int index) {
    if (!kutuGorunurluk[index]) return;

    final player = playerList[currentPlayerIndex];
    final kutu = kutuIDleri[index];

    bool dogru = false;

    if (kutu.containsKey('team_id') && kutu['team_id'].toString() == player['team_id'].toString()) {
      dogru = true;
    }
    if (kutu.containsKey('country_id') && kutu['country_id'].toString() == player['country_id'].toString()) {
      dogru = true;
    }

    setState(() {
      if (dogru) {
        puan += 50;
        kutuGorunurluk[index] = false;
      } else {
        if (puan <= 20) {
          puan = 0;
        } else {
          puan -= 20;
        }
      }
      bool tumKutularKapandi = !kutuGorunurluk.contains(true);

      if (tumKutularKapandi) {
        timer?.cancel();

        TextEditingController nameController = TextEditingController();

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: Text("Oyun Bitti"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Toplam Puanınız: $puan"),
                SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: "İsminizi Girin",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  String enteredName = nameController.text.trim();
                  if (enteredName.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Lütfen isminizi girin.")),
                    );
                    return;
                  }

                  puaniBackendeGonder(enteredName, puan).then((success) {
                    if (success) {
                      Navigator.pop(context); // Dialogu kapat

                      // Burada onComplete çağrılmalı
                      if (widget.onComplete != null) {
                        widget.onComplete!();
                      }

                      Navigator.pop(context); // Ana menüye dönmek için
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Puan kaydedilemedi, lütfen tekrar deneyin.")),
                      );
                    }
                  });
                },
                child: Text("Kaydet ve Ana Menüye Dön"),
              ),
            ],
          ),
        );
      }
      else {
        ilerleSiradakiOyuncuya();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (playerList.isEmpty) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final oyuncu = playerList[currentPlayerIndex];

    return Scaffold(
      appBar: AppBar(title: Text('Mod 1 - Eşleştirme')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 8.0,
              alignment: WrapAlignment.center,
              children: [
                _infoBox("⏱ Kalan Süre", kalanSure.toString()),
                _infoBox("👤 Futbolcu", oyuncu['player_name']),
                _infoBox("🔁 Kalan Round", kalanRound.toString()),
                _infoBox("🏆 Puan", "$puan"),
                ElevatedButton.icon(
                  onPressed: turuAtla,
                  icon: Icon(Icons.skip_next),
                  label: Text("Atla"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),

              ],
            ),
          ),
          // Kutuları ve görselleri göster
          Container(
            padding: const EdgeInsets.only(top: 30),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6.0,  // Kutular arası yatay mesafe
              runSpacing: 6.0,  // Kutular arası dikey mesafe
              children: List.generate(25, (index) {
                return Visibility(
                  visible: kutuGorunurluk[index], // Gizlilik durumu
                  child: GestureDetector(
                    onTap: () => kutuyaTikla(index),
                    child: Container(
                      width: (MediaQuery.of(context).size.width - 48) / 5,  // 5 sütun
                      height: (MediaQuery.of(context).size.width - 48) / 5, // 5 sütun
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Image.asset(
                          resimDosyalari[index],  // Resim dosyasını yükle
                          fit: BoxFit.fill,  // Resmi kutuyu tamamen dolduracak şekilde ayarla
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBox(String label, String value) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blueAccent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          Text(
            value,
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
