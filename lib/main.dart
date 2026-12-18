import 'package:flutter/material.dart';
import 'validation.dart';

void main() => runApp(const SignUpApp());

const blue = Color(0xff0a66c2);
const ink = Color(0xff191919);

class SignUpApp extends StatelessWidget {
  const SignUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sign-up validation demo',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue).copyWith(
          primary: blue, error: const Color(0xffb42318), surface: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xff656565)),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          errorStyle: TextStyle(fontSize: 13, height: 1.15),
        ),
      ),
      home: const SignUpPage(),
    );
  }
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final form = GlobalKey<FormState>();
  final password = TextEditingController();
  bool showPassword = false;
  bool showConfirm = false;
  bool attempted = false;

  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    FocusScope.of(context).unfocus();
    setState(() => attempted = true);
    if (!form.currentState!.validate()) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.check_circle, color: Color(0xff057642), size: 46),
        title: const Text('Account created', style: TextStyle(
          fontSize: 22, fontWeight: FontWeight.bold, color: ink)),
        content: const Text('Your account has been created successfully.',
          textAlign: TextAlign.center),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() {
      attempted = false;
      showPassword = false;
      showConfirm = false;
    });
    form.currentState!.reset();
    password.clear();
  }

  Widget field(String label, FormFieldValidator<String> validator, {
    TextInputType? type, TextEditingController? controller,
    bool? visible, VoidCallback? toggle, bool last = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(label, style: const TextStyle(fontSize: 14,
          color: Color(0xff404040), fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: TextFormField(
            key: ValueKey(label),
            controller: controller,
            validator: validator,
            keyboardType: type,
            obscureText: visible == false,
            autocorrect: false,
            enableSuggestions: visible == null,
            textInputAction: last ? TextInputAction.done : TextInputAction.next,
            onFieldSubmitted: last ? (_) => submit() : null,
            decoration: InputDecoration(
              suffixIcon: toggle == null ? null : TextButton(
                onPressed: toggle,
                child: Text(visible == true ? 'Hide' : 'Show',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 414),
              child: Form(
                key: form,
                autovalidateMode: attempted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const BrandHeader(),
                    const SizedBox(height: 24),
                    const Text('Make the most of your professional life',
                      style: TextStyle(fontSize: 29, height: 1.15,
                        color: ink, letterSpacing: -0.6)),
                    const SizedBox(height: 24),
                    field('Full name', validateName, type: TextInputType.name),
                    field('Email address', validateEmail,
                      type: TextInputType.emailAddress),
                    field('Password (8+ characters)', validatePassword,
                      controller: password, visible: showPassword,
                      toggle: () => setState(() => showPassword = !showPassword)),
                    field('Confirm password',
                      (value) => validateConfirmation(value, password.text),
                      visible: showConfirm, last: true,
                      toggle: () => setState(() => showConfirm = !showConfirm)),
                    const SizedBox(height: 4),
                    FilledButton(
                      onPressed: submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: blue, foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 17,
                          fontWeight: FontWeight.bold),
                      ),
                      child: const Text('Agree & Join'),
                    ),
                    const SizedBox(height: 16),
                    const Text('Practice form only. Use sample details.\nNo data is saved or sent.',
                      textAlign: TextAlign.center, style: TextStyle(
                        fontSize: 13, color: Color(0xff595959), height: 1.4)),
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

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    const wordmark = TextStyle(fontSize: 28, fontWeight: FontWeight.w900,
      color: blue, height: 1, letterSpacing: -1.3);
    return Row(children: [
      const Text('Linked', style: wordmark),
      const SizedBox(width: 2),
      Container(
        padding: const EdgeInsets.fromLTRB(3, 0, 4, 2),
        decoration: BoxDecoration(color: blue,
          borderRadius: BorderRadius.circular(3)),
        child: Text('in', style: wordmark.copyWith(color: Colors.white)),
      ),
      const Spacer(),
      const Text('DEMO', style: TextStyle(color: Color(0xff626262),
        fontWeight: FontWeight.w600, fontSize: 12, letterSpacing: 1.6)),
    ]);
  }
}
