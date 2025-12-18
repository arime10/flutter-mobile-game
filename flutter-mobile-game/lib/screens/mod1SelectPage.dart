import 'package:flutter/material.dart';
import 'package:fctombala/screens/mod1_page.dart';
import 'package:fctombala/screens/mod1.1Page.dart';  // Yeni sayfa için import

class Mod1SelectPage extends StatefulWidget {
  @override
  _Mod1SelectPageState createState() => _Mod1SelectPageState();
}

class _Mod1SelectPageState extends State<Mod1SelectPage> {
  final List<String> levels = ['Seviye 1', 'Seviye 2', 'Seviye 3', 'Seviye 4', 'Seviye 5'];

  bool seviye2Aktif = false;  // Başta kapalı

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mod 1 Seviye Seçimi'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bir seviye seçin:',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ...levels.map((level) {
              bool aktif = false;
              if (level == 'Seviye 1') aktif = true;
              if (level == 'Seviye 2' && seviye2Aktif) aktif = true;

              return ElevatedButton(
                onPressed: aktif
                    ? () {
                  if (level == 'Seviye 1') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Mod1Page(
                          onComplete: () {
                            setState(() {
                              seviye2Aktif = true;
                            });
                          },
                        ),
                      ),
                    );
                  } else if (level == 'Seviye 2') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Mod1_1Page(),
                      ),
                    );
                  }
                }
                    : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$level henüz aktif değil')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: aktif ? Colors.blue : Colors.grey,
                ),
                child: Text(level),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
