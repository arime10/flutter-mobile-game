import 'package:fctombala/screens/mod1SelectPage.dart';
import 'package:fctombala/screens/mod2SelectPage.dart';
import 'package:flutter/material.dart';
import 'screens/mod1_page.dart';
import 'screens/mod2_page.dart';
import 'screens/mod3_page.dart';
import 'screens/mod4_page.dart';
import 'screens/Mod1ScorePage.dart';
import 'screens/Mod2ScorePage.dart';


void main() {
  runApp(FootballGameApp());
}

class FootballGameApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Futbol Oyunu',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Futbol Oyunu'),
          centerTitle: true,
          bottom: TabBar(
            tabs: [
              Tab(text: 'Nasıl Oynanır?'),
              Tab(text: 'Modlar'),
              Tab(text: 'Skor Tablosu'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            HowToPlayTab(),
            ModsTab(),
            ScoreBoardTab(),
          ],
        ),
      ),
    );
  }
}

// ------------------- NASIL OYNANIR TAB -------------------
class HowToPlayTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Text(
          'Futbol Oyunu\'na hoş geldiniz!\n\n'
              '1. Modlar sekmesinden oynamak istediğiniz modu seçin.\n'
              '2. Her modun kendi kuralları ve oynanış şekli vardır.\n'
              '3. Oyun sonunda skorlarınız Skor Tablosu sekmesinde gösterilir.\n\n'
              'İyi eğlenceler!',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}

// ------------------- MODLAR TAB -------------------
class ModsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ModButton(
            title: 'Mod 1 - FC MOD',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Mod1SelectPage()),
              );
            },
          ),
          ModButton(
            title: 'Mod 2 - FUT MOD',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Mod2SelectPage()),
              );
            },
          ),
          ModButton(
            title: 'Mod 3 - HIGHER-LOWER',
            onPressed: () {
              Navigator.push(

                context,
                MaterialPageRoute(builder: (context) => Mod3Page()),
              );
            },
          ),
          ModButton(
            title: 'Mod 4 - GUESS THE PLAYER',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Mod4Page()),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ------------------- SKOR TABLOSU TAB -------------------
class ScoreBoardTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 40), // Daha fazla üst-alt boşluk
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          ModButton(
            title: 'Mod 1 Skorları',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => Mod1ScorePage()),
              );
            },
          ),
          SizedBox(height: 24), // Butonlar arası boşluk arttı
          ModButton(
            title: 'Mod 2 Skorları',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => Mod2ScorePage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ModButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;

  const ModButton({required this.title, required this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0), // Buton üst-alt boşluk arttı
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: 36, vertical: 20), // Buton içi boşluk büyüdü
          minimumSize: Size(280, 70), // Buton boyutu büyüdü
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: onPressed,
        child: Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)), // Yazı büyüdü
      ),
    );
  }
}
