import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisteredEventsScreen extends StatefulWidget {
  const RegisteredEventsScreen({super.key});

  @override
  State<RegisteredEventsScreen> createState() =>
      _RegisteredEventsScreenState();
}

class _RegisteredEventsScreenState extends State<RegisteredEventsScreen> {
  List<Map<String, dynamic>> registeredEvents = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadRegisteredEvents();
  }

  Future<void> loadRegisteredEvents() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('registeredEvents')
          .get();

      final events = snapshot.docs.map((doc) {
        return {
          'title': doc.data().containsKey('title')
              ? doc['title']
              : doc.id,
          'date': doc.data().containsKey('date')
              ? doc['date']
              : 'No Date Available',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        registeredEvents = events;
        isLoading = false;
      });
    } else {
      if (!mounted) return;

      setState(() {
        registeredEvents = [];
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Registered Events',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[300],
      ),
      body: isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    "Loading your registered events...",
                    style: GoogleFonts.poppins(),
                  ),
                ],
              ),
            )
          : registeredEvents.isEmpty
              ? Center(
                  child: Text(
                    'You have not registered for any events yet.',
                    style: GoogleFonts.poppins(),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: registeredEvents.length,
                  itemBuilder: (context, index) {
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        title: Text(
                          registeredEvents[index]['title'],
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "📅 Date: ${registeredEvents[index]['date']}",
                          style: GoogleFonts.poppins(),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}