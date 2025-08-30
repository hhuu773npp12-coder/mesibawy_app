import 'package:flutter/material.dart';
import 'plumber_register.dart';
import 'plumber_code.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/ui.dart';
import 'plumber_register_screen.dart';
import 'plumber_code_screen.dart';

class PlumberLoginScreen extends StatefulWidget {
  const PlumberLoginScreen({super.key});

  @override
  State<PlumberLoginScreen> createState() => _PlumberLoginScreenState();
}

class _PlumberLoginScreenState extends State<PlumberLoginScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول السباك")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(
              label: "الاسم",
              controller: nameController,
            ),
            const SizedBox(height: 20),

            PhoneField(controller: phoneController),
            const SizedBox(height: 30),

            primaryButton("تسجيل", () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PlumberRegisterScreen(),
                ),
              );
            }),
            const SizedBox(height: 15),

            primaryButton("تسجيل الدخول", () {
              // تحقق من قاعدة البيانات (افتراضي هنا)
              bool existsInDatabase = true;
              if (existsInDatabase) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PlumberCodeScreen(),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("البيانات غير موجودة")),
                );
              }
            }),
          ],
        ),
      ),
    );
  }
}





import 'package:flutter/material.dart';
import '../widgets/ui.dart';
import 'plumber_login_screen.dart';

class PlumberRegisterScreen extends StatefulWidget {
  const PlumberRegisterScreen({super.key});

  @override
  State<PlumberRegisterScreen> createState() => _PlumberRegisterScreenState();
}

class _PlumberRegisterScreenState extends State<PlumberRegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController skillsController = TextEditingController();

  List<String> workImages = [];

  Future<void> pickImage() async {
    // TODO: استخدام image_picker لاختيار الصور
    if (workImages.length < 3) {
      setState(() {
        workImages.add("تم اختيار صورة رقم ${workImages.length + 1}");
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يمكنك رفع 3 صور فقط")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل السباك")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LabeledField(
              label: "الاسم",
              controller: nameController,
            ),
            const SizedBox(height: 15),

            PhoneField(controller: phoneController),
            const SizedBox(height: 15),

            LabeledField(
              label: "المهارات",
              controller: skillsController,
              maxLines: 4,
            ),
            const SizedBox(height: 15),

            Row(
              children: [
                primaryButton("إضافة صورة من الأعمال", pickImage),
                const SizedBox(width: 10),
                Text("تم اختيار ${workImages.length} صور"),
              ],
            ),
            const SizedBox(height: 25),

            primaryButton("تسجيل", () {
              // حفظ البيانات ثم العودة
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const PlumberLoginScreen(),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}



import 'package:flutter/material.dart';
import '../widgets/ui.dart';

class PlumberCodeScreen extends StatelessWidget {
  const PlumberCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController codeController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text("إدخال الكود")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              "أدخل الكود المكون من 4 أرقام",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            LabeledField(
              label: "الكود",
              controller: codeController,
              maxLength: 4,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),

            primaryButton("تأكيد", () {
              if (codeController.text == "1234") {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("تم تسجيل الدخول بنجاح")),
                );
                // TODO: الانتقال للواجهة الرئيسية للسباك
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("الكود غير صحيح")),
                );
              }
            }),
          ],
        ),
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
