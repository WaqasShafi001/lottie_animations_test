import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lottie Animation Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  final List<Map<String, String>> animations = const [
    {"title": "Animation 1", "path": "assets/blood_pressure_body.json"},
    {"title": "Animation 2", "path": "assets/body_composition_body.json"},
    {"title": "Animation 3", "path": "assets/ecg_body.json"},
    {"title": "Animation 4", "path": "assets/height_and_weight_body.json"},
    {"title": "Animation 5", "path": "assets/oxygen_video.json"},
    {"title": "Animation 6", "path": "assets/temperature_body.json"},
    {"title": "Animation 7", "path": "assets/welcoming_video.json"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie Animations'), centerTitle: true),
      body: ListView.builder(
        itemCount: animations.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final anim = animations[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              title: Text(anim["title"]!, style: const TextStyle(fontSize: 18)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AnimationPage(
                      title: anim["title"]!,
                      animationPath: anim["path"]!,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class AnimationPage extends StatelessWidget {
  final String title;
  final String animationPath;

  const AnimationPage({
    super.key,
    required this.title,
    required this.animationPath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Lottie.asset(
          animationPath,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.contain,
          repeat: true,
          animate: true,
        ),
      ),
    );
  }
}
