import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  void _register() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Formulaire valide. Enregistrement à connecter.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const AppLogo(
                      imageSize: 110,
                      subtitle: 'Créez votre compte pour rejoindre la communauté sénégalaise de l’Ontario',
                    ),

                    const SizedBox(height: 24),

                    CustomTextField(
                      label: 'Nom complet',
                      hint: 'Exemple Diop',
                      controller: _nameController,
                      validator: Validators.name,
                    ),

                    CustomTextField(
                      label: 'Adresse e-mail',
                      hint: 'exemple@domain.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),

                    CustomTextField(
                      label: 'Numéro de téléphone',
                      hint: '+1 555 123 4567',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: Validators.phone,
                    ),

                    CustomTextField(
                      label: 'Mot de passe',
                      hint: '••••••••',
                      controller: _passwordController,
                      isPassword: true,
                      validator: Validators.password,
                    ),

                    CustomTextField(
                      label: 'Confirmer le mot de passe',
                      hint: '••••••••',
                      controller: _confirmPasswordController,
                      isPassword: true,
                      validator: (value) {
                        return Validators.confirmPassword(
                          value,
                          _passwordController.text,
                        );
                      },
                    ),

                    const SizedBox(height: 10),

                    CustomButton(text: 'Créer un compte', onPressed: _register),

                    const SizedBox(height: 15),

                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Déjà un compte ?'),

                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Se connecter',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
