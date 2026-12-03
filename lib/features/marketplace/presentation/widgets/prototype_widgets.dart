import 'package:flutter/material.dart';

abstract final class PrototypeColors {
  static const background = Color(0xFFF2F6F7);
  static const card = Colors.white;
  static const ink = Color(0xFF0D1626);
  static const muted = Color(0xFF7A8799);
  static const line = Color(0xFFE2E8EE);
  static const cyan = Color(0xFF13C6E8);
  static const green = Color(0xFF2FE39A);
  static const soft = Color(0xFFE3F8F2);
  static const softBlue = Color(0xFFE2F6FB);
  static const gold = Color(0xFFF6B73C);
  static const coral = Color(0xFFFF5E52);
}

class PrototypePrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  const PrototypePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: PrototypeColors.ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: PrototypeColors.ink.withValues(alpha: .35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, size: 19),
            ],
          ],
        ),
      ),
    );
  }
}

class PrototypeTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  const PrototypeTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
      child: Row(
        children: [
          if (onBack != null)
            _RoundIconButton(
              icon: Icons.chevron_left_rounded,
              onPressed: onBack!,
            )
          else
            const SizedBox(width: 44),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: PrototypeColors.muted,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          trailing ?? const SizedBox(width: 44),
        ],
      ),
    );
  }
}

class PrototypeRoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const PrototypeRoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) =>
      _RoundIconButton(icon: icon, onPressed: onPressed);
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _RoundIconButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PrototypeColors.card,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: PrototypeColors.ink, size: 23),
        ),
      ),
    );
  }
}

class PrototypeSectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const PrototypeSectionTitle({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: PrototypeColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: PrototypeColors.muted,
              padding: EdgeInsets.zero,
            ),
            child: Text(action!),
          ),
      ],
    );
  }
}

class PrototypeScooterArt extends StatelessWidget {
  final double size;
  final bool bicycle;

  const PrototypeScooterArt({super.key, this.size = 94, this.bicycle = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: PrototypeColors.softBlue,
        borderRadius: BorderRadius.circular(size * .25),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: size * .2,
            left: size * .19,
            right: size * .19,
            child: Container(
              height: size * .11,
              decoration: BoxDecoration(
                color: PrototypeColors.ink.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          Icon(
            bicycle ? Icons.electric_bike_rounded : Icons.electric_scooter,
            size: size * .68,
            color: PrototypeColors.ink,
          ),
          Positioned(
            top: size * .12,
            right: size * .12,
            child: Icon(
              Icons.bolt_rounded,
              size: size * .2,
              color: PrototypeColors.green,
            ),
          ),
        ],
      ),
    );
  }
}

class PrototypeRating extends StatelessWidget {
  final String value;

  const PrototypeRating({super.key, this.value = '4,8'});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 17, color: PrototypeColors.gold),
        const SizedBox(width: 3),
        Text(
          value,
          style: const TextStyle(
            color: PrototypeColors.ink,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class PrototypeBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const PrototypeBadge({
    super.key,
    required this.label,
    this.icon = Icons.verified_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: PrototypeColors.soft,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF0B8A63)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF0B8A63),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
