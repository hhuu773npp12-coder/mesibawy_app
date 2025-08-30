import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_register.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_login.dart';

// lib/screens/admin_login_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/ui.dart';
import 'admin_register_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();

  Future<void> _loginAdmin() async {
    String name = _nameController.text.trim();
    String phone = _phoneController.text.trim();
    String code = _codeController.text.trim();

    if (name.isEmpty || phone.isEmpty || code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى إدخال جميع البيانات")),
      );
      return;
    }

    var snapshot = await FirebaseFirestore.instance
        .collection("admins")
        .where("name", isEqualTo: name)
        .where("phone", isEqualTo: phone)
        .where("secretCode", isEqualTo: code)
        .get();

    if (snapshot.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ تم تسجيل الدخول بنجاح")),
      );
      // TODO: الانتقال إلى الواجهة الرئيسية للأدمن
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ البيانات غير صحيحة")),
      );
    }
  }

  void _goToRegister() async {
    var snapshot = await FirebaseFirestore.instance.collection("admins").get();
    if (snapshot.docs.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🚫 تم الوصول للحد الأقصى (10 أدمن)")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminRegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول الأدمن")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            inputField("اسم الأدمن", _nameController),
            const SizedBox(height: 10),
            inputField("رقم الهاتف", _phoneController,
                inputType: TextInputType.phone),
            const SizedBox(height: 10),
            inputField("الرمز السري", _codeController,
                isPassword: true), // ✅ كلمة مرور
            const SizedBox(height: 20),
            primaryButton("تسجيل الدخول", _loginAdmin),
            secondaryButton("إنشاء حساب", _goToRegister),
          ],
        ),
      ),
    );
  }
}


// lib/screens/admin_register_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/ui.dart';
import 'admin_login_screen.dart';

class AdminRegisterScreen extends StatefulWidget {
  const AdminRegisterScreen({super.key});

  @override
  State<AdminRegisterScreen> createState() => _AdminRegisterScreenState();
}

class _AdminRegisterScreenState extends State<AdminRegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  Future<void> _registerAdmin() async {
    String name = _nameController.text.trim();
    String phone = _phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى إدخال جميع البيانات")),
      );
      return;
    }

    if (!RegExp(r'^(07\d{9})$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("📵 الرجاء إدخال رقم عراقي صحيح")),
      );
      return;
    }

    var snapshot = await FirebaseFirestore.instance.collection("admins").get();
    if (snapshot.docs.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🚫 تم الوصول للحد الأقصى (10 أدمن)")),
      );
      return;
    }

    // الرمز السري الافتراضي (المالك ممكن يغيره من قاعدة البيانات)
    String defaultCode = "12345";

    await FirebaseFirestore.instance.collection("admins").add({
      "name": name,
      "phone": phone,
      "secretCode": defaultCode,
      "createdAt": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ تم التسجيل بنجاح")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل الأدمن")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            inputField("اسم الأدمن", _nameController),
            const SizedBox(height: 10),
            inputField("رقم الهاتف", _phoneController,
                inputType: TextInputType.phone),
            const SizedBox(height: 20),
            primaryButton("تسجيل", _registerAdmin),
            secondaryButton("عودة لتسجيل الدخول", () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }
}


