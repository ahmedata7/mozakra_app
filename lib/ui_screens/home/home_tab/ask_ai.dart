import 'package:flutter/material.dart';

class AskAIWidget extends StatelessWidget {
  const AskAIWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      width: double.infinity,
      child: Stack(
        children: [
          // Background container
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF3C1D9), // pink background
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // Purple curved shape
          Positioned(
            left: -20,
            top: -15,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFFCEC9EB),
                borderRadius: BorderRadius.only(bottomRight:Radius.circular(120) ),
              ),
            ),
          ),

          // Ask AI button
          Positioned(
            right: 12,
            top: 73,
            child: Container(

              padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF5B4BB7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Ask AI",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
