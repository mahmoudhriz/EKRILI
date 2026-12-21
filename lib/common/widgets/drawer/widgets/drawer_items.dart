import 'package:ekrili/common/router/app_router.dart';
import 'package:ekrili/features/marketplace/presentation/screens/marketplace_flow_screens.dart';
import 'package:ekrili/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ekrili/core/configs/constants/app_localization_constants.dart';

class AppDrawerItems extends ConsumerWidget {
  const AppDrawerItems({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = ref.watch(appLocalizationsProvider);

    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      children: [
        ListTile(
          leading: const Icon(Icons.calendar_month_outlined),
          title: const Text('Mes réservations'),
          onTap: () {
            Navigator.pop(context);
            context.push(MarketplacePaths.reservations);
          },
        ),
        ListTile(
          leading: const Icon(Icons.storefront_outlined),
          title: const Text('Espace loueur'),
          subtitle: const Text('Demandes reçues et annonces'),
          onTap: () {
            Navigator.pop(context);
            context.push(MarketplacePaths.owner);
          },
        ),
        ListTile(
          leading: const Icon(Icons.add_circle_outline),
          title: const Text('Publier une annonce'),
          onTap: () {
            Navigator.pop(context);
            context.push(MarketplacePaths.publish);
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.help),
          title: Text(
            translations.translate(AppLocalizationConstants.helpAndSupport),
          ),
          onTap: () {
            Navigator.pop(context);
            showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Aide'),
                content: const Text(
                  '1. Choisissez un véhicule sur la carte.\n'
                  '2. Choisissez un jour et un créneau, puis envoyez la demande.\n'
                  '3. Le loueur accepte : son adresse s’affiche.\n'
                  '4. À la remise : CIN, espèces, état des lieux et contrat signé.\n\n'
                  'Un problème pendant la location ? Bouton « Signaler » sur '
                  'l’écran de la location en cours.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Fermer'),
                  ),
                ],
              ),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.settings),
          title: Text(
            translations.translate(AppLocalizationConstants.settings),
          ),
          onTap: () {
            Navigator.pop(context);
            context.push(AppPaths.profile);
          },
        ),
      ],
    );
  }
}
