import 'package:flutter/material.dart';

class AuroraBackground extends StatefulWidget {
  final Widget child;

  const AuroraBackground({super.key, required this.child});

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: [
            // Base background
            Container(color: const Color(0xFF0D1B2A)),
            
            // Moving blob 1 (Blue) with shadow blur instead of BackdropFilter
            Positioned(
              left: MediaQuery.of(context).size.width * 0.5 * (1 + 0.5 * _controller.value) - 150,
              top: MediaQuery.of(context).size.height * 0.2 * (1 - _controller.value) - 150,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E3A8A).withOpacity(0.6),
                      blurRadius: 150,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
            
            // Moving blob 2 (Teal)
            Positioned(
              right: MediaQuery.of(context).size.width * 0.3 * (1 - _controller.value) - 150,
              bottom: MediaQuery.of(context).size.height * 0.4 * _controller.value - 150,
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF415A77).withOpacity(0.5),
                      blurRadius: 180,
                      spreadRadius: 60,
                    ),
                  ],
                ),
              ),
            ),
            
            // Foreground content
            widget.child,
          ],
        );
      },
    );
  }
}
