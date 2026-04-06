import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import '../services/points_service.dart'; // ✅ IMPORT ADDED

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final List<Map<String, String>> events = [
  {
    "title": "Community Clean-up Drive",
    "date": "20 July 2025",
    "location": "Central Park",
    "description":
        "Join us to clean up the park and spread awareness on hygiene. Volunteers will be provided gloves, bags, and refreshments."
  },
  {
    "title": "Handwashing Workshop",
    "date": "5 August 2025",
    "location": "City School",
    "description":
        "Workshop on proper hand hygiene techniques. Learn why handwashing prevents illness."
  },
  {
    "title": "Plastic-Free Campaign",
    "date": "15 August 2025",
    "location": "Beach Side",
    "description":
        "Join us to eliminate single-use plastic. Clean the beach and educate visitors."
  },

  {
    "title": "Swachh Bharat Awareness Rally",
    "date": "2 September 2025",
    "location": "Main Market Area",
    "description":
        "Participate in a public awareness rally promoting cleanliness and proper waste disposal in our community."
  },

  {
    "title": "School Sanitation Drive",
    "date": "18 September 2025",
    "location": "Government High School",
    "description":
        "Help improve school hygiene by cleaning classrooms and educating students about sanitation practices."
  },
];

  final Set<String> registeredEvents = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadEventsFromFirestore();
  }

  Future<void> loadEventsFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('registeredEvents')
          .get();

      final eventTitles = snapshot.docs.map((doc) => doc.id).toSet();

      if (!mounted) return;

      setState(() {
        registeredEvents.clear();
        registeredEvents.addAll(eventTitles);
        isLoading = false;
      });
    } else {
      if (!mounted) return;

      setState(() {
        registeredEvents.clear();
        isLoading = false;
      });
    }
  }

  // ✅ UPDATED METHOD WITH POINTS
  Future<void> toggleRegister(String title) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('registeredEvents')
        .doc(title);

    if (registeredEvents.contains(title)) {
      // ❌ UNREGISTER (No points removed)
      await ref.delete();
      registeredEvents.remove(title);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Unregistered from $title")),
      );
    } else {
      final eventData =
          events.firstWhere((event) => event["title"] == title);

      await ref.set({
        'title': eventData["title"],
        'date': eventData["date"],
        'location': eventData["location"],
        'description': eventData["description"],
      });

      registeredEvents.add(title);

      // ✅ ADD 10 POINTS
      await PointsService.addPoints(10);

      showDialog(
  context: context,
  builder: (_) => AlertDialog(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
    title: const Icon(
      Icons.celebration,
      color: Colors.green,
      size: 50,
    ),
    content: Text(
      "Successfully Registered!\n\n+10 Points 🎉",
      textAlign: TextAlign.center,
      style: GoogleFonts.poppins(),
    ),
    actions: [
      TextButton(
        onPressed: () {
          Navigator.pop(context);
        },
        child: const Text("OK"),
      ),
    ],
  ),
);
    }

    if (!mounted) return;
    setState(() {});
  }

  void shareEvent(Map<String, String> event) {
    Share.share(
      "${event["title"]}\nDate: ${event["date"]}\nLocation: ${event["location"]}\n\n${event["description"]}",
    );
  }

  void showEventDetails(Map<String, String> event) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          event["title"]!,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("📅 Date: ${event["date"]}",
                  style: GoogleFonts.poppins()),
              Text("📍 Location: ${event["location"]}",
                  style: GoogleFonts.poppins()),
              const SizedBox(height: 10),
              Text(event["description"]!,
                  style: GoogleFonts.poppins()),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  toggleRegister(event["title"]!);
                  Navigator.pop(context);
                },
                child: Text(
                  registeredEvents.contains(event["title"])
                      ? "Unregister"
                      : "Join",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Events & Drives',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[300],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];

                return Card(
                  margin:
                      const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(
                      event["title"]!,
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "${event["date"]!} • ${event["location"]!}",
                      style: GoogleFonts.poppins(),
                    ),
                    onTap: () =>
                        showEventDetails(event),
                    trailing: IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () =>
                          shareEvent(event),
                    ),
                  ),
                );
              },
            ),
    );
  }
}