import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  final newPasswordController = TextEditingController();
  final otpController = TextEditingController();

  final _firestore = FirebaseFirestore.instance;

  bool isOtpSent = false;
  String? generatedOtp;
  bool isLoading = false;

  Timer? _timer;
  int _secondsRemaining = 0;

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _startTimer() {
    setState(() => _secondsRemaining = 30);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 1) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      }
    });
  }

  Future<void> sendEmailOTP(String email, String otp) async {
    const serviceId = 'service_c3kg2fw';
    const templateId = 'template_dqnb3jf';
    const publicKey = 'MVKTAgNAyH8058ldG';

    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'service_id': serviceId,
        'template_id': templateId,
        'user_id': publicKey,
        'template_params': {
          'email': email,
          'passcode': otp,
          'time': DateTime.now().toString(),
        },
      }),
    );

    if (response.statusCode == 200) {
      _showSnack("OTP sent to your email!");
      setState(() {
        isOtpSent = true;
        generatedOtp = otp;
      });
      _startTimer();
    } else {
      _showSnack("Failed to send OTP. Try again.");
      print("EmailJS error: ${response.body}");
    }
  }

  Future<void> resetPassword() async {
    if (emailController.text.isEmpty ||
        newPasswordController.text.isEmpty ||
        otpController.text.isEmpty) {
      _showSnack("All fields are required.");
      return;
    }

    if (otpController.text.trim() != generatedOtp) {
      _showSnack("Incorrect OTP. Please check your email again.");
      return;
    }

    setState(() => isLoading = true);

    final query = await _firestore
        .collection('users')
        .where('email', isEqualTo: emailController.text.trim())
        .get();

    if (query.docs.isEmpty) {
      _showSnack("No user found with this email.");
      setState(() => isLoading = false);
      return;
    }

    await _firestore.collection('users').doc(query.docs.first.id).update({
      'password': newPasswordController.text.trim(),
    });

    _showSnack("✅ Password updated successfully!");
    setState(() => isLoading = false);

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    emailController.dispose();
    newPasswordController.dispose();
    otpController.dispose();
    super.dispose();
  }

  Widget _roundedField(
    String hint,
    TextEditingController controller, {
    bool obscureText = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 8),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 129, 182, 155),
          borderRadius: BorderRadius.circular(30),
        ),
        child: TextField(
          controller: controller,
          obscureText: obscureText,
          style: const TextStyle(color: Colors.black),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.black54),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2D5C4B),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 80),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  "Forgot Password",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Email + Send OTP button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 80),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 129, 182, 155),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: emailController,
                          style: const TextStyle(color: Colors.black),
                          decoration: const InputDecoration(
                            hintText: "Enter Email",
                            hintStyle: TextStyle(color: Colors.black54),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: (_secondsRemaining > 0)
                            ? null
                            : () async {
                                final email = emailController.text.trim();
                                if (email.isEmpty) {
                                  _showSnack("Enter your email first.");
                                  return;
                                }
                                final otp = (1000 + Random().nextInt(9000))
                                    .toString();
                                await sendEmailOTP(email, otp);
                              },
                        child: Text(
                          _secondsRemaining > 0
                              ? "Send (${_secondsRemaining}s)"
                              : "Send",
                          style: TextStyle(
                            color: _secondsRemaining > 0
                                ? Colors.grey.shade700
                                : Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 5),
              _roundedField(
                "New Password",
                newPasswordController,
                obscureText: true,
              ),
              const SizedBox(height: 5),
              _roundedField("4 Digits OTP", otpController),

              const SizedBox(height: 15),

              // ✅ Full-size Reset Password Button 
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 80),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color.fromARGB(255, 129, 182, 155), // same color
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                  onPressed: isLoading ? null : resetPassword,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text(
                          "RESET PASSWORD",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
