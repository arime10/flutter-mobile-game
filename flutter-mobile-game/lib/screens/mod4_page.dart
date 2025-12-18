import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Player {
  final int id;
  final String name;
  final String team;
  final String nationality;
  final String positions;
  final String foot;
  final int birth;

  Player({
    required this.id,
    required this.name,
    required this.team,
    required this.nationality,
    required this.positions,
    required this.foot,
    required this.birth,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'],
      name: json['name'],
      team: json['team'],
      nationality: json['nationality'],
      positions: json['positions'],
      foot: json['foot'],
      birth: json['birth'],
    );
  }
}

class Mod4Page extends StatefulWidget {
  const Mod4Page({super.key});

  @override
  State<Mod4Page> createState() => _Mod4PageState();
}

class _Mod4PageState extends State<Mod4Page> {
  List<Player> players = [];
  int currentIndex = 0;
  int correctGuesses = 0;
  int lives = 3;
  bool isButtonDisabled = false;
  final TextEditingController guessController = TextEditingController();
  String message = '';

  @override
  void initState() {
    super.initState();
    fetchPlayers();
  }

  Future<void> fetchPlayers() async {
    try {
      final response = await http.get(Uri.parse('http://10.0.2.2:3000/guess')); // backend adresini ayarla
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final shuffledPlayers = data.map((e) => Player.fromJson(e)).toList();
        shuffledPlayers.shuffle();
        setState(() {
          players = shuffledPlayers;
        });
      } else {
        setState(() {
          message = 'Veri alınamadı!';
        });
      }
    } catch (e) {
      setState(() {
        message = 'Hata oluştu: $e';
      });
    }
  }

  void checkGuess() {
    if (isButtonDisabled || guessController.text.trim().isEmpty) return;

    final input = normalize(guessController.text);
    final correctName = normalize(players[currentIndex].name);

    setState(() {
      isButtonDisabled = true;
    });

    Future.delayed(Duration(milliseconds: 500), () {
      if (input == correctName) {
        setState(() {
          correctGuesses++;
          message = 'Tebrikler, doğru tahmin!';
          currentIndex++;

          if (correctGuesses == 5) {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: Text('Tebrikler!'),
                content: Text('Oyun bitti, kazandınız!'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      resetGame();
                    },
                    child: Text('Yeniden Başla'),
                  )
                ],
              ),
            );
          }
        });
      } else {
        setState(() {
          lives--;
          message = 'Yanlış tahmin! Tekrar deneyin.';
          if (lives == 0) {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: Text('Oyun Bitti'),
                content: Text('Tüm haklarınız bitti.'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      resetGame();
                    },
                    child: Text('Yeniden Başla'),
                  )
                ],
              ),
            );
          }
        });
      }

      guessController.clear();
      setState(() {
        isButtonDisabled = false;
      });
    });
  }

  void resetGame() {
    setState(() {
      correctGuesses = 0;
      lives = 3;
      currentIndex = 0;
      message = '';
      players.shuffle();
    });
  }

  String normalize(String input) {
    return input.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();
  }

  @override
  Widget build(BuildContext context) {
    if (players.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Mod 4 - Futbolcu Tahmini')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final player = players[currentIndex];

    return Scaffold(
      appBar: AppBar(title: Text('Mod 4 - Futbolcu Tahmini')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Milliyet: ${player.nationality}', style: TextStyle(fontSize: 18)),
            Text('Takım: ${player.team}', style: TextStyle(fontSize: 18)),
            Text('Mevki: ${player.positions}', style: TextStyle(fontSize: 18)),
            Text('Ayak: ${player.foot}', style: TextStyle(fontSize: 18)),
            Text('Doğum: ${player.birth}', style: TextStyle(fontSize: 18)),
            SizedBox(height: 16),
            TextField(
              controller: guessController,
              decoration: InputDecoration(
                labelText: 'Oyuncu Adı',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: isButtonDisabled ? null : checkGuess,
              child: Text('Tahmin Et'),
            ),
            SizedBox(height: 16),
            Text(message, style: TextStyle(color: Colors.red, fontSize: 16)),
            SizedBox(height: 16),
            Text('Doğru Tahmin: $correctGuesses / 5'),
            Text('Kalan Hak: $lives'),
          ],
        ),
      ),
    );
  }
}
