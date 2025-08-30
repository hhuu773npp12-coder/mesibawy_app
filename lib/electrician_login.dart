import 'package:flutter/material.dart';
import 'electrician_register.dart';
import 'electrician_code.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/ui.dart';
import 'electrician_register_screen.dart';
import 'electrician_code_screen.dart';

class ElectricianLoginScreen extends StatefulWidget {
  const ElectricianLoginScreen({super.key});

  @override
  State<ElectricianLoginScreen> createState() => _ElectricianLoginScreenState();
}

class _ElectricianLoginScreenState extends State<ElectricianLoginScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول الكهربائي")),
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

            LabeledField(
              label: "رقم الهاتف (عراقي)",
              controller: phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 30),

            primaryButton("تسجيل", () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ElectricianRegisterScreen(),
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
                    builder: (_) => const ElectricianCodeScreen(),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("❌ البيانات غير صحيحة")),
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
import 'electrician_login_screen.dart';

class ElectricianRegisterScreen extends StatefulWidget {
  const ElectricianRegisterScreen({super.key});

  @override
  State<ElectricianRegisterScreen> createState() => _ElectricianRegisterScreenState();
}

class _ElectricianRegisterScreenState extends State<ElectricianRegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController skillsController = TextEditingController();

  List<String> workImages = [];

  Future<void> pickImage() async {
    // TODO: استعمل مكتبة image_picker لاختيار صور من جهاز المستخدم
    if (workImages.length < 3) {
      setState(() {
        workImages.add("تم اختيار صورة رقم ${workImages.length + 1}");
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ يمكنك رفع 3 صور فقط")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل الكهربائي")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(
              label: "الاسم",
              controller: nameController,
            ),
            const SizedBox(height: 15),

            LabeledField(
              label: "رقم الهاتف (عراقي)",
              controller: phoneController,
              keyboardType: TextInputType.phone,
            ),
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
                Expanded(
                  child: Text("✅ تم اختيار ${workImages.length} صور"),
                ),
              ],
            ),
            const SizedBox(height: 25),

            primaryButton("تسجيل", () {
              // حفظ البيانات ثم العودة لواجهة تسجيل الدخول
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ElectricianLoginScreen()),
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

class ElectricianCodeScreen extends StatelessWidget {
  const ElectricianCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController codeController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text("إدخال الكود")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "أدخل الكود المكون من 4 أرقام",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            LabeledField(
              label: "الكود",
              controller: codeController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              hintText: "XXXX",
            ),
            const SizedBox(height: 30),

            primaryButton("تأكيد", () {
              if (codeController.text == "1234") {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✅ تم تسجيل الدخول بنجاح")),
                );
                // TODO: الانتقال إلى الصفحة الرئيسية للكهربائي
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("❌ الكود غير صحيح")),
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
