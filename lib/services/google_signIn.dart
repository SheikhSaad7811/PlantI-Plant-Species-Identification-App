import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leafspec/constants.dart';
import 'package:leafspec/ui/root_page.dart';
import 'package:page_transition/page_transition.dart';

class GoogleSignInService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile', 'openid'],
    signInOption: SignInOption.standard, // This enables account selection
    clientId:
        '100733375728-23i3kh54944h4folc9tmiq2f4j3bm68m.apps.googleusercontent.com',
  );

  Future<void> signInWithGoogle(BuildContext context) async {
    try {
      // This will show the account picker
      await _googleSignIn
          .signOut(); // Sign out first to always show account picker
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser != null) {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          },
        );

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        if (googleAuth.idToken != null) {
          final idToken = googleAuth.idToken!;

          // Make your API call
          var url = Uri.parse('${Constants.ip}/google_sign_in');
          var response = await http.post(
            url,
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode(<String, String>{
              'id_token': idToken,
              'email': googleUser.email,
              'display_name': googleUser.displayName ?? '',
              'photo_url': googleUser.photoUrl ?? '',
            }),
          );

          // Remove loading indicator
          Navigator.pop(context);

          if (response.statusCode == 200 || response.statusCode == 201) {
            var data = jsonDecode(response.body);
            print("Login successful! User ID: ${data['user_id']}");

            // Navigate to root page
            Navigator.pushReplacement(
              context,
              PageTransition(
                  child: const RootPage(),
                  type: PageTransitionType.bottomToTop),
            );
          } else {
            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to sign in: ${response.statusCode}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        print("Sign-in process canceled by the user.");
      }
    } catch (error) {
      print("Error during Google Sign-In: $error");
      // Show error message to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error during sign in: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }
}

// Usage example:
class SignInButton extends StatelessWidget {
  final GoogleSignInService _googleSignInService = GoogleSignInService();

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => _googleSignInService.signInWithGoogle(context),
      child: const Text('Sign in with Google'),
    );
  }
}
