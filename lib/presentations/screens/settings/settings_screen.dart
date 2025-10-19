import 'package:billingapp/core/constants/app_color.dart';
import 'package:billingapp/core/constants/app_constants.dart';
import 'package:billingapp/core/constants/app_text_styles.dart';
import 'package:billingapp/core/utils/helpers.dart';
import 'package:billingapp/core/widgets/custom_button.dart';
import 'package:billingapp/logic/bloc/auth/auth_bloc.dart';
import 'package:billingapp/logic/cubit/settings_cubit.dart';
import 'package:billingapp/logic/cubit/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.background,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text('Settings', style: AppTextStyles.headlineMedium),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: ListView(
          children: [
            // 🔹 Theme Section
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Theme', style: AppTextStyles.headlineMedium),
                    const SizedBox(height: 12),
                    BlocBuilder<ThemeCubit, ThemeMode>(
                      builder: (context, themeMode) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Dark Mode', style: AppTextStyles.bodyLarge),
                          trailing: Switch(
                            value: themeMode == ThemeMode.dark,
                            activeColor: AppColors.primary,
                            onChanged: (_) {
                              context.read<ThemeCubit>().toggleTheme();
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // 🔹 Language Section
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Language', style: AppTextStyles.headlineMedium),
                    const SizedBox(height: 12),
                    BlocBuilder<SettingsCubit, Map<String, dynamic>>(
                      builder: (context, state) {
                        return DropdownButtonFormField<String>(
                          value: state['language'],
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.primary, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: AppConstants.supportedLanguages
                              .map((lang) => DropdownMenuItem(
                                    value: lang,
                                    child: Text(lang.toUpperCase(),
                                        style: AppTextStyles.bodyLarge),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              context.read<SettingsCubit>().updateLanguage(value);
                              Helpers.showSnackBar(
                                  context, 'Language changed to $value');
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // 🔹 Backup & Restore
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Backup & Restore', style: AppTextStyles.headlineMedium),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'Backup / Restore',
                      onPressed: () => context.go('/backup-restore'),
                    ),
                  ],
                ),
              ),
            ),

            // 🔹 Logout
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: CustomButton(
                  text: 'Logout',
                  color: AppColors.textSecondary,
                  onPressed: () {
                    context.read<AuthBloc>().add(AuthLogoutRequested());
                    context.go('/login');
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
