import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'awareness_detail_screen.dart';

class AwarenessScreen extends StatelessWidget {
  const AwarenessScreen({super.key});

  final List<Map<String, String>> tips = const [
    {
      "title": "Hand Washing",
      "details": "• Handwashing with soap removes germs and prevents infections.\n"
          "• Reduces diarrheal diseases by up to 40% and respiratory infections by 20%.\n"
          "• Wash hands before eating, after using the toilet, and after coming home.",
      "video": "assets/videos/handwashing.mp4",
    },
    {
      "title": "Menstrual Hygiene",
      "details": "• Maintain menstrual hygiene using clean sanitary pads or cups.\n"
          "• Change products regularly and dispose of them safely.\n"
          "• Reduces infection risk and supports daily activity and confidence.",
      "video": "assets/videos/menstrual_hygiene.mp4",
    },
    {
      "title": "Toilet Sanitation",
      "details": "• Prevents spread of harmful bacteria and viruses.\n"
          "• Always flush and clean toilet surfaces regularly.\n"
          "• Wash hands thoroughly after using the toilet.\n"
          "• Helps protect water sources and the environment.",
      "video": "assets/videos/toilet_sanitation.mp4",
    },
    {
      "title": "Safe Drinking Water",
      "details": "• Clean water prevents diseases like cholera and diarrhea.\n"
          "• Boil or purify water if its safety is uncertain.\n"
          "• Store water in clean, covered containers.\n"
          "• Educate families on safe water practices.",
      "video": "assets/videos/safe_water.mp4",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Awareness Tips", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[300],
      ),
      body: ListView.builder(
        itemCount: tips.length,
        itemBuilder: (context, index) {
          final tip = tips[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.lightbulb_outline, color: Colors.blue),
              title: Text(tip["title"]!, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AwarenessScreenDetail(
                      title: tip["title"]!,
                      details: tip["details"]!,
                      video: tip["video"]!,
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
