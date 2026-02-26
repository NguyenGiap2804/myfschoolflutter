import 'package:flutter/material.dart';
import 'fpt_sign_in_form.dart';

class FptSignInScreen extends StatelessWidget {
  const FptSignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: FptSignInForm(),
      ),
    );
  }
}
