import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/points_service.dart';

import 'awareness_screen.dart';
import 'events_screen.dart';
import 'registered_events_screen.dart';
import 'login_signup_screen.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginSignupScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Clean Sphere",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[300],
        actions: [
          // ✅ Points Display
          StreamBuilder<int>(
            stream: PointsService.getUserPoints(),
            builder: (context, snapshot) {
              final points = snapshot.data ?? 0;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    const Icon(Icons.stars, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      points.toString(),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Logout Button
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () => _logout(context),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 30),
            Text(
              "Welcome!",
              style: GoogleFonts.poppins(
                  fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Choose an option to explore",
              style: GoogleFonts.poppins(fontSize: 16),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: ListView(
                children: [
                  _buildCard(context, "Awareness",
                      Icons.lightbulb_outline, Colors.orange, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AwarenessScreen()),
                    );
                  }),
                  const SizedBox(height: 20),
                  _buildCard(
                      context, "Events", Icons.event, Colors.green, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const EventsScreen()),
                    );
                  }),
                  const SizedBox(height: 20),
                  _buildCard(context, "My Events",
                      Icons.check_circle, Colors.purple, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const RegisteredEventsScreen()),
                    );
                  }),
                  const SizedBox(height: 20),
                  _buildCard(context, "Play Game",
                      Icons.videogame_asset, Colors.teal, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const GameScreen()),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, String title, IconData icon,
      Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
        child: Container(
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: color.withOpacity(0.1),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 50, color: color),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}