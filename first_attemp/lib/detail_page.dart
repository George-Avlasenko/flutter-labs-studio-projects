import 'package:flutter/material.dart';
import 'Page1.dart';

class DetailPage extends StatelessWidget {
  final String title;
  final String price;
  final String image;

  const DetailPage({
    Key? key,
    required this.title,
    required this.price,
    required this.image,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(image, height: 200),
            const SizedBox(height: 16),
            Text(title,
                style:
                const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(price,
                style: TextStyle(fontSize: 20, color: Colors.grey[700])),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Назад (pop)'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const Page1()),
                );
              },
              child: const Text('Назад на Page1'),
            ),
          ],
        ),
      ),
    );
  }
}
