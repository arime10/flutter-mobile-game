import 'package:flutter/material.dart';
// Mod1Page dosyasını import etmeyi unutma:
import 'mod2_page.dart';  // Mod1Page'in olduğu dosya yolunu kendine göre ayarla

class Mod2SelectPage extends StatelessWidget {
  final List<String> levels = ['Seviye 1', 'Seviye 2', 'Seviye 3', 'Seviye 4', 'Seviye 5'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mod 2 Seviye Seçimi'),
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
              return ModButton(
                title: level,
                onPressed: () {
                  if (level == 'Seviye 1') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => Mod2Page()),
                    );
                  } else {
                    // Diğer seviyeler için farklı sayfa veya uyarı koyabilirsin
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$level henüz aktif değil')),
                    );
                  }
                },
              );
            }).toList(),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 18),
          minimumSize: Size(double.infinity, 60),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: onPressed,
        child: Text(
          title,
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
