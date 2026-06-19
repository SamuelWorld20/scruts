import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../screens/home_screen.dart';
import '../../auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyASolvUFAvXvHMv2Cl2yDssQjB4dQwekBE',
      appId: '1:905402047317:web:139a724d652713fbc8eddc',
      messagingSenderId: '905402047317',
      projectId: 'scruts-adfb1',
      storageBucket: 'scruts-adfb1.firebasestorage.app',
      authDomain: 'scruts-adfb1.firebaseapp.com',
      measurementId: 'G-QHMQYCZ2GY',
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SCRUTS',
        home: const HomeScreen(),
      ),
    );
  }
}
