// lib/widgets/particle_background.dart
import 'package:flutter/material.dart';
import 'dart:math';

class Particle {
  double x;
  double y;
  double size;
  double speed;
  Color color;
  double opacity;

  Particle(this.x, this.y, this.size, this.speed, this.color, this.opacity);
}

class ParticleBackground extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Color particleColor;

  const ParticleBackground({
    super.key,
    required this.child,
    required this.baseColor,
    required this.particleColor,
  });

  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground> with TickerProviderStateMixin {
  late AnimationController _controller;
  List<Particle> particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10), // Controls particle movement speed
    )..repeat(); // Loop animation

    _controller.addListener(() {
      _updateParticles();
      if (mounted) {
        setState(() {});
      }
    });

    _initializeParticles();
  }

  void _initializeParticles() {
    particles = List.generate(
      50, // Number of particles
      (index) => Particle(
        _random.nextDouble() * 1.0, // x position (0 to 1 as fraction of width)
        _random.nextDouble() * 1.0, // y position (0 to 1 as fraction of height)
        _random.nextDouble() * 3 + 1, // size (1 to 4)
        _random.nextDouble() * 0.005 + 0.001, // speed (slow, medium)
        widget.particleColor,
        _random.nextDouble() * 0.6 + 0.2, // opacity (0.2 to 0.8)
      ),
    );
  }

  void _updateParticles() {
    for (var particle in particles) {
      particle.y -= particle.speed; // Move particles upwards
      if (particle.y < -0.1) {
        // If particle moves off screen, reset it to bottom
        particle.y = 1.1;
        particle.x = _random.nextDouble();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: widget.baseColor,
      child: Stack(
        children: [
          CustomPaint(
            painter: ParticlePainter(particles),
            child: const SizedBox.expand(),
          ),
          widget.child, // Render child content on top
        ],
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;

  ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final paint = Paint()
       ..color = particle.color.withOpacity(particle.opacity)
       ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(particle.x * size.width, particle.y * size.height),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true; // Always repaint to show particle movement
  }
}