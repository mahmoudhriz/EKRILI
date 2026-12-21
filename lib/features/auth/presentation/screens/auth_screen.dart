import 'package:ekrili/common/widgets/textes_legaux.dart';
import 'package:ekrili/core/configs/theme/app_colors.dart';
import 'package:ekrili/core/error/api_exceptions.dart';
import 'package:ekrili/features/auth/domain/entities/create_user_request.dart';
import 'package:ekrili/features/auth/presentation/providers/auth_providers.dart';
import 'package:ekrili/features/auth/presentation/providers/user_registeration_state.dart';
import 'package:ekrili/features/auth/presentation/widgets/auth_toggle.dart';
import 'package:ekrili/utils/logger.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:intl/intl.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});
  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _phoneNumber = '';
  bool _acceptedTerms = false;
  PhoneNumber number = PhoneNumber(isoCode: 'TN', dialCode: '+216');
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _cinController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _loginEmailController = TextEditingController();
  final TextEditingController _loginPasswordController =
      TextEditingController();
  String _selectedGender = 'Male'; // Default value
  DateTime? _selectedDate;
  final List<String> _genders = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _cinController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        _phoneNumberTextField(), // Use the same phone input as registration
        const SizedBox(height: 16),
        Text(
          'Nous vous envoyons un code par SMS pour vérifier ce numéro.',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      children: [
        _buildTextField(
          controller: _firstNameController,
          labelText: 'Prénom',
          prefixIcon: Icons.person_outline_rounded,
          validator: (value) {
            if (value?.isEmpty ?? true) return 'Saisissez votre prénom.';
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _lastNameController,
          labelText: 'Nom',
          prefixIcon: Icons.person_outline_rounded,
          validator: (value) {
            if (value?.isEmpty ?? true) return 'Saisissez votre nom.';
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _emailController,
          labelText: 'Adresse email',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value?.isEmpty ?? true) return 'Saisissez votre adresse email.';
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
              return 'Saisissez une adresse email valide.';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        _phoneNumberTextField(),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _cinController,
          labelText: 'Numéro de CIN',
          prefixIcon: Icons.badge_outlined,
          keyboardType: TextInputType.number,
          validator: (value) {
            final cin = value?.trim() ?? '';
            if (cin.isEmpty) return 'Saisissez votre numéro de CIN.';
            if (!RegExp(r'^\d{8}$').hasMatch(cin)) {
              return 'La CIN doit contenir 8 chiffres.';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextField(
          obscure: true,
          controller: _passwordController,
          labelText: 'Mot de passe',
          prefixIcon: Icons.password,
          validator: (value) {
            if (value?.isEmpty ?? true) return 'Saisissez un mot de passe.';
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildDateField(),
        const SizedBox(height: 16),
        _buildGenderField(),
      ],
    );
  }

  Widget _buildTextField({
    bool? obscure,
    required String labelText,
    required IconData prefixIcon,
    required TextEditingController controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscure ?? false,
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: TextStyle(color: Colors.grey[600]),
          prefixIcon: Icon(prefixIcon, color: Colors.grey[600]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.primaryTeal),
          ),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
        keyboardType: keyboardType,
        validator: validator,
      ),
    );
  }

  Widget _phoneNumberTextField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: InternationalPhoneNumberInput(
          textStyle: Theme.of(context).textTheme.bodyMedium,
          onInputChanged: (PhoneNumber number) {
            _phoneNumber = number.phoneNumber ?? '';
          },
          selectorConfig: const SelectorConfig(
            selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
          ),
          initialValue: number,
          formatInput: true,
          keyboardType: TextInputType.phone,
          inputDecoration: InputDecoration(
            labelStyle: Theme.of(context).textTheme.bodyMedium,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.primaryTeal),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            hintText: 'Numéro de téléphone',
            hintStyle: TextStyle(color: Colors.grey[400]),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
          spaceBetweenSelectorAndTextField: 0,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Saisissez votre numéro de téléphone.';
            }
            final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
            final localNumber = digits.startsWith('216')
                ? digits.substring(3)
                : digits;
            if (localNumber.length != 8) {
              return 'Saisissez un numéro tunisien valide à 8 chiffres.';
            }
            return null;
          },
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    // Il faut avoir au moins 18 ans. Avant, la date proposée à l'ouverture
    // (aujourd'hui moins 6 570 jours) tombait APRÈS la date maximale à cause
    // des années bissextiles : Flutter refusait d'ouvrir le calendrier.
    final maintenant = DateTime.now();
    final dateMax = DateTime(maintenant.year - 18, maintenant.month, maintenant.day);
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('fr'),
      initialDate: _selectedDate ?? DateTime(dateMax.year - 2, dateMax.month, dateMax.day),
      firstDate: DateTime(1940),
      lastDate: dateMax,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'Date de naissance',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Widget _buildDateField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: _dobController,
        readOnly: true,
        // Toucher le champ ouvre aussi le calendrier, pas seulement l'icône.
        onTap: () => _selectDate(context),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Date de naissance',
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
          ),
        ),
        validator: (value) => value == null || value.isEmpty
            ? 'Indiquez votre date de naissance.'
            : null,
      ),
    );
  }

  Widget _buildGenderField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: _selectedGender,
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'Genre',
        ),
        items: _genders.map((String gender) {
          return DropdownMenuItem(
            value: gender,
            child: Text(
              gender == 'Male'
                  ? 'Homme'
                  : gender == 'Female'
                  ? 'Femme'
                  : 'Autre',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Colors.black),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectedGender = newValue!;
          });
        },
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final authMode = ref.read(authModeProvider);

    if (authMode == AuthMode.login) {
      // Updated to use phone-based login
      await ref
          .read(authControllerProvider.notifier)
          .login(phoneNumber: _phoneNumber, context: context);
    } else {
      if (!_acceptedTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Confirmez votre majorité et acceptez les conditions pour continuer.',
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            backgroundColor: Colors.red[400],
            margin: const EdgeInsets.all(20),
          ),
        );
        return;
      }

      final registrationData = UserRegistrationState(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        dateOfBirth: _selectedDate!,
        gender: _selectedGender,
        phoneNumber: _phoneNumber,
        email: _emailController.text,
      );
      AppLogger.log('Registration data: $registrationData');

      ref
          .read(userRegistrationProvider.notifier)
          .saveRegistrationData(registrationData);

      await ref
          .read(authControllerProvider.notifier)
          .registerUser(
            createUserRequest: CreateUserRequest(
              firstName: _firstNameController.text,
              lastName: _lastNameController.text,
              email: _emailController.text,
              phoneNumber: _phoneNumber,
              cin: _cinController.text.trim(),
              password: _passwordController.text,
              dateOfBirth: DateTime.utc(
                _selectedDate!.year,
                _selectedDate!.month,
                _selectedDate!.day,
              ),
              gender: _selectedGender,
            ),
            context: context,
            useBackdoor: false,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authMode = ref.watch(authModeProvider);
    final authState = ref.watch(authControllerProvider);

    // Gestion des erreurs : avant, un échec (CIN déjà inscrite, réseau…)
    // arrêtait le chargement sans rien dire à l'utilisateur.
    ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
      if (!next.hasError) return;
      final erreur = next.error;
      final message = erreur is AuthException
          ? erreur.message
          : erreur is ApiException
          ? erreur.message
          : 'Une erreur est survenue. Réessayez.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red[400],
          margin: const EdgeInsets.all(20),
        ),
      );
    });
    final isLoading = authState is AsyncLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.grey[50]!, Colors.white],
              ),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: AuthToggle(
                      onModeChanged: () =>
                          _animationController.forward(from: 0),
                    ),
                  ),
                  const SizedBox(height: 40),
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            authMode == AuthMode.login
                                ? 'Content de vous revoir'
                                : 'Créer un compte',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            authMode == AuthMode.login
                                ? 'Votre numéro de téléphone pour recevoir un code SMS.'
                                : 'Vos informations figureront sur le contrat de location.',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  authMode == AuthMode.login
                      ? _buildLoginForm()
                      : _buildRegisterForm(),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        Transform.scale(
                          scale: 0.9,
                          child: Checkbox(
                            value: _acceptedTerms,
                            onChanged: (value) =>
                                setState(() => _acceptedTerms = value ?? false),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              text: 'J’ai 18 ans ou plus et j’accepte les ',
                              style: TextStyle(color: Colors.grey[600]),
                              children: [
                                TextSpan(
                                  text: 'Conditions d’utilisation',
                                  style: TextStyle(
                                    color: AppColors.primaryTeal,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => afficherTexteLegal(
                                          context,
                                          TexteLegal.conditions,
                                        ),
                                ),
                                const TextSpan(text: ' et la '),
                                TextSpan(
                                  text: 'Politique de confidentialité',
                                  style: TextStyle(
                                    color: AppColors.primaryTeal,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => afficherTexteLegal(
                                          context,
                                          TexteLegal.confidentialite,
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.black,
                    ),
                    child: FilledButton(
                      onPressed: isLoading ? null : _submitForm,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              'Continuer',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                    ),
                  ),
                  if (authMode == AuthMode.login) ...[
                    const SizedBox(height: 24),
                    Center(
                      child: Text.rich(
                        TextSpan(
                          text: 'Vous n’avez pas de compte ? ',
                          style: TextStyle(color: Colors.grey[600]),
                          children: [
                            TextSpan(
                              text: 'Inscription',
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  ref.read(authModeProvider.notifier).state =
                                      AuthMode.register;
                                  _animationController.forward(from: 0);
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
