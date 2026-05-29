import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'screens/welcome.dart';
import 'firebase_options.dart';

void main() async {
  // 1. Flutter engine එක සූදානම් කිරීම
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 🚀 2. Firebase ස්ටාර්ට් කරන්න උත්සාහ කරනවා
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("Firebase Successfully Initialized!");
  } catch (e) {
    // ⚠️ මොකක් හරි දෝෂයක් ආවොත් ඒක මෙතනින් අල්ලලා ඇප් එක හිරවෙන්න නොදී ඉදිරියට යවනවා
    print("Firebase Initialization Error: $e");
  }

  // 3. ඇප් එක රන් කිරීම
  runApp(const FashionStoreApp());
}

class FashionStoreApp extends StatelessWidget {
  const FashionStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fashion Store App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5C7EE6)),
      ),
      home: const WelcomeScreen(),
    );
  }
}
