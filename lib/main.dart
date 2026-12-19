import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MaPage extends StatefulWidget {
  const MaPage({super.key});

  @override
  State<MaPage> createState() => _MaPageState();
}

class _MaPageState extends State<MaPage> {
  String texteButton = "Dad's view";

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          texteButton = texteButton == "Dad's view"
              ? "Family view"
              : "Dad's view";
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.all(0),
        elevation: 0,
        shadowColor: Colors.transparent,
      ).copyWith(overlayColor: WidgetStateProperty.all(Colors.transparent)),
      child: Text(
        texteButton,
        style: TextStyle(
          color: Colors.green,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}

class FamilyHeader extends StatelessWidget {
  const FamilyHeader({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF318873);

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: Colors.white,
        child: Row(
          children: [
            // Logo
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.favorite_border,
                color: Colors.white,
                size: 27,
              ),
            ),

            const SizedBox(width: 10),

            // App name
            const Expanded(
              child: Text(
                'familycare',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF243C43),
                ),
              ),
            ),

            const SizedBox(width: 8),

            // View selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F8F5),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFFD7E9DF)),
              ),
              child: const MaPage(),
            ),

            const SizedBox(width: 12),

            // Notifications
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5EAE7)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none,
                    size: 26,
                    color: Color(0xFF354D43),
                  ),
                  Positioned(
                    top: 10,
                    right: 11,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE9A34B),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(child: Column(children: [const FamilyHeader()])),
      ),
    );
  }
}
