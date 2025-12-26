import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SubjectsLoading extends StatelessWidget {
  const SubjectsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.white.withOpacity(0.25),
          highlightColor: Colors.white.withOpacity(0.6),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFC5C9F6),
                  Color(0xFFE0E1F8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
