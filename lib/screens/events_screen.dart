import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';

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
      "description": "Join us to clean up the park and spread awareness on hygiene. Volunteers will be provided gloves, bags, and refreshments. This initiative aims to instill civic responsibility. We’ll collect plastic and organic waste separately. Experts will speak on waste segregation. Local authorities support cleanup logistics. Art competitions too. Participation certificates for all. Rally after cleanup. Be part of a greener tomorrow!"
    },
    {
      "title": "Handwashing Workshop",
      "date": "5 August 2025",
      "location": "City School",
      "description": "Workshop on proper hand hygiene techniques. Learn why handwashing prevents illness. Demonstrations with soap and water. Educational videos. Free hygiene kits. Parents encouraged to join. Fun quizzes. Prizes for posters. Expert infection tips. Join to create a clean culture!"
    },
    {
      "title": "Plastic-Free Campaign",
      "date": "15 August 2025",
      "location": "Beach Side",
      "description": "Join us to eliminate single-use plastic. Clean the beach and educate visitors. Distribute cloth bags and bottles. Flash mobs and plays. Volunteers survey usage trends. Support from eco-clubs. Info booths on alternatives. Eco-warrior badges for participants. Photography contest. Say goodbye to plastic pollution!"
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

  Future<void> toggleRegister(String title) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('registeredEvents')
        .doc(title);

    if (registeredEvents.contains(title)) {
      await ref.delete();
      registeredEvents.remove(title);
    } else {
      await ref.set({'title': title});
      registeredEvents.add(title);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Reminder set for $title")),
      );
    }
    if (!mounted) return;
    setState(() {});
  }

  void shareEvent(Map<String, String> event) {
    Share.share(
      "${event["title"]}\nDate: ${event["date"]}\nLocation: ${event["location"]}\n${event["description"]}",
    );
  }

  void showEventDetails(Map<String, String> event) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(event["title"]!, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Date: ${event["date"]}", style: GoogleFonts.poppins()),
              Text("Location: ${event["location"]}", style: GoogleFonts.poppins()),
              const SizedBox(height: 10),
              Text(event["description"]!, style: GoogleFonts.poppins()),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  toggleRegister(event["title"]!);
                  Navigator.pop(context);
                },
                child: Text(
                  registeredEvents.contains(event["title"]) ? "Unregister" : "Join",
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
        title: Text('Events & Drives', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[300],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                final isRegistered = registeredEvents.contains(event["title"]);

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(event["title"]!, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      "${event["date"]!} • ${event["location"]!}\n${event["description"]!}",
                      style: GoogleFonts.poppins(),
                    ),
                    isThreeLine: true,
                    onTap: () => showEventDetails(event),
                    trailing: IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () => shareEvent(event),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
