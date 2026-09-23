import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/app_provider.dart';
import 'main_view.dart';
import 'onboarding_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Image.asset(
                    'assets/images/logo.png',
                    height: 80,
                    errorBuilder: (context, error, stackTrace) => Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Icon(Icons.restaurant_menu, size: 48, color: Colors.deepOrange),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'DineDesk POS',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                const Text(
                  'Offline-First Restaurant Terminal',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                if (_error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
                    child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                  ),

                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 8),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _showForgotPasswordDialog(context),
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _loading ? null : _handleLogin,
                    child: _loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Login to Terminal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const OnboardingView()),
                        );
                      },
                      icon: const Icon(Icons.info_outline, size: 16, color: Colors.grey),
                      label: const Text(
                        'Explore Tour',
                        style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Text(' • ', style: TextStyle(color: Colors.grey)),
                    TextButton.icon(
                      onPressed: () => _showServerConfigDialog(context),
                      icon: const Icon(Icons.dns, size: 16, color: Colors.deepOrange),
                      label: const Text(
                        'Server URL Settings',
                        style: TextStyle(color: Colors.deepOrange, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showServerConfigDialog(BuildContext context) {
    final urlCtrl = TextEditingController(text: ApiService.baseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.dns, color: Colors.deepOrange),
            SizedBox(width: 8),
            Text('Server API Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configure the target API endpoint URL for your DineDesk SaaS server.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: urlCtrl,
              decoration: InputDecoration(
                labelText: 'Server API Base URL',
                hintText: 'https://dinedesk.thezerobug.com/api/v1',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await ApiService.saveBaseUrl(ApiService.defaultBaseUrl);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Server URL reset to default!')),
                );
              }
            },
            child: const Text('Reset Default', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
            onPressed: () async {
              String input = urlCtrl.text.trim();
              if (input.isNotEmpty) {
                await ApiService.saveBaseUrl(input);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Server URL updated to ${ApiService.baseUrl}')),
                  );
                }
              }
            },
            child: const Text('Save Server URL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ApiService.login(_emailController.text.trim(), _passwordController.text.trim());
      
      if (mounted) {
        final provider = Provider.of<AppProvider>(context, listen: false);
        await provider.refreshFromApi();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainView()));
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showForgotPasswordDialog(BuildContext context) {
    int step = 1; // 1 = Enter Email, 2 = Enter OTP, 3 = New Password
    final emailCtrl = TextEditingController(text: _emailController.text.trim());
    final otpCtrl = TextEditingController();
    final newPasswordCtrl = TextEditingController();
    final confirmPasswordCtrl = TextEditingController();

    bool isSubmitting = false;
    bool obscureNewPass = true;
    bool obscureConfirmPass = true;
    String? modalError;
    String? modalSuccess;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                const Icon(Icons.lock_reset, color: Colors.deepOrange),
                const SizedBox(width: 8),
                Text(
                  step == 1 ? 'Reset Password' : step == 2 ? 'Verify 6-Digit OTP' : 'Set New Password',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (modalError != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                      child: Text(modalError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    ),
                  ],
                  if (modalSuccess != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
                      child: Text(modalSuccess!, style: const TextStyle(color: Colors.green, fontSize: 12)),
                    ),
                  ],

                  if (step == 1) ...[
                    const Text('Enter your registered email address to receive a 6-digit verification code.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 14),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Registered Email',
                        prefixIcon: const Icon(Icons.email),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ] else if (step == 2) ...[
                    Text('We sent a 6-digit verification code to ${emailCtrl.text.trim()}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 14),
                    TextField(
                      controller: otpCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      style: const TextStyle(letterSpacing: 8, fontWeight: FontWeight.bold, fontSize: 18),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: '000000',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ] else ...[
                    const Text('Create a new secure password for your terminal account.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 14),
                    TextField(
                      controller: newPasswordCtrl,
                      obscureText: obscureNewPass,
                      decoration: InputDecoration(
                        labelText: 'New Password',
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(obscureNewPass ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.grey),
                          onPressed: () => setModalState(() => obscureNewPass = !obscureNewPass),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: confirmPasswordCtrl,
                      obscureText: obscureConfirmPass,
                      decoration: InputDecoration(
                        labelText: 'Confirm New Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(obscureConfirmPass ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.grey),
                          onPressed: () => setModalState(() => obscureConfirmPass = !obscureConfirmPass),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setModalState(() {
                          isSubmitting = true;
                          modalError = null;
                          modalSuccess = null;
                        });

                        try {
                          if (step == 1) {
                            String email = emailCtrl.text.trim();
                            if (email.isEmpty) throw Exception('Please enter email address');
                            var res = await ApiService.requestPasswordResetOtp(email);
                            if (res['status'] == 'success' || res['success'] == true) {
                              setModalState(() {
                                step = 2;
                                modalSuccess = res['message'] ?? 'OTP code sent to email!';
                              });
                            } else {
                              throw Exception(res['message'] ?? 'Failed to send OTP');
                            }
                          } else if (step == 2) {
                            String otp = otpCtrl.text.trim();
                            if (otp.length < 6) throw Exception('Please enter 6-digit OTP');
                            var res = await ApiService.verifyPasswordResetOtp(emailCtrl.text.trim(), otp);
                            if (res['status'] == 'success' || res['success'] == true) {
                              setModalState(() {
                                step = 3;
                                modalSuccess = res['message'] ?? 'OTP Verified! Enter new password.';
                              });
                            } else {
                              throw Exception(res['message'] ?? 'Invalid OTP code');
                            }
                          } else {
                            String p1 = newPasswordCtrl.text.trim();
                            String p2 = confirmPasswordCtrl.text.trim();
                            if (p1.isEmpty || p1.length < 6) throw Exception('Password must be at least 6 characters');
                            if (p1 != p2) throw Exception('Passwords do not match');

                            var res = await ApiService.resetPasswordWithOtp(emailCtrl.text.trim(), otpCtrl.text.trim(), p1);
                            if (res['status'] == 'success' || res['success'] == true) {
                              if (mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('✓ ${res['message'] ?? 'Password reset successfully! Please login with your new password.'}'), backgroundColor: Colors.green),
                                );
                              }
                            } else {
                              throw Exception(res['message'] ?? 'Password reset failed');
                            }
                          }
                        } catch (e) {
                          setModalState(() {
                            modalError = e.toString().replaceFirst('Exception: ', '');
                          });
                        } finally {
                          setModalState(() => isSubmitting = false);
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(
                        step == 1 ? 'Send OTP Code' : step == 2 ? 'Verify OTP' : 'Reset Password',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
