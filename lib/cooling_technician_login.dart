import 'package:flutter/material.dart';
import 'cooling_technician_register.dart';
import 'cooling_technician_code.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CoolingTechnicianLoginScreen extends StatefulWidget {
  const CoolingTechnicianLoginScreen({super.key});

  @override
  State<CoolingTechnicianLoginScreen> createState() => _CoolingTechnicianLoginScreenState();
}

class _CoolingTechnicianLoginScreenState extends State<CoolingTechnicianLoginScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  Future<void> _loginTechnician() async {
    String name = nameController.text.trim();
    String phone = phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى إدخال الاسم ورقم الهاتف")),
      );
      return;
    }

    // ✅ التحقق من وجود الفني في قاعدة البيانات
    var snapshot = await FirebaseFirestore.instance
        .collection("cooling_technicians")
        .where("name", isEqualTo: name)
        .where("phone", isEqualTo: phone)
        .where("approved", isEqualTo: true) // فقط اللي موافق عليهم الأدمن
        .get();

    if (snapshot.docs.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CoolingTechnicianCodeScreen(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ البيانات غير صحيحة أو لم يتم قبول طلبك بعد")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول فني التبريد")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "الاسم",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "رقم الهاتف (عراقي)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _loginTechnician,
              child: const Text("تسجيل الدخول"),
            ),
            const SizedBox(height: 15),

            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CoolingTechnicianRegisterScreen()),
                );
              },
              child: const Text("إنشاء حساب جديد"),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CoolingTechnicianRegisterScreen extends StatefulWidget {
  const CoolingTechnicianRegisterScreen({super.key});

  @override
  State<CoolingTechnicianRegisterScreen> createState() => _CoolingTechnicianRegisterScreenState();
}

class _CoolingTechnicianRegisterScreenState extends State<CoolingTechnicianRegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController skillsController = TextEditingController();

  List<String> workImages = [];

  Future<void> pickImage() async {
    // 📌 لاحقاً: استخدام image_picker + Firebase Storage
    if (workImages.length < 3) {
      setState(() {
        workImages.add("work_image_${workImages.length + 1}.jpg");
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يمكنك رفع 3 صور فقط")),
      );
    }
  }

  Future<void> registerTechnician() async {
    String name = nameController.text.trim();
    String phone = phoneController.text.trim();
    String skills = skillsController.text.trim();

    if (name.isEmpty || phone.isEmpty || skills.isEmpty || workImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى إدخال جميع البيانات وإضافة صور")),
      );
      return;
    }

    await FirebaseFirestore.instance.collection("cooling_technicians").add({
      "name": name,
      "phone": phone,
      "skills": skills,
      "workImages": workImages,
      "approved": false, // ✅ يحتاج موافقة الأدمن
      "createdAt": FieldValue.serverTimestamp(),
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CoolingTechnicianRequestSentScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل فني التبريد")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "الاسم",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "رقم الهاتف (عراقي)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: skillsController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "المهارات",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            Row(
              children: [
                ElevatedButton(
                  onPressed: pickImage,
                  child: const Text("إضافة صورة من الأعمال"),
                ),
                const SizedBox(width: 10),
                Text("تم اختيار ${workImages.length} صور"),
              ],
            ),
            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: registerTechnician,
              child: const Text("تسجيل"),
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ شاشة تأكيد إرسال الطلب
class CoolingTechnicianRequestSentScreen extends StatelessWidget {
  const CoolingTechnicianRequestSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 20),
            const Text(
              "تم إرسال طلبك بنجاح ✅\nانتظر موافقة المشرف.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // يرجع لشاشة تسجيل الدخول
              },
              child: const Text("الرجوع لتسجيل الدخول"),
            ),
          ],
        ),
      ),
    );
  }
}



import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CoolingTechnicianCodeScreen extends StatelessWidget {
  const CoolingTechnicianCodeScreen({super.key});

  Future<void> verifyCode(BuildContext context, String code) async {
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى إدخال الكود")),
      );
      return;
    }

    try {
      // 🔎 البحث عن فني يملك هذا الكود
      final snapshot = await FirebaseFirestore.instance
          .collection("cooling_technicians")
          .where("code", isEqualTo: code)
          .where("approved", isEqualTo: true) // ✅ لازم يكون موافق عليه
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("تم تسجيل الدخول بنجاح ✅")),
        );

        // 🚀 الانتقال للصفحة الرئيسية لفني التبريد
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const CoolingTechnicianHomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ الكود غير صحيح أو لم تتم الموافقة بعد")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("حدث خطأ: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextEditingController codeController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text("إدخال الكود")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("أدخل الكود المكون من 4 أرقام"),
            const SizedBox(height: 20),

            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "XXXX",
              ),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () => verifyCode(context, codeController.text.trim()),
              child: const Text("تأكيد"),
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ شاشة رئيسية مؤقتة
class CoolingTechnicianHomeScreen extends StatelessWidget {
  const CoolingTechnicianHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("الصفحة الرئيسية لفني التبريد")),
      body: const Center(
        child: Text("مرحباً بك 👋"),
      ),
    );
  }
}



class PendingRequestScreen extends StatelessWidget {
  final String userId;
  const PendingRequestScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("طلبك قيد المراجعة")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var userData = snapshot.data!;
          bool isApproved = userData["isApproved"] ?? false;

          if (isApproved) {
            // 🚀 نقل المستخدم مباشرة إلى تسجيل الدخول
            Future.microtask(() {
              Navigator.pushReplacementNamed(context, "/login");
            });
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.hourglass_top, size: 80, color: Colors.orange),
                SizedBox(height: 20),
                Text(
                  "تم إرسال طلبك إلى المشرفين",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  "لا يمكنك تسجيل الدخول إلا بعد الموافقة.\n"
                  "سوف يتم الاتصال بك لتوقيع عقد مع الشركة.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
