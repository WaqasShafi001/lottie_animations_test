import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lottie Preload Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const PreloadScreen(),
    );
  }
}

/// Preloads all Lottie animations before entering HomePage
class PreloadScreen extends StatefulWidget {
  const PreloadScreen({super.key});

  @override
  State<PreloadScreen> createState() => _PreloadScreenState();
}

class _PreloadScreenState extends State<PreloadScreen> {
  double progress = 0.0;
  String status = "Preparing...";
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
  void initState() {
    super.initState();
    _preloadAnimations();
  }

  Future<void> _preloadAnimations() async {
    for (int i = 0; i < animations.length; i++) {
      final anim = animations[i];
      setState(() {
        status = "Loading ${anim['title']}...";
      });

      // 1️⃣ Load JSON asset into memory
      final jsonString = await rootBundle.loadString(anim['path']!);

      // 2️⃣ Optionally parse JSON to warm up Lottie decoding
      await LottieComposition.fromBytes(utf8.encode(jsonString));

      // 3️⃣ Cache JSON string globally for instant reuse
      LottieCache.instance.add(anim['path']!, jsonString);

      // Update progress
      setState(() {
        progress = (i + 1) / animations.length;
      });
    }

    // When done, go to HomePage
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Preloading Animations...",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 250,
              child: LinearProgressIndicator(value: progress),
            ),
            const SizedBox(height: 12),
            Text(status),
            const SizedBox(height: 20),
            Text("${(progress * 100).toStringAsFixed(0)}%"),
          ],
        ),
      ),
    );
  }
}

/// Simple in-memory cache for preloaded JSON
class LottieCache {
  LottieCache._();
  static final LottieCache instance = LottieCache._();

  final Map<String, String> _cache = {};

  void add(String path, String json) => _cache[path] = json;
  String? get(String path) => _cache[path];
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
    final cachedJson = LottieCache.instance.get(animationPath);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: cachedJson != null
            ? Lottie.memory(
                utf8.encode(cachedJson),
                fit: BoxFit.contain,
                repeat: true,
                animate: true,
              )
            : Lottie.asset(
                animationPath,
                fit: BoxFit.contain,
                repeat: true,
                animate: true,
              ),
      ),
    );
  }
}
