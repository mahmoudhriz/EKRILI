import 'package:ekrili/features/marketplace/presentation/widgets/prototype_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PrototypeColors.ink,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: PrototypeColors.cyan.withValues(alpha: .18),
                    blurRadius: 100,
                    spreadRadius: 30,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              PrototypeColors.cyan,
                              PrototypeColors.green,
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.electric_scooter_rounded,
                          color: PrototypeColors.ink,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Text(
                        'EKRILI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 250,
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(34),
                      gradient: LinearGradient(
                        colors: [
                          PrototypeColors.cyan.withValues(alpha: .15),
                          PrototypeColors.green.withValues(alpha: .08),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          left: 23,
                          bottom: 32,
                          child: Icon(
                            Icons.electric_bike_rounded,
                            color: Colors.white70,
                            size: 100,
                          ),
                        ),
                        Positioned(
                          right: 20,
                          top: 24,
                          child: Icon(
                            Icons.location_on_rounded,
                            color: PrototypeColors.green,
                            size: 37,
                          ),
                        ),
                        Positioned(
                          right: 27,
                          bottom: 24,
                          child: Icon(
                            Icons.electric_scooter_rounded,
                            color: PrototypeColors.cyan,
                            size: 132,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'L’envie de louer.\nLa liberté de partager.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 29,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'La mobilité électrique, simplement et près de chez vous.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFB9C7D6),
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                  const Spacer(),
                  const Row(
                    children: [
                      Expanded(
                        child: _WelcomeTrustItem(
                          icon: Icons.verified_user_outlined,
                          title: 'Profils vérifiés',
                          subtitle: 'SMS + CIN',
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _WelcomeTrustItem(
                          icon: Icons.draw_outlined,
                          title: 'Contrat signé',
                          subtitle: 'dans l’application',
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _WelcomeTrustItem(
                          icon: Icons.photo_camera_outlined,
                          title: 'État des lieux',
                          subtitle: 'remise et retour',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 56,
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.go('/auth'),
                      style: FilledButton.styleFrom(
                        backgroundColor: PrototypeColors.cyan,
                        foregroundColor: PrototypeColors.ink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Commencer',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/auth'),
                    child: const Text(
                      'J’ai déjà un compte',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeTrustItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _WelcomeTrustItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: 83,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .07),
      border: Border.all(color: Colors.white.withValues(alpha: .11)),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: PrototypeColors.green),
        const SizedBox(height: 5),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF8FA3B8), fontSize: 8),
        ),
      ],
    ),
  );
}
