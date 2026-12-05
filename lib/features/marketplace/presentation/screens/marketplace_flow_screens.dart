import 'package:ekrili/features/home/domain/entity/scooter/scooter.dart';
import 'package:ekrili/features/marketplace/domain/tarifs_demo.dart';
import 'package:ekrili/features/marketplace/presentation/widgets/prototype_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MarketplacePaths {
  static const listing = '/listing';
  static const booking = '/booking';
  static const bookingSent = '/booking-sent';
  static const owner = '/owner-dashboard';
  static const handover = '/handover';
  static const contract = '/rental-contract';
  static const active = '/rental-active';
  static const rentalReturn = '/rental-return';
  static const publish = '/publish-listing';
  static const admin = '/admin';
}

class ListingDetailScreen extends StatelessWidget {
  final Scooter scooter;

  const ListingDetailScreen({super.key, required this.scooter});

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Détail de l’annonce',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: 'Choisir un créneau',
        icon: Icons.arrow_forward_rounded,
        onPressed: () => context.push(MarketplacePaths.booking, extra: scooter),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 210,
            width: double.infinity,
            decoration: BoxDecoration(
              color: PrototypeColors.softBlue,
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFFE2F6FB), Color(0xFFE3F8F2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                const Center(child: PrototypeScooterArt(size: 168)),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '1 / 4',
                      style: TextStyle(
                        color: PrototypeColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            scooter.name,
            style: const TextStyle(
              color: PrototypeColors.ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            children: [
              Icon(
                Icons.electric_scooter,
                size: 17,
                color: PrototypeColors.muted,
              ),
              SizedBox(width: 6),
              Text(
                'Trottinette électrique · En Nekhilet',
                style: TextStyle(color: PrototypeColors.muted, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              _SpecCard(
                icon: Icons.route_rounded,
                value: '25 km',
                label: 'autonomie',
              ),
              SizedBox(width: 8),
              _SpecCard(
                icon: Icons.speed_rounded,
                value: '20 km/h',
                label: 'vitesse max.',
              ),
              SizedBox(width: 8),
              _SpecCard(
                icon: Icons.battery_5_bar_rounded,
                value: 'Batterie',
                label: 'vérifiée',
              ),
            ],
          ),
          const SizedBox(height: 18),
          _WhiteCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 23,
                  backgroundColor: PrototypeColors.soft,
                  child: Text(
                    'K',
                    style: TextStyle(
                      color: PrototypeColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Karim M.',
                        style: TextStyle(
                          color: PrototypeColors.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 6),
                      Wrap(
                        spacing: 5,
                        children: [
                          PrototypeBadge(label: 'Téléphone'),
                          PrototypeBadge(label: 'CIN'),
                        ],
                      ),
                    ],
                  ),
                ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    PrototypeRating(),
                    SizedBox(height: 4),
                    Text(
                      '12 locations',
                      style: TextStyle(
                        color: PrototypeColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              _PriceCard(label: 'Demi-journée', price: '${TarifsDemo.demiJournee} DT'),
              SizedBox(width: 8),
              _PriceCard(label: 'Journée', price: '${TarifsDemo.journee} DT'),
              SizedBox(width: 8),
              _PriceCard(
                label: 'Caution',
                price: '${TarifsDemo.caution} DT',
                muted: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _Notice(
            icon: Icons.lock_outline_rounded,
            text: 'Adresse exacte visible après acceptation de la demande.',
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class BookingSlotScreen extends StatefulWidget {
  final Scooter scooter;

  const BookingSlotScreen({super.key, required this.scooter});

  @override
  State<BookingSlotScreen> createState() => _BookingSlotScreenState();
}

class _BookingSlotScreenState extends State<BookingSlotScreen> {
  int _selectedDay = 1;
  String _selectedSlot = 'Journée';

  /// Les cinq prochains jours, à partir d'aujourd'hui (avant : « Lun 23 » à
  /// « Ven 27 » écrits en dur).
  final List<DateTime> _jours = List.generate(5, (index) {
    final maintenant = DateTime.now();
    return DateTime(maintenant.year, maintenant.month, maintenant.day + index);
  });

  int get _price => _selectedSlot == 'Journée'
      ? TarifsDemo.journee
      : TarifsDemo.demiJournee;

  static const _joursCourts = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
  static const _joursLongs = [
    'lundi',
    'mardi',
    'mercredi',
    'jeudi',
    'vendredi',
    'samedi',
    'dimanche',
  ];
  static const _mois = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];

  String _dateLongue(DateTime date) =>
      '${_joursLongs[date.weekday - 1]} ${date.day} ${_mois[date.month - 1]}';

  /// Récapitulatif + confirmation avant l'envoi (diagramme de séquence 2).
  Future<void> _confirmerEtEnvoyer() async {
    final total = _price + TarifsDemo.caution;
    final confirme = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Envoyer la demande ?',
          style: TextStyle(
            color: PrototypeColors.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          '${widget.scooter.name}\n'
          '${_dateLongue(_jours[_selectedDay])} · $_selectedSlot\n\n'
          'Location : $_price DT\n'
          'Caution : ${TarifsDemo.caution} DT, rendue au retour\n'
          'À remettre en espèces : $total DT',
          style: const TextStyle(color: PrototypeColors.ink, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Modifier',
              style: TextStyle(color: PrototypeColors.muted),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: PrototypeColors.ink,
            ),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (confirme == true && mounted) {
      context.push(MarketplacePaths.bookingSent, extra: widget.scooter);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Réserver',
      subtitle: '${widget.scooter.name} · Karim M.',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: 'Envoyer la demande',
        onPressed: _confirmerEtEnvoyer,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(_jours.length, (index) {
              final jour = _jours[index];
              final selected = _selectedDay == index;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index == 4 ? 0 : 7),
                  child: InkWell(
                    onTap: () => setState(() => _selectedDay = index),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 64,
                      decoration: BoxDecoration(
                        color: selected ? PrototypeColors.ink : Colors.white,
                        border: Border.all(
                          color: selected
                              ? PrototypeColors.ink
                              : PrototypeColors.line,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _joursCourts[jour.weekday - 1],
                            style: TextStyle(
                              color: selected
                                  ? Colors.white70
                                  : PrototypeColors.muted,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${jour.day}',
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : PrototypeColors.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 22),
          _SectionLabel('Créneau du ${_dateLongue(_jours[_selectedDay])}'),
          const SizedBox(height: 9),
          _SlotOption(
            title: 'Matin',
            time: '8 h – 13 h',
            price: '',
            icon: Icons.wb_sunny_outlined,
            disabled: true,
            selected: false,
            onTap: () {},
          ),
          const SizedBox(height: 8),
          _SlotOption(
            title: 'Après-midi',
            time: '13 h – 18 h',
            price: '${TarifsDemo.demiJournee} DT',
            icon: Icons.wb_twilight_rounded,
            selected: _selectedSlot == 'Après-midi',
            onTap: () => setState(() => _selectedSlot = 'Après-midi'),
          ),
          const SizedBox(height: 8),
          _SlotOption(
            title: 'Journée',
            time: '8 h – 18 h',
            price: '${TarifsDemo.journee} DT',
            icon: Icons.wb_sunny_rounded,
            selected: _selectedSlot == 'Journée',
            onTap: () => setState(() => _selectedSlot = 'Journée'),
          ),
          const SizedBox(height: 14),
          const _Notice(
            icon: Icons.keyboard_return_rounded,
            text: 'Retour au lieu de prise, avant 18 h.',
          ),
          const SizedBox(height: 14),
          _WhiteCard(
            child: Column(
              children: [
                _PriceLine(
                  label: 'Location · $_selectedSlot',
                  value: '$_price DT',
                ),
                const SizedBox(height: 10),
                const _PriceLine(
                  label: 'Caution · rendue au retour',
                  value: '${TarifsDemo.caution} DT',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 11),
                  child: Divider(height: 1, color: PrototypeColors.line),
                ),
                _PriceLine(
                  label: 'À remettre en espèces',
                  value: '${_price + TarifsDemo.caution} DT',
                  strong: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Rien n’est payé dans l’application : vous réglez Karim en main propre, à la remise.',
            style: TextStyle(
              color: PrototypeColors.muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class BookingSentScreen extends StatelessWidget {
  final Scooter scooter;

  const BookingSentScreen({super.key, required this.scooter});

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Demande envoyée',
      onBack: () => context.pop(),
      footer: Column(
        children: [
          PrototypePrimaryButton(
            label: 'Voir côté Karim',
            icon: Icons.arrow_forward_rounded,
            onPressed: () =>
                context.push(MarketplacePaths.owner, extra: scooter),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go('/home'),
            child: const Text(
              'Retour à l’exploration',
              style: TextStyle(color: PrototypeColors.muted),
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 42),
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: PrototypeColors.soft,
            ),
            child: const Icon(
              Icons.send_rounded,
              size: 40,
              color: Color(0xFF0B8A63),
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Demande envoyée à Karim',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: PrototypeColors.ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Vous recevrez une notification dès sa réponse. Karim répond en général en 20 min.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: PrototypeColors.muted,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 30),
          const _Timeline(),
        ],
      ),
    );
  }
}

class OwnerDashboardScreen extends StatelessWidget {
  final Scooter scooter;

  const OwnerDashboardScreen({super.key, required this.scooter});

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Espace propriétaire',
      trailing: PrototypeRoundIconButton(
        icon: Icons.admin_panel_settings_outlined,
        onPressed: () => context.push(MarketplacePaths.admin),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: PrototypeColors.line),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(child: _ModeChip(label: 'Client', selected: false)),
                Expanded(
                  child: _ModeChip(label: 'Propriétaire', selected: true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Bonsoir Karim',
                  style: TextStyle(
                    color: PrototypeColors.ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1D6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '1 nouvelle',
                  style: TextStyle(
                    color: Color(0xFFA86A07),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _WhiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0xFFFFE6E0),
                      child: Text(
                        'S',
                        style: TextStyle(
                          color: PrototypeColors.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Salma B.',
                            style: TextStyle(
                              color: PrototypeColors.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 6),
                          Wrap(
                            spacing: 5,
                            children: [
                              PrototypeBadge(label: 'Téléphone'),
                              PrototypeBadge(label: 'CIN'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    PrototypeRating(value: '4,9'),
                  ],
                ),
                const SizedBox(height: 14),
                _RequestLine(icon: Icons.electric_scooter, text: scooter.name),
                _RequestLine(
                  icon: Icons.wb_sunny_rounded,
                  text: 'Mar. 24 nov. · Journée · 8 h – 18 h',
                ),
                const _RequestLine(
                  icon: Icons.payments_outlined,
                  text:
                      '${TarifsDemo.journee} DT + ${TarifsDemo.caution} DT de caution, en espèces',
                ),
                const SizedBox(height: 8),
                const _Notice(
                  icon: Icons.info_outline,
                  text: 'En acceptant, Salma voit votre numéro et l’adresse de prise.',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => ScaffoldMessenger.of(context)
                            .showSnackBar(
                              const SnackBar(content: Text('Demande refusée.')),
                            ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: PrototypeColors.ink,
                          minimumSize: const Size.fromHeight(48),
                          side: const BorderSide(color: PrototypeColors.line),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Refuser'),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => context.push(
                          MarketplacePaths.handover,
                          extra: scooter,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: PrototypeColors.ink,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Accepter'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          PrototypeSectionTitle(
            title: 'Mes véhicules',
            action: '+ Ajouter',
            onAction: () =>
                context.push(MarketplacePaths.publish, extra: scooter),
          ),
          const SizedBox(height: 8),
          _VehicleListTile(name: scooter.name, reservedDays: const [1, 2, 4]),
          const SizedBox(height: 8),
          const _VehicleListTile(
            name: 'Vélo urbain',
            bicycle: true,
            reservedDays: [3],
          ),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 10,
            children: [
              _LegendItem(color: Color(0xFF0FA57A), label: 'réservé'),
              _LegendItem(color: PrototypeColors.gold, label: 'demande'),
              _LegendItem(color: PrototypeColors.line, label: 'libre'),
            ],
          ),
        ],
      ),
    );
  }
}

class VehicleHandoverScreen extends StatefulWidget {
  final Scooter scooter;

  const VehicleHandoverScreen({super.key, required this.scooter});

  @override
  State<VehicleHandoverScreen> createState() => _VehicleHandoverScreenState();
}

class _VehicleHandoverScreenState extends State<VehicleHandoverScreen> {
  bool _photoAdded = false;
  final List<bool> _checks = [true, true, true, true, true, false];

  bool get _complete => _photoAdded && _checks.every((checked) => checked);

  @override
  Widget build(BuildContext context) {
    final labels = [
      'Freins avant et arrière',
      'Éclairage et klaxon',
      'Batterie vérifiée',
      'CIN de Salma comparée à sa carte',
      'Casque proposé au client',
      'Espèces reçues : ${TarifsDemo.journee + TarifsDemo.caution} DT',
    ];

    return _RentalPage(
      title: 'État des lieux',
      subtitle: 'Remise · étape 1 sur 2',
      onBack: () => context.pop(),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_complete)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Il reste une photo et des points à valider',
                style: TextStyle(
                  color: PrototypeColors.coral,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          PrototypePrimaryButton(
            label: 'Continuer vers le contrat',
            onPressed: _complete
                ? () => context.push(
                    MarketplacePaths.contract,
                    extra: widget.scooter,
                  )
                : null,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _StepProgress(
            current: 1,
            total: 2,
            label: 'Remise · étape 1 sur 2',
          ),
          const SizedBox(height: 14),
          const _SectionLabel('Photos du véhicule'),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: _PhotoTile(label: 'Avant', time: '08:03'),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: _PhotoTile(label: 'Arrière', time: '08:03'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: _PhotoTile(label: 'Côté gauche', time: '08:04'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _photoAdded = !_photoAdded),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 128,
                    decoration: BoxDecoration(
                      color: _photoAdded ? PrototypeColors.soft : Colors.white,
                      border: Border.all(
                        color: PrototypeColors.cyan,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _photoAdded
                              ? Icons.check_circle_rounded
                              : Icons.add_a_photo_outlined,
                          color: PrototypeColors.cyan,
                          size: 26,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _photoAdded ? 'Photo ajoutée' : 'Ajouter une photo',
                          style: const TextStyle(
                            color: PrototypeColors.ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Text(
                          'Côté droit · démo',
                          style: TextStyle(
                            color: PrototypeColors.muted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const _SectionLabel('Check-list de sécurité'),
          const SizedBox(height: 8),
          _WhiteCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: List.generate(labels.length, (index) {
                return CheckboxListTile(
                  value: _checks[index],
                  onChanged: (value) =>
                      setState(() => _checks[index] = value ?? false),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: const Color(0xFF14B87A),
                  title: Text(
                    labels[index],
                    style: const TextStyle(
                      color: PrototypeColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          const _Notice(
            icon: Icons.info_outline,
            text:
                'Les photos sont des éléments de preuve pour les deux parties.',
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class RentalContractScreen extends StatefulWidget {
  final Scooter scooter;

  const RentalContractScreen({super.key, required this.scooter});

  @override
  State<RentalContractScreen> createState() => _RentalContractScreenState();
}

class _RentalContractScreenState extends State<RentalContractScreen> {
  final TextEditingController _codeController = TextEditingController();
  final List<Offset?> _signaturePoints = [];

  bool get _canSign =>
      _signaturePoints.length > 4 && _codeController.text.trim().length == 6;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Contrat de location',
      subtitle: 'Remise · étape 2 sur 2',
      onBack: () => context.pop(),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrototypePrimaryButton(
            label: 'Signer et envoyer par email',
            icon: Icons.draw_outlined,
            onPressed: _canSign
                ? () => context.push(
                    MarketplacePaths.active,
                    extra: widget.scooter,
                  )
                : null,
          ),
          const SizedBox(height: 7),
          const Text(
            'Le contrat signé sera envoyé aux deux parties.',
            style: TextStyle(color: PrototypeColors.muted, fontSize: 11),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WhiteCard(
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'CONTRAT DE LOCATION',
                        style: TextStyle(
                          color: PrototypeColors.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    Text(
                      'N° EK-${DateTime.now().year}-0412',
                      style: const TextStyle(
                        color: PrototypeColors.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const Divider(color: PrototypeColors.ink, thickness: 1.5),
                _ContractLine(
                  label: 'Propriétaire',
                  value: 'Karim M. · CIN ••••4521',
                ),
                _ContractLine(
                  label: 'Client',
                  value: 'Salma B. · CIN ••••6543',
                ),
                _ContractLine(label: 'Véhicule', value: widget.scooter.name),
                const _ContractLine(
                  label: 'Créneau',
                  value: 'Mar. 24/11 · 08:00 → 18:00',
                ),
                const _ContractLine(
                  label: 'Montant',
                  value:
                      '${TarifsDemo.journee} DT + caution ${TarifsDemo.caution} DT (espèces)',
                ),
                const _ContractLine(
                  label: 'État des lieux',
                  value: '4 photos · 6 points',
                  noBorder: true,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Le PDF sera disponible après signature.',
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                    label: const Text('Lire le contrat complet'),
                    style: TextButton.styleFrom(
                      foregroundColor: PrototypeColors.cyan,
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              const Expanded(child: _SectionLabel('Signature de Salma')),
              TextButton(
                onPressed: () => setState(_signaturePoints.clear),
                child: const Text(
                  'Effacer',
                  style: TextStyle(color: PrototypeColors.cyan),
                ),
              ),
            ],
          ),
          GestureDetector(
            onPanStart: (details) =>
                setState(() => _signaturePoints.add(details.localPosition)),
            onPanUpdate: (details) =>
                setState(() => _signaturePoints.add(details.localPosition)),
            onPanEnd: (_) => setState(() => _signaturePoints.add(null)),
            child: Container(
              height: 104,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: PrototypeColors.line),
                borderRadius: BorderRadius.circular(16),
              ),
              child: CustomPaint(
                painter: _SignaturePainter(_signaturePoints),
                child: const Center(
                  child: Text(
                    'Signer ici',
                    style: TextStyle(color: PrototypeColors.muted),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          const _SectionLabel('Code de signature reçu par SMS'),
          const SizedBox(height: 8),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            onChanged: (_) => setState(() {}),
            decoration: _fieldDecoration('Code à 6 chiffres'),
          ),
          const SizedBox(height: 4),
          const _Notice(
            icon: Icons.shield_outlined,
            text:
                'La signature et le code confirment l’accord des deux parties.',
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class RentalInProgressScreen extends StatelessWidget {
  final Scooter scooter;

  const RentalInProgressScreen({super.key, required this.scooter});

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Location en cours',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: 'J’ai rendu le véhicule',
        onPressed: () =>
            context.push(MarketplacePaths.rentalReturn, extra: scooter),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: PrototypeColors.ink,
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFF174061), PrototypeColors.ink],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: PrototypeColors.green.withValues(alpha: .15),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.circle,
                            color: PrototypeColors.green,
                            size: 9,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'Location en cours',
                            style: TextStyle(
                              color: PrototypeColors.green,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'EK-2026-0412',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: PrototypeColors.green.withValues(alpha: .75),
                      width: 8,
                    ),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '5 h 48',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'avant le retour',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  '${scooter.name} · à rendre avant 18:00',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _WhiteCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Container(
                  height: 105,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EFEA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.map_outlined,
                      size: 44,
                      color: PrototypeColors.cyan,
                    ),
                  ),
                ),
                const ListTile(
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: PrototypeColors.cyan,
                  ),
                  title: Text(
                    'Lieu de retour',
                    style: TextStyle(
                      color: PrototypeColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  subtitle: Text(
                    'Chez Karim · En Nekhilet, Ariana',
                    style: TextStyle(
                      color: PrototypeColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const _WhiteCard(
            child: Row(
              children: [
                Icon(Icons.mark_email_read_outlined, color: Color(0xFF0B8A63)),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Contrat envoyé par email',
                        style: TextStyle(
                          color: PrototypeColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'à Salma et à Karim · 08:09',
                        style: TextStyle(
                          color: PrototypeColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: PrototypeColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Appel de Karim…')),
                  ),
                  icon: const Icon(Icons.phone_outlined),
                  label: const Text('Appeler Karim'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Signaler un problème'),
                      content: const Text(
                        'Décrivez le problème rencontré pendant la location.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Fermer'),
                        ),
                      ],
                    ),
                  ),
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: const Text('Signaler'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class RentalReturnScreen extends StatefulWidget {
  final Scooter scooter;

  const RentalReturnScreen({super.key, required this.scooter});

  @override
  State<RentalReturnScreen> createState() => _RentalReturnScreenState();
}

class _RentalReturnScreenState extends State<RentalReturnScreen> {
  int _rating = 5;
  final Set<String> _selectedTags = {'Ponctuel', 'Véhicule propre'};
  static const tags = [
    'Ponctuel',
    'Véhicule propre',
    'Bon contact',
    'Conseils utiles',
  ];

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Retour et notation',
      subtitle: 'Mar. 24 nov. · 17:52',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: 'Envoyer ma note',
        onPressed: () => context.go('/home'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Remise ↔ retour'),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _ComparePhoto(
                  title: 'Avant',
                  firstTime: '08:03',
                  secondTime: '17:51',
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _ComparePhoto(
                  title: 'Côté gauche',
                  firstTime: '08:04',
                  secondTime: '17:51',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _WhiteCard(
            child: Row(
              children: [
                Icon(Icons.payments_outlined, color: PrototypeColors.ink),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Caution de ${TarifsDemo.caution} DT rendue',
                        style: TextStyle(
                          color: PrototypeColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Confirmé par Karim · 17:53',
                        style: TextStyle(
                          color: PrototypeColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.check_circle, color: Color(0xFF14B87A)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Comment s’est passée la location avec Karim ?',
            style: TextStyle(
              color: PrototypeColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: List.generate(5, (index) {
              final selected = index < _rating;
              return IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => _rating = index + 1),
                icon: Icon(
                  selected ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: selected ? PrototypeColors.gold : PrototypeColors.line,
                  size: 34,
                ),
              );
            }),
          ),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: tags.map((tag) {
              final selected = _selectedTags.contains(tag);
              return FilterChip(
                label: Text(tag),
                selected: selected,
                onSelected: (value) => setState(() {
                  if (value) {
                    _selectedTags.add(tag);
                  } else {
                    _selectedTags.remove(tag);
                  }
                }),
                selectedColor: PrototypeColors.soft,
                checkmarkColor: const Color(0xFF0B8A63),
                side: BorderSide(
                  color: selected ? PrototypeColors.soft : PrototypeColors.line,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            maxLines: 3,
            decoration: _fieldDecoration('Ajouter un commentaire (facultatif)'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Votre avis sera publié quand les deux parties auront envoyé leur note.',
            style: TextStyle(
              color: PrototypeColors.muted,
              fontSize: 11,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class PublishListingScreen extends StatefulWidget {
  final Scooter? scooter;

  const PublishListingScreen({super.key, this.scooter});

  @override
  State<PublishListingScreen> createState() => _PublishListingScreenState();
}

class _PublishListingScreenState extends State<PublishListingScreen> {
  late final TextEditingController _modelController;
  final Set<int> _selectedDays = {0, 1, 2, 3, 4};

  @override
  void initState() {
    super.initState();
    _modelController = TextEditingController(
      text: widget.scooter?.name ?? 'Segway-Ninebot E2',
    );
  }

  @override
  void dispose() {
    _modelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Nouvelle annonce',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: 'Publier l’annonce',
        onPressed: _modelController.text.trim().isNotEmpty
            ? () {
                if (widget.scooter == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Formulaire de publication prêt (parcours de démonstration).',
                      ),
                    ),
                  );
                  context.go('/home');
                  return;
                }
                context.go(MarketplacePaths.owner, extra: widget.scooter);
              }
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                flex: 3,
                child: _PhotoPlaceholder(
                  label: 'Couverture',
                  icon: Icons.electric_scooter,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(child: _PhotoPlaceholder(label: 'Ajouter')),
              const SizedBox(width: 8),
              const Expanded(child: _PhotoPlaceholder(label: 'Ajouter')),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: PrototypeColors.line),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: _ModeChip(label: 'Trottinette', selected: true),
                ),
                Expanded(
                  child: _ModeChip(label: 'Vélo électrique', selected: false),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _SectionLabel('Modèle'),
          const SizedBox(height: 6),
          TextField(
            controller: _modelController,
            onChanged: (_) => setState(() {}),
            decoration: _fieldDecoration('Nom du véhicule'),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: _LabeledValueField(
                  label: 'Demi-journée',
                  value: '${TarifsDemo.demiJournee}',
                  suffix: 'DT',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _LabeledValueField(
                  label: 'Journée',
                  value: '${TarifsDemo.journee}',
                  suffix: 'DT',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _LabeledValueField(
                  label: 'Caution',
                  value: '${TarifsDemo.caution}',
                  suffix: 'DT',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _SectionLabel('Lieu de prise et de retour'),
          const SizedBox(height: 7),
          const _WhiteCard(
            child: Row(
              children: [
                Icon(Icons.location_on_outlined, color: PrototypeColors.cyan),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'En Nekhilet, Ariana',
                        style: TextStyle(
                          color: PrototypeColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Adresse exacte partagée après acceptation',
                        style: TextStyle(
                          color: PrototypeColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.map_outlined, color: PrototypeColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _SectionLabel('Jours disponibles'),
          const SizedBox(height: 7),
          Row(
            children: List.generate(7, (index) {
              const labels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
              final selected = _selectedDays.contains(index);
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index == 6 ? 0 : 5),
                  child: InkWell(
                    onTap: () => setState(() {
                      if (selected) {
                        _selectedDays.remove(index);
                      } else {
                        _selectedDays.add(index);
                      }
                    }),
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: selected ? PrototypeColors.ink : Colors.white,
                        border: Border.all(
                          color: selected
                              ? PrototypeColors.ink
                              : PrototypeColors.line,
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Center(
                        child: Text(
                          labels[index],
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : PrototypeColors.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

class MarketplaceAdminScreen extends StatelessWidget {
  const MarketplaceAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Espace admin',
      onBack: () => context.pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: _KpiCard(value: '3', label: 'comptes à vérifier'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _KpiCard(value: '1', label: 'litige ouvert', hot: true),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _KpiCard(value: '27', label: 'locations cette semaine'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Litige · EK-2026-0398'),
          const SizedBox(height: 8),
          _WhiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rayure sur le garde-boue arrière',
                  style: TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Signalé par Mehdi T. · client : Ines K.',
                  style: TextStyle(color: PrototypeColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 13),
                const Row(
                  children: [
                    Expanded(
                      child: _EvidenceCard(label: 'REMISE', time: '09:12'),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: _EvidenceCard(label: 'RETOUR', time: '17:40'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Le dossier a été transmis pour examen.'),
                      ),
                    ),
                    icon: const Icon(Icons.balance_outlined),
                    label: const Text('Transmettre à l’huissier'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Comptes à vérifier'),
          const SizedBox(height: 8),
          const _AccountRow(
            initial: 'Y',
            name: 'Youssef A.',
            cin: 'CIN 1•••••87',
          ),
          const SizedBox(height: 8),
          const _AccountRow(
            initial: 'N',
            name: 'Nadia H.',
            cin: 'CIN 0•••••12',
          ),
        ],
      ),
    );
  }
}

class _RentalPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onBack;
  final Widget? trailing;

  const _RentalPage({
    required this.title,
    required this.child,
    this.subtitle,
    this.footer,
    this.onBack,
    this.trailing,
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
              trailing: trailing,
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
  const _Timeline();

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Demande envoyée', 'À l’instant', true, true),
      ('Acceptation par Karim', 'En attente…', false, true),
      ('Remise et état des lieux', 'Mar. 24 nov. · 8 h', false, false),
      ('Signature du contrat', 'Code SMS + signature', false, false),
      ('Retour et notation', 'Avant 18 h, au même endroit', false, false),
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
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 15,
                            )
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

class _VehicleListTile extends StatelessWidget {
  final String name;
  final bool bicycle;
  final List<int> reservedDays;

  const _VehicleListTile({
    required this.name,
    this.bicycle = false,
    required this.reservedDays,
  });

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
          PrototypeScooterArt(size: 54, bicycle: bicycle),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const Text(
                  'Cette semaine',
                  style: TextStyle(color: PrototypeColors.muted, fontSize: 10),
                ),
                const SizedBox(height: 6),
                Row(
                  children: List.generate(7, (index) {
                    final reserved = reservedDays.contains(index);
                    return Expanded(
                      child: Container(
                        height: 6,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: reserved
                              ? const Color(0xFF0FA57A)
                              : PrototypeColors.line,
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

class _PhotoTile extends StatelessWidget {
  final String label;
  final String time;

  const _PhotoTile({required this.label, required this.time});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 128,
      decoration: BoxDecoration(
        color: PrototypeColors.softBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          const Center(child: PrototypeScooterArt(size: 80)),
          Positioned(
            left: 7,
            top: 7,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: PrototypeColors.ink.withValues(alpha: .75),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                time,
                style: const TextStyle(color: Colors.white, fontSize: 9),
              ),
            ),
          ),
          Positioned(
            left: 9,
            bottom: 8,
            child: Text(
              label,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Positioned(
            right: 8,
            top: 8,
            child: Icon(Icons.check_circle, color: Color(0xFF14B87A), size: 18),
          ),
        ],
      ),
    );
  }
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

class _PhotoPlaceholder extends StatelessWidget {
  final String label;
  final IconData icon;

  const _PhotoPlaceholder({
    required this.label,
    this.icon = Icons.add_photo_alternate_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final isCover = label == 'Couverture';
    return Container(
      height: 92,
      decoration: BoxDecoration(
        color: isCover ? PrototypeColors.softBlue : Colors.white,
        border: isCover
            ? null
            : Border.all(color: PrototypeColors.line, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isCover ? icon : Icons.add_photo_alternate_outlined,
            size: isCover ? 32 : 21,
            color: isCover ? PrototypeColors.ink : PrototypeColors.muted,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: PrototypeColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledValueField extends StatelessWidget {
  final String label;
  final String value;
  final String suffix;

  const _LabeledValueField({
    required this.label,
    required this.value,
    required this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: PrototypeColors.muted,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: PrototypeColors.line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                suffix,
                style: const TextStyle(
                  color: PrototypeColors.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String value;
  final String label;
  final bool hot;

  const _KpiCard({required this.value, required this.label, this.hot = false});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 88),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: hot ? const Color(0xFFFFF1EF) : Colors.white,
      border: Border.all(
        color: hot ? const Color(0xFFFFD4CF) : PrototypeColors.line,
      ),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            color: hot ? PrototypeColors.coral : PrototypeColors.ink,
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: PrototypeColors.muted,
            fontSize: 10,
            height: 1.2,
          ),
        ),
      ],
    ),
  );
}

class _EvidenceCard extends StatelessWidget {
  final String label;
  final String time;

  const _EvidenceCard({required this.label, required this.time});

  @override
  Widget build(BuildContext context) => Container(
    height: 102,
    decoration: BoxDecoration(
      color: PrototypeColors.softBlue,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Stack(
      children: [
        const Center(child: PrototypeScooterArt(size: 72)),
        Positioned(
          left: 5,
          top: 5,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: PrototypeColors.ink.withValues(alpha: .72),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              '$label · $time',
              style: const TextStyle(color: Colors.white, fontSize: 8),
            ),
          ),
        ),
      ],
    ),
  );
}

class _AccountRow extends StatelessWidget {
  final String initial;
  final String name;
  final String cin;

  const _AccountRow({
    required this.initial,
    required this.name,
    required this.cin,
  });

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: PrototypeColors.softBlue,
            child: Text(
              initial,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$cin · téléphone vérifié',
                  style: const TextStyle(
                    color: PrototypeColors.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.close, color: PrototypeColors.coral),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.check, color: Color(0xFF0B8A63)),
          ),
        ],
      ),
    );
  }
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
