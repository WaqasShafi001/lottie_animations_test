import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:lottie_animations_test/password_dialog.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lottie Animation Preload Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const PreloadScreen(),
    );
  }
}

class LottieCompositionCache {
  LottieCompositionCache._();
  static final LottieCompositionCache instance = LottieCompositionCache._();

  final Map<String, LottieComposition> _cache = {};

  void add(String path, LottieComposition comp) => _cache[path] = comp;
  LottieComposition? get(String path) => _cache[path];
}

class PreloadScreen extends StatefulWidget {
  const PreloadScreen({super.key});

  @override
  State<PreloadScreen> createState() => _PreloadScreenState();
}

class _PreloadScreenState extends State<PreloadScreen> {
  double progress = 0.0;
  String status = "Starting...";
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
    _preloadCompositions();
  }

  Future<void> _preloadCompositions() async {
    for (int i = 0; i < animations.length; i++) {
      final anim = animations[i];
      setState(() => status = "Loading ${anim['title']}...");

      // Parse JSON → Composition (this takes the heavy work)
      final composition = await AssetLottie(
        anim['path']!,
        package: null,
      ).load();

      LottieCompositionCache.instance.add(anim['path']!, composition);

      setState(() => progress = (i + 1) / animations.length);
    }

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
              "Preparing animations...",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 250,
              child: LinearProgressIndicator(value: progress),
            ),
            const SizedBox(height: 16),
            Text(status),
            const SizedBox(height: 10),
            Text("${(progress * 100).toStringAsFixed(0)}%"),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Map<String, String>> animations = const [
    {"title": "Animation 1", "path": "assets/blood_pressure_body.json"},
    {"title": "Animation 2", "path": "assets/body_composition_body.json"},
    {"title": "Animation 3", "path": "assets/ecg_body.json"},
    {"title": "Animation 4", "path": "assets/height_and_weight_body.json"},
    {"title": "Animation 5", "path": "assets/oxygen_video.json"},
    {"title": "Animation 6", "path": "assets/temperature_body.json"},
    {"title": "Animation 7", "path": "assets/welcoming_video.json"},
  ];
  int _tapCount = 0;

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text("Kiosk App"),
      actions: [
        GestureDetector(
          onTap: () {
            _tapCount++;
            if (_tapCount == 3) {
              _tapCount = 0;
              showPasswordDialog(context);
            }
          },
          child: const SizedBox(
            width: 40,
            height: 40,
            child: Icon(Icons.circle, color: Colors.transparent),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: _buildAppBar(context),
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
                title: Text(
                  anim["title"]!,
                  style: const TextStyle(fontSize: 18),
                ),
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
    final comp = LottieCompositionCache.instance.get(animationPath);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: comp != null
            ? Lottie(composition: comp, fit: BoxFit.contain)
            : Lottie.asset(animationPath, fit: BoxFit.contain),
      ),
    );
  }
}
