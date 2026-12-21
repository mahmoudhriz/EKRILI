// Contrat, code SMS et signature (séquence 4).
part of '../marketplace_flow_screens.dart';

class RentalContractScreen extends StatefulWidget {
  final Reservation reservation;

  const RentalContractScreen({super.key, required this.reservation});

  @override
  State<RentalContractScreen> createState() => _RentalContractScreenState();
}

class _RentalContractScreenState extends State<RentalContractScreen> {
  final TextEditingController _codeController = TextEditingController();
  final List<Offset?> _signaturePoints = [];
  String? _erreurCode;

  bool get _canSign =>
      _signaturePoints.whereType<Offset>().length > 4 &&
      _codeController.text.trim().length == 6;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String _texteContrat(Reservation r) => texteContrat(r);

  Future<void> _signer() async {
    final r = widget.reservation;
    if (_codeController.text.trim() != DonneesDemo.codeSms) {
      setState(() => _erreurCode = 'Code incorrect. Vérifiez le SMS reçu.');
      return;
    }
    try {
      final contrat = await _store.signerContratEnLigne(r.id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: Colors.white,
          icon: const Icon(
            Icons.verified_outlined,
            color: Color(0xFF0B8A63),
            size: 36,
          ),
          title: Text('Contrat ${contrat.numero} signé'),
          content: const Text(
            'Le contrat est enregistré avec la réservation. Vous le '
            'retrouvez dans « Mes réservations ».',
            style: TextStyle(height: 1.45),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: FilledButton.styleFrom(
                backgroundColor: PrototypeColors.ink,
              ),
              child: const Text('Démarrer la location'),
            ),
          ],
        ),
      );
      if (mounted) {
        context.pushReplacement(MarketplacePaths.active, extra: r);
      }
    } catch (erreur) {
      if (mounted) _afficherErreur(context, erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reservation;
    return _RentalPage(
      title: 'Contrat de location',
      subtitle: 'Remise · étape 2 sur 2',
      onBack: () => context.pop(),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrototypePrimaryButton(
            label: 'Signer le contrat',
            icon: Icons.draw_outlined,
            onPressed: _canSign ? _signer : null,
          ),
          const SizedBox(height: 7),
          const Text(
            'Le contrat signé reste consultable par les deux parties.',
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
                      'N° ${r.numero}',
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
                  value: r.vehicule.loueur.nom,
                ),
                _ContractLine(label: 'Client', value: r.clientNom),
                _ContractLine(label: 'Véhicule', value: r.vehicule.nom),
                _ContractLine(
                  label: 'Créneau',
                  value: '${dateLongue(r.jour)} · ${r.creneau.horaire}',
                ),
                _ContractLine(
                  label: 'Montant',
                  value: '${r.prix} DT + caution ${r.caution} DT (espèces)',
                ),
                _ContractLine(
                  label: 'État des lieux',
                  value: '${r.remise?.photos ?? 0} faces · 6 points',
                  noBorder: true,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text('Contrat complet'),
                        content: SingleChildScrollView(
                          child: Text(
                            _texteContrat(r),
                            style: const TextStyle(height: 1.45),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('J’ai lu'),
                          ),
                        ],
                      ),
                    ),
                    icon: const Icon(Icons.description_outlined, size: 17),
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
              Expanded(child: _SectionLabel('Signature de ${r.clientNom}')),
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
                child: Center(
                  child: _signaturePoints.isEmpty
                      ? const Text(
                          'Signer ici',
                          style: TextStyle(color: PrototypeColors.muted),
                        )
                      : const SizedBox.shrink(),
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
            onChanged: (_) => setState(() => _erreurCode = null),
            decoration: _fieldDecoration('Code à 6 chiffres').copyWith(
              errorText: _erreurCode,
              helperText: 'Mode démo : le code est ${DonneesDemo.codeSms}.',
            ),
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

/// Texte complet du contrat (écran de signature et consultation après).
String texteContrat(Reservation r) =>
    'Contrat n° ${r.numero}\n\n'
    'Entre ${r.vehicule.loueur.nom} (${r.vehicule.loueur.type.libelle.toLowerCase()}), '
    'propriétaire, et ${r.clientNom}, locataire.\n\n'
    '1. Objet : location de « ${r.vehicule.nom} » '
    '(${r.vehicule.type.libelle.toLowerCase()}).\n'
    '2. Durée : ${dateLongue(r.jour)}, ${r.creneau.horaire}. Retour au '
    '${r.vehicule.adresseExacte}.\n'
    '3. Prix : ${r.prix} DT, payés en espèces à la remise.\n'
    '4. Caution : ${r.caution} DT en espèces, rendue au retour si l’état '
    'des lieux est identique.\n'
    '5. État des lieux : ${r.remise?.photos ?? 0} faces et 6 points '
    'vérifiés, joints au contrat.\n'
    '6. Le locataire roule casqué, respecte le code de la route et signale '
    'tout incident dans l’application.\n\n'
    'Le contrat signé est enregistré avec la réservation et reste '
    'consultable par les deux parties dans « Mes réservations ».';

/// Affiche le contrat d'une réservation : avant signature (projet) ou
/// signé (date et heure de signature).
Future<void> afficherContrat(BuildContext context, Reservation r) {
  final signe = r.contrat;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.white,
      icon: Icon(
        signe == null ? Icons.description_outlined : Icons.verified_outlined,
        color: signe == null ? PrototypeColors.muted : const Color(0xFF0B8A63),
      ),
      title: Text(
        signe == null
            ? 'Projet de contrat ${r.numero}'
            : 'Contrat ${signe.numero} signé',
      ),
      content: SingleChildScrollView(
        child: Text(
          '${texteContrat(r)}'
          '${signe == null ? '\n\nPas encore signé : la signature se fait à la remise du véhicule.' : '\n\nSigné le ${dateLongue(signe.signeLe)} à ${_heure(signe.signeLe)} par ${r.clientNom}.'}',
          style: const TextStyle(height: 1.45),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Fermer'),
        ),
      ],
    ),
  );
}
