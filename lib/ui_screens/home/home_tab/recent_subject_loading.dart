import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class RecentSubjectsLoading extends StatelessWidget {
  const RecentSubjectsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.9,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: Colors.white.withOpacity(0.25),
            highlightColor: Colors.white.withOpacity(0.6),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF9FA8F9),
                    Color(0xFF6EC7C2),
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.menu_book,
                  color: Colors.white.withOpacity(0.4),
                  size: 28,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
