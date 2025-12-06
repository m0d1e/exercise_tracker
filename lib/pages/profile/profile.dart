import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../design/colors.dart';
import '../../design/strings.dart';
import '../../providers/workout_provider.dart';
import '../../services/preferences_service.dart';
import '../../auth/auth.dart';
import '../authorization/sign_in.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final provider = context.watch<WorkoutProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          AppStrings.profile,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'Lexend',
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Column(
            children: [
              const SizedBox(height: 20),
              Text(
                user?.displayName ?? 'Robot',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lexend',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                user?.email ?? 'robot@gmail.com',
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: 'Lexend',
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),

          _buildInfoCard(
            AppStrings.totalWorkouts,
            '${provider.totalWorkouts}',
            null,
          ),

          const SizedBox(height: 16),

          _buildMenuCard(
            AppStrings.changeLanguage,
            Icons.language,
            () {
            },
          ),

          const SizedBox(height: 16),

          _buildMenuCard(
            AppStrings.changePassword,
            Icons.arrow_forward,
            () {
              _showChangePasswordDialog(context);
            },
          ),

          const SizedBox(height: 16),

          _buildMenuCard(
            AppStrings.logOut,
            Icons.arrow_forward,
            () {
              _showLogoutDialog(context);
            },
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData? icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'Lexend',
            ),
          ),
          Row(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lexend',
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, size: 20),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontFamily: 'Lexend',
              ),
            ),
            Icon(icon, size: 20),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            AppStrings.changePassword,
            style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'This feature is not yet implemented.',
            style: TextStyle(fontFamily: 'Lexend'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'OK',
                style: TextStyle(fontFamily: 'Lexend', color: primaryColor),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            AppStrings.logOut,
            style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to log out?',
            style: TextStyle(fontFamily: 'Lexend'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(fontFamily: 'Lexend', color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () async {
                await PreferencesService.logout();
                await Auth().signOut();
                
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const SignInPage()),
                    (route) => false,
                  );
                }
              },
              child: const Text(
                AppStrings.logOut,
                style: TextStyle(
                  fontFamily: 'Lexend',
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
