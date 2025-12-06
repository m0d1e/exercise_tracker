import 'package:exercise_tracker_v2/pages/authorization/sign_up.dart';
import 'package:exercise_tracker_v2/auth/auth.dart';
// import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:flutter/material.dart';
import '../../design/colors.dart';
import '../../design/strings.dart';
import '../../services/preferences_service.dart';
import '../home/home.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  Future<void> _handleSignIn() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await Auth().signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await PreferencesService.setLoggedIn(
        email: _emailController.text.trim(),
      );

      if (!mounted) return;
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String msg;
      if (e.code == 'invalid-credential') {
        msg = AppStrings.wrongEmailOrPassword;
      } else {
        msg = AppStrings.authError;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${AppStrings.authErrorPrefix}$e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.all(30),
        child: Form(
          key: _formKey,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 50),

            Center(
              child: Text(
                AppStrings.logYourBody,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lexend',
                ),
              ),
            ),

            SizedBox(height: 60),

            Text(
              AppStrings.email,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                fontFamily: 'Lexend',
              ),
            ),

            SizedBox(height: 12),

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
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Color.fromARGB(255, 227, 227, 227)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Color.fromARGB(255, 227, 227, 227)),
                ),
                contentPadding: EdgeInsets.all(20)
              ),
              style: TextStyle(fontFamily: 'Lexend'),
            ),

            SizedBox(height: 24),

            Text(
              AppStrings.password,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                fontFamily: 'Lexend'
              ),
            ),

            SizedBox(height: 12),

            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
                validator: MultiValidator([
                RequiredValidator(errorText: AppStrings.pleaseEnterPassword),
                MinLengthValidator(6, errorText: AppStrings.passwordMin6),
              ]).call,
              decoration: InputDecoration(
                hintText: AppStrings.hintEnterPassword,
                hintStyle: TextStyle(fontFamily: 'Lexend', color: secondaryTextColor),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: const Color.fromARGB(255, 224, 224, 224)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: const Color.fromARGB(255, 224, 224, 224)),
                ),
                contentPadding: EdgeInsets.all(20),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: secondaryTextColor,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              style: TextStyle(fontFamily: 'Lexend'),
            ),
            
            SizedBox(height: 50),
            
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
               onPressed: _isLoading ? null : _handleSignIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: _isLoading ? const CircularProgressIndicator() : Text(
                        AppStrings.signIn,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Lexend',
                          color: Colors.black,
                        ),
                      ),
              ),
            ),

            SizedBox(height: 20),
            
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () {

                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SignUpPage()),
                    );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: secondaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: Text(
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