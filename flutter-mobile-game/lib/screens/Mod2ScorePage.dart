import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Mod2ScorePage extends StatefulWidget {
  @override
  _Mod2ScorePageState createState() => _Mod2ScorePageState();
}

class _Mod2ScorePageState extends State<Mod2ScorePage> {
  List<dynamic> scores = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchScores();
  }

  Future<void> fetchScores() async {
    final url = Uri.parse('http://10.0.2.2:3000/HighScore2');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        // Puanlara göre azalan sıralama (yüksek puan en üstte)
        data.sort((a, b) => b['point'].compareTo(a['point']));

        setState(() {
          scores = data;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Sunucudan veri alınamadı: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Hata oluştu: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mod 2 Skorları'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(child: Text(errorMessage))
          : ListView.builder(
        itemCount: scores.length,
        itemBuilder: (context, index) {
          final item = scores[index];
          return ListTile(
            leading: Text('${index + 1}'), // sıra numarası
            title: Text(item['userName']),
            trailing: Text(item['point'].toString()),
          );
        },
      ),
    );
  }
}
