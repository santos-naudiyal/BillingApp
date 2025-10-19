import 'package:billingapp/core/constants/app_constants.dart';
import 'package:billingapp/core/utils/helpers.dart';
import 'package:billingapp/core/utils/validators.dart';
import 'package:billingapp/core/widgets/custom_button.dart';
import 'package:billingapp/core/widgets/custom_textfield.dart';
import 'package:billingapp/logic/bloc/auth/auth_bloc.dart';
import 'package:billingapp/logic/bloc/auth/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:go_router/go_router.dart';

class RegisterScreen extends StatelessWidget {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _businessNameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.go('/dashboard');
          } else if (state is AuthError) {
            Helpers.showSnackBar(context, state.message, isError: true);
          }
        },
        child: Padding(
          padding: EdgeInsets.all(AppConstants.defaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Register', style: Theme.of(context).textTheme.headlineLarge),
                SizedBox(height: 24),
                CustomTextField(
                  label: 'Business Name',
                  controller: _businessNameController,
                  validator: Validators.validateName,
                ),
                SizedBox(height: 16),
                CustomTextField(
                  label: 'Email',
                  controller: _emailController,
                  validator: Validators.validateEmail,
                ),
                SizedBox(height: 16),
                CustomTextField(
                  label: 'Password',
                  controller: _passwordController,
                  validator: Validators.validatePassword,
                  obscureText: true,
                ),
                SizedBox(height: 24),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) => CustomButton(
                    text: 'Register',
                    isLoading: state is AuthLoading,
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        context.read<AuthBloc>().add(
                              AuthRegisterRequested(
                                _emailController.text,
                                _passwordController.text,
                                _businessNameController.text,
                              ),
                            );
                      }
                    },
                  ),
                ),
                SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text('Already have an account?', style: Theme.of(context).textTheme.bodyLarge),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}