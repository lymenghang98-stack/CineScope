import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/screens/auth/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  final AuthService _authService = AuthService();

  bool isLoading = false;

  static const cardColor = Color(0xFF16161D);
  static const purple = Color(0xFF8B5CF6);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await _authService.resetPassword(_emailController.text);

      if (!mounted) return;

      await showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: cardColor,
            title: Text(
              'Check Your Email',
              style: Theme.of(context).textTheme.titleLarge!
                  .copyWith(color: Theme.of(context).colorScheme.onSurface),
            ),
            content: Text(
              'If an account exists for this email, Firebase will send '
              'a password-reset link. Please check your inbox.',
              style: Theme.of(context).textTheme.bodyLarge!
                  .copyWith(color: Colors.grey),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Continue', style: TextStyle(color: purple)),
              ),
            ],
          );
        },
      );

      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      switch (e.code) {
        case 'invalid-email':
          _showMessage('Please enter a valid email address.');
          break;
        case 'user-not-found':
          _showMessage('No account was found for this email.');
          break;
        case 'too-many-requests':
          _showMessage('Too many requests. Please try again later.');
          break;
        case 'network-request-failed':
          _showMessage('Please check your internet connection.');
          break;
        default:
          _showMessage('Unable to send reset email. Please try again.');
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  OutlineInputBorder get inputBorder => OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Colors.white12),
  );

  TextStyle _titleStyle(BuildContext context) {
    return Theme.of(context).textTheme.displayLarge!
        .copyWith(color: Theme.of(context).colorScheme.onSurface);
  }

  TextStyle _subtitleStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge!.copyWith(color: Colors.grey);
  }

  TextStyle _labelStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium!
        .copyWith(color: Theme.of(context).colorScheme.onSurface);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),

                const Center(
                  child: Icon(Icons.lock_reset, size: 65, color: purple),
                ),

                const SizedBox(height: 24),

                Center(
                  child: Text('Forgot Password?', style: _titleStyle(context)),
                ),

                const SizedBox(height: 10),

                Center(
                  child: Text(
                    'Enter your email address and we will send you '
                    'a link to reset your password.',
                    textAlign: TextAlign.center,
                    style: _subtitleStyle(context),
                  ),
                ),

                const SizedBox(height: 35),

                Text('Email Address', style: _labelStyle(context)),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: Theme.of(context).textTheme.bodyLarge!
                      .copyWith(color: Theme.of(context).colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Enter your registered email',
                    filled: true,
                    isDense: true,
                    enabledBorder: inputBorder,
                    focusedBorder: inputBorder.copyWith(
                      borderSide: const BorderSide(color: purple),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email.';
                    }

                    if (!value.contains('@')) {
                      return 'Please enter a valid email.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _resetPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: AppColor.lightText,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Send Reset Link',
                            style: Theme.of(context).textTheme.titleMedium!
                                .copyWith(color: AppColor.lightText),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
