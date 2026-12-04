import 'package:flutter/material.dart';

import '../../../../data/remote/RemoteData_cubit/RemoteData_cubit.dart';
import '../../../Shared/Components.dart';
import '../../../Shared/WidgetBuilders.dart';

class Login extends StatefulWidget {
  const Login({Key? key}) : super(key: key);

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool _isObscure = true;
  final TextEditingController email = TextEditingController();
  final TextEditingController pass = TextEditingController();
  final _validateKey = GlobalKey<FormState>();

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  void _submit() {
    if (validateForm(_validateKey)) {
      RemoteDataCubit.get(context).userLogin(email.text.trim(), pass.text, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _validateKey,
      child: Column(
        children: [
          TextFormField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
            validator: (value) {
              if (value == null || value.isEmpty || !value.contains('@')) {
                return 'Enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: pass,
            obscureText: _isObscure,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(_isObscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _isObscure = !_isObscure),
              ),
            ),
            validator: (value) {
              if (value == null || value.length <= 4) {
                return 'Password is too short';
              }
              return null;
            },
          ),
          const SizedBox(height: 28),
          loadButton(
              buttonText: 'Sign in',
              buttonWidth: double.infinity,
              onPressed: _submit),
        ],
      ),
    );
  }
}
