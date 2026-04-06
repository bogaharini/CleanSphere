import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import '../services/points_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final List<Map<String, String>> items = [
    {"name": "Banana Peel", "type": "organic"},
    {"name": "Plastic Bottle", "type": "recyclable"},
    {"name": "Apple Core", "type": "organic"},
    {"name": "Newspaper", "type": "recyclable"},
    {"name": "Egg Shell", "type": "organic"},
    {"name": "Glass Jar", "type": "recyclable"},
    {"name": "Aluminum Can", "type": "recyclable"},
    {"name": "Cardboard Box", "type": "recyclable"},
    {"name": "Metal Spoon", "type": "recyclable"},
    {"name": "Tetra Pak", "type": "recyclable"},
    {"name": "Plastic Straw", "type": "recyclable"},
    {"name": "Paper Cup", "type": "recyclable"},
    {"name": "Magazine", "type": "recyclable"},
    {"name": "Orange Peel", "type": "organic"},
    {"name": "Tea Leaves", "type": "organic"},
    {"name": "Bread Crust", "type": "organic"},
    {"name": "Vegetable Scraps", "type": "organic"},
    {"name": "Coffee Grounds", "type": "organic"},
    {"name": "Flower Petals", "type": "organic"},
    {"name": "Rice Leftovers", "type": "organic"},
  ];

  Map<String, String>? currentItem;

  int score = 0;
  int rounds = 0;

  @override
  void initState() {
    super.initState();
    generateNewItem();
  }

  // ✅ Generate new question (no repeat)
  void generateNewItem() {
    Map<String, String> newItem;

    do {
      newItem = items[Random().nextInt(items.length)];
    } while (currentItem != null && newItem == currentItem);

    setState(() {
      currentItem = newItem;
    });
  }

  // ✅ Center popup
  void showCenterMessage(String message, bool isCorrect) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: isCorrect ? Colors.green[100] : Colors.red[100],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 1), () {
      Navigator.of(context).pop();
      nextQuestion();
    });
  }

  Future<void> checkAnswer(String selectedType) async {
    if (currentItem?["type"] == selectedType) {
      setState(() {
        score++;
      });

      // ✅ Add 1 point to Firestore
      await PointsService.addPoints(1);

      showCenterMessage("Correct! +1 Point 🎉", true);
    } else {
      showCenterMessage("Wrong Answer ❌", false);
    }
  }

  void nextQuestion() {
    if (rounds >= 4) {
      showResult();
      return;
    }

    setState(() {
      rounds++;
      generateNewItem();
    });
  }

  void showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(
          "Game Over!",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Your Score: $score / 5",
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                score = 0;
                rounds = 0;
                generateNewItem();
              });
              Navigator.of(context).pop();
            },
            child: const Text("Play Again"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text("Exit"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Trash Sorting Game",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[300],
      ),
      body: Center(
        child: currentItem == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Score: $score",
                    style: GoogleFonts.poppins(fontSize: 22),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    "Where should this go?",
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    currentItem!["name"]!,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => checkAnswer("organic"),
                        icon: const Icon(Icons.eco),
                        label: const Text("Organic"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => checkAnswer("recyclable"),
                        icon: const Icon(Icons.recycling),
                        label: const Text("Recyclable"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}