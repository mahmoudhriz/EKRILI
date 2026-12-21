// Choix du jour et du créneau, envoi de la demande (séquence 2).
part of '../marketplace_flow_screens.dart';

class BookingSlotScreen extends StatefulWidget {
  final Vehicule vehicule;

  const BookingSlotScreen({super.key, required this.vehicule});

  @override
  State<BookingSlotScreen> createState() => _BookingSlotScreenState();
}

class _BookingSlotScreenState extends State<BookingSlotScreen> {
  /// Les sept prochains jours, à partir d'aujourd'hui.
  final List<DateTime> _jours = List.generate(7, (index) {
    final maintenant = DateTime.now();
    return DateTime(maintenant.year, maintenant.month, maintenant.day + index);
  });

  int _jour = 1;
  Creneau? _creneau;
  bool _envoiEnCours = false;

  Vehicule get _vehicule => widget.vehicule;

  @override
  void initState() {
    super.initState();
    _jour = _jours.indexWhere(
      (jour) =>
          jour.isAfter(_jours.first) && _premierCreneauLibre(jour) != null,
    );
    if (_jour < 0) _jour = 0;
    _creneau = _premierCreneauLibre(_jours[_jour]);
  }

  /// La journée d'abord, sinon une demi-journée encore libre.
  Creneau? _premierCreneauLibre(DateTime jour) {
    for (final creneau in const [
      Creneau.journee,
      Creneau.apresMidi,
      Creneau.matin,
    ]) {
      if (_store.creneauLibre(_vehicule, jour, creneau)) return creneau;
    }
    return null;
  }

  void _choisirJour(int index) {
    setState(() {
      _jour = index;
      final actuel = _creneau;
      if (actuel == null ||
          !_store.creneauLibre(_vehicule, _jours[index], actuel)) {
        _creneau = _premierCreneauLibre(_jours[index]);
      }
    });
  }

  Future<void> _confirmerEtEnvoyer() async {
    final creneau = _creneau;
    if (creneau == null) return;
    final prix = _vehicule.prixPour(creneau);
    final jour = _jours[_jour];
    final ok = await _confirmer(
      context,
      titre: 'Envoyer la demande ?',
      texte:
          '${_vehicule.nom}\n'
          '${dateLongue(jour)} · ${creneau.libelle} (${creneau.horaire})\n\n'
          'Location : $prix DT\n'
          'Caution : ${_vehicule.caution} DT, rendue au retour\n'
          'À remettre en espèces : ${prix + _vehicule.caution} DT',
      action: 'Confirmer',
      annuler: 'Modifier',
    );
    if (!ok || !mounted) return;
    setState(() => _envoiEnCours = true);
    try {
      final client = clientConnecte();
      final reservation = await _store.demanderReservationEnLigne(
        vehicule: _vehicule,
        jour: jour,
        creneau: creneau,
        clientNom: client.nom,
        clientTelephone: client.telephone,
      );
      if (mounted) {
        context.pushReplacement(
          MarketplacePaths.bookingSent,
          extra: reservation,
        );
      }
    } catch (erreur) {
      if (mounted) {
        _afficherErreur(context, erreur);
        setState(() {
          _envoiEnCours = false;
          _creneau = _premierCreneauLibre(jour);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final jour = _jours[_jour];
    final creneau = _creneau;
    final prix = creneau == null ? 0 : _vehicule.prixPour(creneau);

    return _RentalPage(
      title: 'Réserver',
      subtitle: '${_vehicule.nom} · ${_vehicule.loueur.nom}',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: _envoiEnCours ? 'Envoi…' : 'Envoyer la demande',
        onPressed: creneau == null || _envoiEnCours
            ? null
            : _confirmerEtEnvoyer,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _jours.length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final date = _jours[index];
                final selected = _jour == index;
                final ouvert = _vehicule.disponibleLe(date);
                return InkWell(
                  onTap: ouvert ? () => _choisirJour(index) : null,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 58,
                    decoration: BoxDecoration(
                      color: selected
                          ? PrototypeColors.ink
                          : ouvert
                          ? Colors.white
                          : PrototypeColors.background,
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
                          index == 0
                              ? 'Auj.'
                              : _joursCourts[date.weekday - 1],
                          style: TextStyle(
                            color: selected
                                ? Colors.white70
                                : PrototypeColors.muted,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ouvert ? '${date.day}' : 'Fermé',
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : ouvert
                                ? PrototypeColors.ink
                                : PrototypeColors.muted,
                            fontSize: ouvert ? 17 : 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 22),
          _SectionLabel('Créneau du ${dateLongue(jour)}'),
          const SizedBox(height: 9),
          for (final option in Creneau.values) ...[
            Builder(
              builder: (context) {
                final libre = _store.creneauLibre(_vehicule, jour, option);
                return _SlotOption(
                  title: option.libelle,
                  time: libre
                      ? option.horaire
                      : _store.creneauCommence(jour, option)
                      ? '${option.horaire} · déjà commencé'
                      : '${option.horaire} · réservé',
                  price: libre ? '${_vehicule.prixPour(option)} DT' : '',
                  icon: switch (option) {
                    Creneau.matin => Icons.wb_sunny_outlined,
                    Creneau.apresMidi => Icons.wb_twilight_rounded,
                    Creneau.journee => Icons.wb_sunny_rounded,
                  },
                  disabled: !libre,
                  selected: creneau == option,
                  onTap: libre
                      ? () => setState(() => _creneau = option)
                      : () {},
                );
              },
            ),
            const SizedBox(height: 8),
          ],
          if (creneau == null)
            const _Notice(
              icon: Icons.event_busy_outlined,
              text: 'Plus aucun créneau libre ce jour-là : choisissez un autre jour.',
            )
          else
            const _Notice(
              icon: Icons.keyboard_return_rounded,
              text: 'Retour au lieu de prise, avant la fin du créneau.',
            ),
          const SizedBox(height: 14),
          if (creneau != null)
            _WhiteCard(
              child: Column(
                children: [
                  _PriceLine(
                    label: 'Location · ${creneau.libelle}',
                    value: '$prix DT',
                  ),
                  const SizedBox(height: 10),
                  _PriceLine(
                    label: 'Caution · rendue au retour',
                    value: '${_vehicule.caution} DT',
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 11),
                    child: Divider(height: 1, color: PrototypeColors.line),
                  ),
                  _PriceLine(
                    label: 'À remettre en espèces',
                    value: '${prix + _vehicule.caution} DT',
                    strong: true,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Text(
            'Rien n’est payé dans l’application : vous réglez ${_vehicule.loueur.nom} en main propre, à la remise.',
            style: const TextStyle(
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
