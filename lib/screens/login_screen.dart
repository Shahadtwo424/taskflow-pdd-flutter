// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../providers/auth_provider.dart';
// import '../widgets/error_state_widget.dart';
// import '../widgets/loading_widget.dart';
// import 'register_screen.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   Future<void> _submit() async {
//     if (!_formKey.currentState!.validate()) return;
//     final auth = context.read<AuthProvider>();
//     final success = await auth.login(
//       _emailController.text,
//       _passwordController.text,
//     );
//     if (!mounted) return;
//     if (!success) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(auth.errorMessage ?? 'Giriş başarısız.')),
//       );
//     }
//   }

//   Future<void> _resetPassword() async {
//     if (_emailController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Şifre sıfırlama için e-posta girin.')),
//       );
//       return;
//     }
//     final auth = context.read<AuthProvider>();
//     final success = await auth.resetPassword(_emailController.text);
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           success
//               ? 'Şifre sıfırlama bağlantısı gönderildi.'
//               : auth.errorMessage ?? 'İşlem başarısız.',
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AuthProvider>();
//     if (auth.isLoading) return const Scaffold(body: LoadingWidget());
//     if (auth.errorMessage != null) {
//       return Scaffold(
//         body: ErrorStateWidget(
//           message: auth.errorMessage!,
//           onRetry: auth.initialize,
//         ),
//       );
//     }
//     return Scaffold(
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(24),
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 420),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     const Icon(
//                       Icons.check_circle_outline,
//                       size: 72,
//                       color: Color(0xFF1E3A8A),
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       'TaskFlow',
//                       textAlign: TextAlign.center,
//                       style: Theme.of(context).textTheme.headlineMedium,
//                     ),
//                     const SizedBox(height: 32),
//                     TextFormField(
//                       controller: _emailController,
//                       keyboardType: TextInputType.emailAddress,
//                       decoration: const InputDecoration(labelText: 'E-posta'),
//                       validator: (value) {
//                         final text = value?.trim() ?? '';
//                         if (text.isEmpty) return 'E-posta gerekli.';
//                         if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(text)) {
//                           return 'Geçerli bir e-posta girin.';
//                         }
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: _passwordController,
//                       obscureText: true,
//                       decoration: const InputDecoration(labelText: 'Şifre'),
//                       validator: (value) =>
//                           (value?.isEmpty ?? true) ? 'Şifre gerekli.' : null,
//                     ),
//                     Align(
//                       alignment: Alignment.centerRight,
//                       child: TextButton(
//                         onPressed: _resetPassword,
//                         child: const Text('Şifremi unuttum'),
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     ElevatedButton(
//                       onPressed: _submit,
//                       child: const Text('Giriş Yap'),
//                     ),
//                     const SizedBox(height: 12),
//                     OutlinedButton(
//                       onPressed: () => Navigator.of(context).push(
//                         MaterialPageRoute(
//                           builder: (_) => const RegisterScreen(),
//                         ),
//                       ),
//                       child: const Text('Hesap Oluştur'),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailController.text,
      _passwordController.text,
    );
    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Giriş başarısız.')),
      );
    }
  }

  Future<void> _resetPassword() async {
    if (_emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Şifre sıfırlama için e-posta girin.')),
      );
      return;
    }
    final auth = context.read<AuthProvider>();
    final success = await auth.resetPassword(_emailController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Şifre sıfırlama bağlantısı gönderildi.'
              : auth.errorMessage ?? 'İşlem başarısız.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isLoading) return const Scaffold(body: LoadingWidget());
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 72,
                      color: Color(0xFF1E3A8A),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'TaskFlow',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'E-posta'),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'E-posta gerekli.';
                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(text)) {
                          return 'Geçerli bir e-posta girin.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Şifre'),
                      validator: (value) =>
                          (value?.isEmpty ?? true) ? 'Şifre gerekli.' : null,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _resetPassword,
                        child: const Text('Şifremi unuttum'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Giriş Yap'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      ),
                      child: const Text('Hesap Oluştur'),
                    ),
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
