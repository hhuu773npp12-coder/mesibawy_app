import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'dart:io';



import  '../../widgets/ui.dart';





class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phoneCtrl = TextEditingController();
  String verificationId = "";

  Future<void> _sendCode() async {
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: "+964${phoneCtrl.text}", // رقم عراقي
      verificationCompleted: (credential) {},
      verificationFailed: (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("فشل التحقق: ${e.message}")),
        );
      },
      codeSent: (verificationId, resendToken) {
        setState(() {
          this.verificationId = verificationId;
        });

        // 👇 هنا نخزن البيانات في Firestore حتى الأدمن يشوفها
        // TODO: أضف اسم المستخدم أو بيانات إضافية
        // FirebaseFirestore.instance.collection("pendingLogins").add({
        //   "phone": phoneCtrl.text,
        //   "verificationId": verificationId,
        //   "timestamp": FieldValue.serverTimestamp(),
        // });

        // بعدها ننقل المستخدم إلى صفحة إدخال الكود
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CodeInputPage(verificationId: verificationId),
          ),
        );
      },
      codeAutoRetrievalTimeout: (verificationId) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل الدخول")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            PhoneField(controller: phoneCtrl),
            const SizedBox(height: 20),
            primaryButton("إرسال الكود", _sendCode),
          ],
        ),
      ),
    );
  }
}



class CitizenRegisterPage extends StatelessWidget {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  CitizenRegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل المواطن")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // الاسم
            LabeledField(label: "الاسم", controller: nameCtrl),
            const SizedBox(height: 12),

            // رقم الهاتف العراقي
            PhoneField(controller: phoneCtrl),
            const SizedBox(height: 12),

            // اختيار الموقع فقط (GPS)
            LocationPickerButton(onPick: () {
              // TODO: هنا تنفذ تحديد الموقع عبر GPS أو خريطة
            }),
            const SizedBox(height: 20),

            // زر التسجيل
            primaryButton("تسجيل", () {
              // TODO: حفظ المواطن بقاعدة البيانات مع الموقع
            }),
          ],
        ),
      ),
    );
  }
}


class CodeInputPage extends StatefulWidget {
  final String verificationId;
  const CodeInputPage({super.key, required this.verificationId});

  @override
  State<CodeInputPage> createState() => _CodeInputPageState();
}

class _CodeInputPageState extends State<CodeInputPage> {
  final codeCtrl = TextEditingController();

  Future<void> _verifyCode() async {
    final credential = PhoneAuthProvider.credential(
      verificationId: widget.verificationId,
      smsCode: codeCtrl.text,
    );

    try {
      await FirebaseAuth.instance.signInWithCredential(credential);
      // ✅ تسجيل دخول ناجح
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم التحقق بنجاح 🎉")),
      );
      // TODO: انقله للواجهة الرئيسية
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("كود غير صحيح ❌")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إدخال الكود")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LabeledField(
              label: "أدخل الكود",
              controller: codeCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            primaryButton("تأكيد", _verifyCode),
          ],
        ),
      ),
    );
  }
}
