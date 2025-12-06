import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:exercise_tracker_v2/auth/auth.dart';
import 'package:form_field_validator/form_field_validator.dart';
import '../../design/colors.dart';
import '../../design/strings.dart';
import '../../services/preferences_service.dart';
import '../home/home.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await Auth().signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        displayName: _nameController.text.trim(),
      );
      
      await PreferencesService.setLoggedIn(
        email: _emailController.text.trim(),
        name: _nameController.text.trim(),
      );
      
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      final msg = _mapAuthError(e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sign up error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return AppStrings.emailAlreadyInUse;
      case 'invalid-email':
        return AppStrings.invalidEmail;
      case 'weak-password':
        return AppStrings.weakPassword;
      default:
        return e.message ?? AppStrings.authenticationError;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, size: 28),
                onPressed: () {
                  Navigator.pop(context);
                },
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              const SizedBox(height: 50),
              const Center(
                child: Text(
                  AppStrings.signUp,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Lexend',
                  ),
                ),
              ),
              const SizedBox(height: 60),

              const Text(AppStrings.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, fontFamily: 'Lexend')),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return AppStrings.pleaseEnterName;
                  return null;
                },
                decoration: InputDecoration(
                  hintText: AppStrings.hintEnterName,
                  hintStyle: TextStyle(fontFamily: 'Lexend', color: secondaryTextColor),
                  filled: true,
                  fillColor: secondaryColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                ),
                style: const TextStyle(fontFamily: 'Lexend'),
              ),
              const SizedBox(height: 24),

              const Text(AppStrings.email, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, fontFamily: 'Lexend')),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: MultiValidator([
                  RequiredValidator(errorText: AppStrings.pleaseEnterEmail),
                  EmailValidator(errorText: AppStrings.enterValidEmail),
                ]).call,
                decoration: InputDecoration(
                  hintText: AppStrings.hintEnterEmail,
                  hintStyle: TextStyle(fontFamily: 'Lexend', color: secondaryTextColor),
                  filled: true,
                  fillColor: secondaryColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                ),
                style: const TextStyle(fontFamily: 'Lexend'),
              ),
              const SizedBox(height: 24),

              const Text(AppStrings.password, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, fontFamily: 'Lexend')),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                validator: MultiValidator([
                  RequiredValidator(errorText: AppStrings.pleaseEnterPassword),
                  MinLengthValidator(6, errorText: AppStrings.passwordMin6),
                  PatternValidator(r'(?=.*?[0-9])', errorText: AppStrings.passwordNeedNumber),
                  PatternValidator(r'(?=.*?[A-Za-z])', errorText: AppStrings.passwordNeedLetter),
                ]).call,
                decoration: InputDecoration(
                  hintText: AppStrings.hintEnterPassword,
                  hintStyle: TextStyle(fontFamily: 'Lexend', color: secondaryTextColor),
                  filled: true,
                  fillColor: secondaryColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: secondaryTextColor,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                style: const TextStyle(fontFamily: 'Lexend'),
              ),

              const SizedBox(height: 50),

              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 0,
                  ),
                  child: _isLoading ? const CircularProgressIndicator() : const Text(
                        AppStrings.signUp,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Lexend', color: Colors.black),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}