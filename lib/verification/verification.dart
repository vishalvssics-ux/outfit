
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_outfit/login/login.dart';
import 'package:flutter_outfit/providers/auth_provider.dart';
import 'package:flutter_outfit/reset_password/new_password.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({
    super.key,
    this.email = 'maya@looma.style',
    this.prefillCode,
  });

  final String email;
  final String? prefillCode;

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final List<TextEditingController> controllers =
      List.generate(6, (index) => TextEditingController());

  final List<FocusNode> focusNodes =
      List.generate(6, (index) => FocusNode());

  int seconds = 42;
  Timer? timer;

  @override
  void initState() {
    super.initState();

    if (widget.prefillCode != null && widget.prefillCode!.length == 6) {
      for (var i = 0; i < 6; i++) {
        controllers[i].text = widget.prefillCode![i];
      }
    }

    startTimer();
  }

  void startTimer() {
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds > 0) {
        setState(() {
          seconds--;
        });
      } else {
        t.cancel();
      }
    });
  }

  Future<void> resendCode() async {
    final auth = context.read<AuthProvider>();
    final data = await auth.resendOtp(widget.email);
    if (!mounted) return;

    if (data != null) {
      final devOtp = data['devOtp']?.toString();
      setState(() {
        seconds = 42;
        for (var i = 0; i < 6; i++) {
          controllers[i].text =
              (devOtp != null && devOtp.length == 6) ? devOtp[i] : '';
        }
      });
      startTimer();
      focusNodes[0].requestFocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            devOtp != null
                ? 'Code resent (Dev OTP: $devOtp)'
                : 'Verification code resent',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Could not resend code')),
      );
    }
  }

  Future<void> _verifyCode() async {
    final code = controllers.map((c) => c.text.trim()).join();
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter all 6 digits')),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final resetToken = await auth.verifyOtp(email: widget.email, code: code);
    if (!mounted) return;

    if (resetToken != null && resetToken.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NewPasswordPage(
            email: widget.email,
            resetToken: resetToken,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Invalid verification code')),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();

    for (var controller in controllers) {
      controller.dispose();
    }

    for (var node in focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  Widget otpBox(int index) {
    return SizedBox(
      width: 42,
      height: 46,
      child: TextField(
        controller: controllers[index],
        focusNode: focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFD5DDD8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: Color(0xFF174B35),
              width: 1.5,
            ),
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            focusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            focusNodes[index - 1].requestFocus();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF625BFF),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 19,
                    vertical: 19,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            width: 33,
                            height: 33,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFD9DFDB),
                              ),
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.arrow_back,
                                size: 19,
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                          ),

                          const Expanded(
                            child: Center(
                              child: Text(
                                'Looma',
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 33),
                        ],
                      ),

                      const SizedBox(height: 19),

                      // Email icon
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFDDCE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.mark_email_unread_outlined,
                          size: 20,
                          color: Colors.black,
                        ),
                      ),

                      const SizedBox(height: 21),

                      // Heading
                      const Text(
                        'Enter verification code',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 3),

                      // Description
                      Text(
                        'We sent a 6-digit code to ${widget.email}.',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF53605A),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // OTP boxes
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          6,
                          (index) => otpBox(index),
                        ),
                      ),

                      const SizedBox(height: 19),

                      // Verify button
                      SizedBox(
                        width: double.infinity,
                        height: 39,
                        child: Consumer<AuthProvider>(
                          builder: (context, auth, _) => ElevatedButton(
                            onPressed: auth.isLoading ? null : _verifyCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF154832),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: auth.isLoading
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Verify & continue',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                  

                      // Resend section
                      Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFFD9DFDB),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Text(
                              seconds > 0
                                  ? 'Resend code in 00:${seconds.toString().padLeft(2, '0')}'
                                  : 'You can resend the code',
                              style: const TextStyle(fontSize: 10),
                            ),

                            const Spacer(),

                            GestureDetector(
                              onTap: seconds == 0 ? resendCode : null,
                              child: Text(
                                'Resend now',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: seconds == 0
                                      ? const Color(0xFF154832)
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom change email
              Padding(
                padding: const EdgeInsets.fromLTRB(19, 0, 19, 19),
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  height: 19,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>LoginPage()));
                    },
                    child: const Text(
                      'Wrong email? Change address',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF154832),
                      ),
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
