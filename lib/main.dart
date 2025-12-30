import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Kiosk mode: Hide system UI
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
    overlays: [],
  );

  // Prevent screen from sleeping
  WakelockPlus.enable();

  // Lock to portrait mode
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medical Kiosk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: WillPopScope(
        // Prevent back button from closing app
        onWillPop: () async => false,
        child: const InitializationScreen(),
      ),
    );
  }
}

// Permanent in-memory cache (persists while app runs)
class LottieCache {
  LottieCache._();
  static final LottieCache instance = LottieCache._();

  final Map<String, LottieComposition> _cache = {};

  void add(String path, LottieComposition comp) => _cache[path] = comp;
  LottieComposition? get(String path) => _cache[path];
  bool has(String path) => _cache.containsKey(path);
  int get loadedCount => _cache.length;
}

class AnimationData {
  final String title;
  final String path;
  final IconData icon;

  const AnimationData(this.title, this.path, this.icon);
}

class AppConstants {
  static const animations = [
    AnimationData("Welcome", "assets/welcoming_video.json", Icons.waving_hand),
    AnimationData(
      "Blood Pressure",
      "assets/blood_pressure_body.json",
      Icons.favorite,
    ),
    AnimationData(
      "Body Composition",
      "assets/body_composition_body.json",
      Icons.accessibility_new,
    ),
    AnimationData("ECG", "assets/ecg_body.json", Icons.monitor_heart),
    AnimationData(
      "Height & Weight",
      "assets/height_and_weight_body.json",
      Icons.height,
    ),
    AnimationData("Oxygen", "assets/oxygen_video.json", Icons.air),
    AnimationData(
      "Temperature",
      "assets/temperature_body.json",
      Icons.thermostat,
    ),
  ];

  static const techExitCode = "9876"; // Secret code to exit kiosk mode
}

class InitializationScreen extends StatefulWidget {
  const InitializationScreen({super.key});

  @override
  State<InitializationScreen> createState() => _InitializationScreenState();
}

class _InitializationScreenState extends State<InitializationScreen> {
  double _progress = 0.0;
  String _currentAnimation = '';
  int _currentIndex = 0;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadAllAnimations();
  }

  Future<void> _loadAllAnimations() async {
    try {
      for (int i = 0; i < AppConstants.animations.length; i++) {
        final anim = AppConstants.animations[i];

        setState(() {
          _currentAnimation = anim.title;
          _currentIndex = i + 1;
          _progress = i / AppConstants.animations.length;
        });

        // Load composition
        final composition = await AssetLottie(anim.path).load();
        LottieCache.instance.add(anim.path, composition);

        // Small delay to show progress
        await Future.delayed(const Duration(milliseconds: 100));
      }

      setState(() => _progress = 1.0);

      // Wait a moment before transitioning
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Error loading animations: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.indigo.shade600, Colors.indigo.shade900],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.medical_services_rounded,
                    size: 100,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Medical Test Kiosk',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 60),
                  if (!_hasError) ...[
                    SizedBox(
                      width: 280,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _progress,
                          minHeight: 10,
                          backgroundColor: Colors.white30,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Loading: $_currentAnimation',
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$_currentIndex / ${AppConstants.animations.length}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 40),
                    const Text(
                      'This process happens only once.\nAnimations will be ready instantly after this.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white60,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ] else ...[
                    const Icon(
                      Icons.error_outline,
                      size: 80,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _hasError = false;
                          _progress = 0.0;
                          _currentIndex = 0;
                        });
                        _loadAllAnimations();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ],
              ),
            ),
          ),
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
  String _exitCodeInput = '';
  bool _showExitDialog = false;

  void _handleExitAttempt() {
    setState(() => _showExitDialog = true);
  }

  void _checkExitCode(String input) {
    if (input == AppConstants.techExitCode) {
      SystemNavigator.pop(); // Exit app
    } else if (input.length >= 4) {
      // Wrong code
      setState(() {
        _exitCodeInput = '';
        _showExitDialog = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid code'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _handleExitAttempt();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Select Your Medical Test',
            style: TextStyle(fontSize: 20, color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: Colors.indigo,
          automaticallyImplyLeading: false,
          actions: [
            // Hidden exit button
            GestureDetector(
              onLongPress: _handleExitAttempt,
              child: Container(
                padding: const EdgeInsets.all(16),
                child: const Icon(
                  Icons.power_settings_new,
                  color: Colors.transparent,
                ),
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: ListView.builder(
                itemCount: AppConstants.animations.length,
                itemBuilder: (context, index) {
                  final anim = AppConstants.animations[index];

                  return Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AnimationScreen(animation: anim),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.indigo.shade400,
                              Colors.indigo.shade700,
                            ],
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 20.0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            spacing: 16.0,
                            children: [
                              Icon(anim.icon, size: 20, color: Colors.white),
                              Text(
                                anim.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Exit dialog
            if (_showExitDialog)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Card(
                    margin: const EdgeInsets.all(32),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Enter Tech Code',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            autofocus: true,
                            obscureText: true,
                            maxLength: 4,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              letterSpacing: 8,
                            ),
                            decoration: const InputDecoration(
                              hintText: '••••',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              _exitCodeInput = value;
                              _checkExitCode(value);
                            },
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _showExitDialog = false;
                                _exitCodeInput = '';
                              });
                            },
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AnimationScreen extends StatelessWidget {
  final AnimationData animation;

  const AnimationScreen({super.key, required this.animation});

  @override
  Widget build(BuildContext context) {
    final composition = LottieCache.instance.get(animation.path);

    return WillPopScope(
      onWillPop: () async => true, // Allow back navigation to home
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          foregroundColor: Colors.white,
          title: Text(animation.title, style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.indigo,
        ),
        body: Center(
          child: composition != null
              ? Lottie(
                  composition: composition,
                  fit: BoxFit.contain,
                  repeat: true,
                )
              : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, size: 80, color: Colors.red),
                    SizedBox(height: 20),
                    Text(
                      'Animation not loaded',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
