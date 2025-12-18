import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Mod3Page extends StatefulWidget {
  const Mod3Page({super.key});

  @override
  State<Mod3Page> createState() => _Mod3PageState();
}

class _Mod3PageState extends State<Mod3Page> {
  List<dynamic> players = [];
  Map<String, dynamic>? player1;
  Map<String, dynamic>? player2;
  String? currentFeature1;
  String? currentFeature2;

  int correctAnswers = 0;
  int wrongAnswers = 0;
  String message = 'Özellik karşılaştırmasını yapmak için butona basın.';

  final List<String> features = ['pac', 'sho', 'pas', 'dri', 'defn', 'phy'];

  // Özelliklerin Türkçe isimleri
    final Map<String, String> featureNames = {
      'pac': 'hız',
      'sho': 'şut',
      'pas': 'pas',
      'dri': 'dribbling',
      'defn': 'defans',
      'phy': 'fizik',
    };

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPlayers();
  }

  Future<void> fetchPlayers() async {
    final url = Uri.parse('http://10.0.2.2:3000/FootballPlayers'); // backend adresini güncelle
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        players = jsonDecode(response.body);
        selectPlayers();
      } else {
        setState(() {
          message = 'Oyuncular yüklenemedi!';
        });
      }
    } catch (e) {
      setState(() {
        message = 'Hata: $e';
      });
    }
    setState(() {
      isLoading = false;
    });
  }

  void selectPlayers() {
    if (players.length < 2) {
      setState(() {
        message = 'Yeterli oyuncu yok.';
      });
      return;
    }

    final rand = Random();
    int idx1 = rand.nextInt(players.length);
    int idx2;
    do {
      idx2 = rand.nextInt(players.length);
    } while (idx2 == idx1);

    player1 = players[idx1];
    player2 = players[idx2];

    currentFeature1 = features[rand.nextInt(features.length)];
    currentFeature2 = features[rand.nextInt(features.length)];

    setState(() {
      message = 'Özellik karşılaştırmasını yapmak için butona basın.';
    });
  }

  void showFeature() {
    setState(() {
      message =
      '${player1!['name']} - ${featureNames[currentFeature1] ?? currentFeature1}\nVS\n${player2!['name']} - ${featureNames[currentFeature2] ?? currentFeature2}';
    });
  }

  void checkAnswer(String userAnswer) {
    final val1 = (player1![currentFeature1] ?? 0) as int;
    final val2 = (player2![currentFeature2] ?? 0) as int;

    String correctAnswer;
    if (val1 > val2) {
      correctAnswer = 'higher';
    } else if (val1 < val2) {
      correctAnswer = 'lower';
    } else {
      correctAnswer = 'same';
    }

    setState(() {
      if (userAnswer == correctAnswer) {
        correctAnswers++;
        message =
        'Doğru yaptınız!\n${player1!['name']} - ${featureNames[currentFeature1] ?? currentFeature1}: $val1\n${player2!['name']} - ${featureNames[currentFeature2] ?? currentFeature2}: $val2';
      } else {
        wrongAnswers++;
        message =
        'Yanlış cevap!\n${player1!['name']} - ${featureNames[currentFeature1] ?? currentFeature1}: $val1\n${player2!['name']} - ${featureNames[currentFeature2] ?? currentFeature2}: $val2';
      }
    });

    Future.delayed(Duration(seconds: 3), () {
      if (correctAnswers >= 5) {
        showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text('Tebrikler!'),
              content: Text('Kazandınız!'),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      resetGame();
                    },
                    child: Text('Tamam'))
              ],
            ));
      } else if (wrongAnswers >= 3) {
        showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text('Üzgünüz!'),
              content: Text('3 yanlışa ulaştınız, kaybettiniz.'),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      resetGame();
                    },
                    child: Text('Tamam'))
              ],
            ));
      } else {
        selectPlayers();
        setState(() {
          message = 'Özellik karşılaştırmasını yapmak için butona basın.';
        });
      }
    });
  }

  void resetGame() {
    correctAnswers = 0;
    wrongAnswers = 0;
    selectPlayers();
    setState(() {
      message = 'Özellik karşılaştırmasını yapmak için butona basın.';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
          appBar: AppBar(title: Text('Mod 3 - Stat Karşılaştırma')),
          body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Mod 3 - Stat Karşılaştırma'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            Text('Doğru: $correctAnswers  Yanlış: $wrongAnswers',
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 40),
            ElevatedButton(onPressed: showFeature, child: Text('Özellikleri Göster')),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                    onPressed: () => checkAnswer('higher'), child: Text('Higher')),
                ElevatedButton(onPressed: () => checkAnswer('same'), child: Text('Same')),
                ElevatedButton(onPressed: () => checkAnswer('lower'), child: Text('Lower')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
