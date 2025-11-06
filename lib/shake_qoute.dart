import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';

class ShakeQuoteScreen extends StatefulWidget {
  const ShakeQuoteScreen({super.key});

  @override
  State<ShakeQuoteScreen> createState() => _ShakeQuoteScreenState();
}

class _ShakeQuoteScreenState extends State<ShakeQuoteScreen> {
  static const eventChannel = EventChannel("shake_event_channel");
  static const methodChannel = MethodChannel("shake_method_channel");

  StreamSubscription? _subscription;
  String quote = "Shake your phone to get inspired ✨";
  bool _isListening = false;

  final List<String> quotes = [
    "Believe in yourself 🌟",
    "Keep going, you're doing great 💪",
    "Dream big, work hard 🚀",
    "Every day is a new chance 🌅",
    "Focus on progress, not perfection 🎯"
  ];

  @override
  void initState() {
    super.initState();
    _subscription = eventChannel.receiveBroadcastStream().listen((event) {
      if (event == "SHAKE_DETECTED" && _isListening) {
        _showRandomQuote();
      }
    });
  }

  Future<void> _startListening() async {
    try {
      await methodChannel.invokeMethod("startListening");
      setState(() {
        _isListening = true;
      });
    } catch (e) {
      debugPrint("Error starting listener: $e");
    }
  }

  Future<void> _stopListening() async {
    try {
      await methodChannel.invokeMethod("stopListening");
      setState(() {
        _isListening = false;
      });
    } catch (e) {
      debugPrint("Error stopping listener: $e");
    }
  }

  void _showRandomQuote() {
    setState(() {
      quote = quotes[Random().nextInt(quotes.length)];
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF1A1A1A);
    const Color cardColor = Color(0xFF2E2E2E);
    const Color accentColor = Color(0xFFD4AF37);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          "Shake for Inspiration",
          style: GoogleFonts.lato(
            color: accentColor.withOpacity(0.8),
            fontWeight: FontWeight.w300,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 25,
                      spreadRadius: -10,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                  child: Text(
                    quote,
                    key: ValueKey<String>(quote),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lora(
                      fontSize: 22,
                      fontWeight: FontWeight.w400,
                      color: Colors.white70,
                      height: 1.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 70),
              SizedBox(
                width: 250,
                height: 50,
                child: TextButton.icon(
                  onPressed: () {
                    if (_isListening) {
                      _stopListening();
                    } else {
                      _startListening();
                    }
                  },
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      _isListening ? Icons.pause : Icons.play_arrow,
                      key: ValueKey<bool>(_isListening),
                      color: backgroundColor,
                    ),
                  ),
                  label: Text(
                    _isListening ? "Stop Listening" : "Start Listening",
                    style: GoogleFonts.lato(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: backgroundColor),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: accentColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                height: 24,
                alignment: Alignment.center,
                child: AnimatedOpacity(
                  opacity: _isListening ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 500),
                  child: Text(
                    "Listening for shakes...",
                    style: GoogleFonts.lato(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}