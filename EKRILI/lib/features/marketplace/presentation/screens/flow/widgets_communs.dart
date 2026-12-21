// Composants partagés par les écrans du parcours de location.
part of '../marketplace_flow_screens.dart';

class _RentalPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onBack;

  const _RentalPage({
    required this.title,
    required this.child,
    this.subtitle,
    this.footer,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PrototypeColors.background,
      body: SafeArea(
        child: Column(
          children: [
            PrototypeTopBar(
              title: title,
              subtitle: subtitle,
              onBack: onBack,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: child,
              ),
            ),
            if (footer != null)
              Container(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                decoration: const BoxDecoration(
                  color: PrototypeColors.background,
                  border: Border(top: BorderSide(color: PrototypeColors.line)),
                ),
                child: footer!,
              ),
          ],
        ),
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _WhiteCard({
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: PrototypeColors.card,
        border: Border.all(color: PrototypeColors.line.withValues(alpha: .8)),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0D1626),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Notice({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PrototypeColors.softBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: PrototypeColors.cyan),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _SpecCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PrototypeColors.line),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: PrototypeColors.cyan),
            const SizedBox(height: 5),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: PrototypeColors.muted, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final String label;
  final String price;
  final bool muted;

  const _PriceCard({
    required this.label,
    required this.price,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
        decoration: BoxDecoration(
          color: muted ? const Color(0xFFFFF8E8) : Colors.white,
          border: Border.all(
            color: muted ? const Color(0xFFF6E5C5) : PrototypeColors.line,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: PrototypeColors.muted, fontSize: 9),
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: PrototypeColors.ink,
      fontSize: 14,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _SlotOption extends StatelessWidget {
  final String title;
  final String time;
  final String price;
  final IconData icon;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  const _SlotOption({
    required this.title,
    required this.time,
    required this.price,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? .5 : 1,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: selected ? PrototypeColors.soft : Colors.white,
            border: Border.all(
              color: selected ? PrototypeColors.green : PrototypeColors.line,
              width: selected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(icon, color: PrototypeColors.cyan, size: 23),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: PrototypeColors.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      disabled ? 'Déjà réservé' : time,
                      style: const TextStyle(
                        color: PrototypeColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (!disabled)
                Text(
                  price,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              if (!disabled) ...[
                const SizedBox(width: 10),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected
                      ? const Color(0xFF14B87A)
                      : PrototypeColors.line,
                  size: 20,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;

  const _PriceLine({
    required this.label,
    required this.value,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: PrototypeColors.ink,
      fontSize: strong ? 14 : 12,
      fontWeight: strong ? FontWeight.w800 : FontWeight.w500,
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  final Reservation reservation;

  const _Timeline({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final s = r.statut;
    final refusee = s == StatutReservation.refusee;
    final annulee = s == StatutReservation.annulee;
    final accepteeOuPlus = s == StatutReservation.acceptee ||
        s == StatutReservation.enCours ||
        s == StatutReservation.terminee;
    final loueur = r.vehicule.loueur.nom;
    // (titre, détail, fait, en cours)
    final items = <(String, String, bool, bool)>[
      ('Demande envoyée', 'Le ${dateLongue(r.creeLe)} à ${_heure(r.creeLe)}', true, false),
      (
        refusee ? 'Refusée par $loueur' : 'Acceptation par $loueur',
        refusee
            ? (r.motifRefus ?? '')
            : annulee
            ? 'Annulée par le client'
            : accepteeOuPlus
            ? 'Adresse partagée'
            : 'En attente…',
        accepteeOuPlus,
        s == StatutReservation.enAttente,
      ),
      (
        'Remise et état des lieux',
        '${dateLongue(r.jour)} · ${r.creneau.heureDebut} h',
        r.remise != null,
        s == StatutReservation.acceptee && r.remise == null,
      ),
      (
        'Signature du contrat',
        r.contrat == null ? 'Code SMS + signature' : 'Envoyé par email aux deux parties',
        r.contrat != null,
        s == StatutReservation.acceptee && r.remise != null,
      ),
      (
        'Retour et notation',
        r.note == null ? 'Avant ${r.creneau.heureFin} h, au même endroit' : 'Note : ${r.note}/5',
        s == StatutReservation.terminee,
        s == StatutReservation.enCours,
      ),
    ];

    return Column(
      children: List.generate(items.length, (index) {
        final item = items[index];
        return Padding(
          padding: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 25,
                child: Column(
                  children: [
                    Container(
                      width: 23,
                      height: 23,
                      decoration: BoxDecoration(
                        color: item.$3 ? const Color(0xFF14B87A) : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: item.$3
                              ? const Color(0xFF14B87A)
                              : item.$4
                              ? PrototypeColors.cyan
                              : PrototypeColors.line,
                          width: 2,
                        ),
                      ),
                      child: item.$3
                          ? const Icon(Icons.check, color: Colors.white, size: 15)
                          : item.$4
                          ? const Icon(
                              Icons.circle,
                              color: PrototypeColors.cyan,
                              size: 9,
                            )
                          : null,
                    ),
                    if (index < items.length - 1)
                      Container(
                        width: 2,
                        height: 33,
                        color: item.$3
                            ? const Color(0xFF14B87A)
                            : PrototypeColors.line,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$1,
                        style: TextStyle(
                          color: item.$3 || item.$4
                              ? PrototypeColors.ink
                              : PrototypeColors.muted,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.$2,
                        style: const TextStyle(
                          color: PrototypeColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _VehicleListTile extends StatelessWidget {
  final Vehicule vehicule;

  /// Jour (0 = aujourd'hui … 6) → statut de la réservation ce jour-là.
  final Map<int, StatutReservation> occupation;

  const _VehicleListTile({required this.vehicule, required this.occupation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: PrototypeColors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          PrototypeScooterArt(
            size: 54,
            bicycle: vehicule.type == TypeVehicule.velo,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicule.nom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${vehicule.loueur.nom} · 7 prochains jours',
                  style: const TextStyle(
                    color: PrototypeColors.muted,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: List.generate(7, (index) {
                    final statut = occupation[index];
                    final couleur = statut == null
                        ? PrototypeColors.line
                        : statut == StatutReservation.enAttente
                        ? PrototypeColors.gold
                        : const Color(0xFF0FA57A);
                    return Expanded(
                      child: Container(
                        height: 6,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: couleur,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const PrototypeBadge(
            label: 'Publiée',
            icon: Icons.check_circle_outline,
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;

  const _ModeChip({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 39,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? PrototypeColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : PrototypeColors.muted,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _RequestLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RequestLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, color: PrototypeColors.muted, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: PrototypeColors.ink, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(color: PrototypeColors.muted, fontSize: 10),
      ),
    ],
  );
}

class _ContractLine extends StatelessWidget {
  final String label;
  final String value;
  final bool noBorder;

  const _ContractLine({
    required this.label,
    required this.value,
    this.noBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: noBorder
            ? null
            : const Border(
                bottom: BorderSide(
                  color: PrototypeColors.line,
                  style: BorderStyle.solid,
                ),
              ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: PrototypeColors.muted,
                fontSize: 11,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  const _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = PrototypeColors.ink
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var index = 0; index < points.length - 1; index++) {
      final start = points[index];
      final end = points[index + 1];
      if (start != null && end != null) {
        canvas.drawLine(start, end, paint);
      }
    }
    final baseline = Paint()
      ..color = PrototypeColors.line
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(12, size.height - 14),
      Offset(size.width - 12, size.height - 14),
      baseline,
    );
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) =>
      oldDelegate.points != points;
}

class _StepProgress extends StatelessWidget {
  final int current;
  final int total;
  final String label;

  const _StepProgress({
    required this.current,
    required this.total,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(
          total,
          (index) => Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index == total - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: index < current
                    ? PrototypeColors.green
                    : PrototypeColors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(color: PrototypeColors.muted, fontSize: 11),
        ),
      ],
    );
  }
}

class _ComparePhoto extends StatelessWidget {
  final String title;
  final String firstTime;
  final String secondTime;

  const _ComparePhoto({
    required this.title,
    required this.firstTime,
    required this.secondTime,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _MiniEvidence(time: firstTime)),
            const SizedBox(width: 4),
            Expanded(child: _MiniEvidence(time: secondTime)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            color: PrototypeColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MiniEvidence extends StatelessWidget {
  final String time;

  const _MiniEvidence({required this.time});

  @override
  Widget build(BuildContext context) => Container(
    height: 78,
    decoration: BoxDecoration(
      color: PrototypeColors.softBlue,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Stack(
      children: [
        const Center(child: PrototypeScooterArt(size: 50)),
        Positioned(
          left: 4,
          top: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: PrototypeColors.ink.withValues(alpha: .7),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              time,
              style: const TextStyle(color: Colors.white, fontSize: 8),
            ),
          ),
        ),
      ],
    ),
  );
}

InputDecoration _fieldDecoration(String hint) => InputDecoration(
  hintText: hint,
  counterText: '',
  filled: true,
  fillColor: Colors.white,
  hintStyle: const TextStyle(color: PrototypeColors.muted, fontSize: 13),
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: PrototypeColors.line),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: PrototypeColors.cyan, width: 1.5),
  ),
);
