// main.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'manager_dashboard.dart';
import 'operator_dashboard.dart';
import 'technician_dashboard.dart';
import 'admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Equipment Tracking',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final user = snapshot.data;
          if (user == null) return const LoginScreen();
          // Fetch role and navigate
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
            builder: (context, roleSnapshot) {
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              if (roleSnapshot.hasError || !roleSnapshot.data!.exists) {
                // fallback: maybe logout or show error
                return const Scaffold(body: Center(child: Text('Error fetching role')));
              }
              final role = roleSnapshot.data!.get('role') as String? ?? 'Operator';
              return RoleBasedHome(role: role);
            },
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}

class RoleBasedHome extends StatelessWidget {
  final String role;
  const RoleBasedHome({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    switch (role) {
      case 'Manager':
        return const ManagerDashboard();
      case 'Operator':
        return const OperatorDashboard();
      case 'Technician':
        return const TechnicianDashboard();
      case 'Admin':
        return const AdminDashboard();
      default:
        return const OperatorDashboard(); // fallback
    }
  }
}