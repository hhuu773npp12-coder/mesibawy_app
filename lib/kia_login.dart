import 'package:flutter/material.dart';
import 'kia_register.dart';
import 'kia_code.dart';

import 'package:flutter/material.dart';
import '../widgets/ui.dart';
import 'kia_register_screen.dart';
import 'kia_code_screen.dart';

class KiaLoginScreen extends StatefulWidget {
  const KiaLoginScreen({super.key});

  @override
  State<KiaLoginScreen> createState() => _KiaLoginScreenState();
}

class _KiaLoginScreenState extends State<KiaLoginScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول صاحب كيا حمل")),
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
                  builder: (_) => const KiaRegisterScreen(),
                ),
              );
            }),
            const SizedBox(height: 15),

            primaryButton("تسجيل الدخول", () {
              // تحقق من قاعدة البيانات (مؤقت)
              bool existsInDatabase = true;
              if (existsInDatabase) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const KiaCodeScreen(),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("البيانات غير صحيحة")),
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
import 'kia_login_screen.dart';

class KiaRegisterScreen extends StatefulWidget {
  const KiaRegisterScreen({super.key});

  @override
  State<KiaRegisterScreen> createState() => _KiaRegisterScreenState();
}

class _KiaRegisterScreenState extends State<KiaRegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController carNameController = TextEditingController();
  final TextEditingController carColorController = TextEditingController();
  final TextEditingController carNumberController = TextEditingController();
  final TextEditingController passengersController = TextEditingController();

  String? carNumberImage;
  String? carImage;

  Future<void> pickImage(bool isCarNumber) async {
    // TODO: استخدم image_picker لاختيار الصور من الجهاز
    setState(() {
      if (isCarNumber) {
        carNumberImage = "✅ تم اختيار صورة رقم السيارة";
      } else {
        carImage = "✅ تم اختيار صورة السيارة";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل صاحب كيا حمل")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LabeledField(label: "الاسم", controller: nameController),
            const SizedBox(height: 15),

            LabeledField(
              label: "رقم الهاتف (عراقي)",
              controller: phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 15),

            LabeledField(label: "اسم السيارة", controller: carNameController),
            const SizedBox(height: 15),

            LabeledField(label: "لون السيارة", controller: carColorController),
            const SizedBox(height: 15),

            LabeledField(label: "رقم السيارة", controller: carNumberController),
            const SizedBox(height: 15),

            Row(
              children: [
                primaryButton("📸 صورة رقم السيارة", () => pickImage(true)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(carNumberImage ?? "لم يتم الاختيار"),
                ),
              ],
            ),
            const SizedBox(height: 15),

            Row(
              children: [
                primaryButton("📸 صورة السيارة", () => pickImage(false)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(carImage ?? "لم يتم الاختيار"),
                ),
              ],
            ),
            const SizedBox(height: 15),

            LabeledField(
              label: "عدد الركاب",
              controller: passengersController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 25),

            primaryButton("تسجيل", () {
              // حفظ البيانات
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const KiaLoginScreen()),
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

class KiaCodeScreen extends StatelessWidget {
  const KiaCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController codeController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text("إدخال الكود")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "أدخل الكود المكون من 4 أرقام",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),

            LabeledField(
              label: "الكود",
              controller: codeController,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 30),

            primaryButton("تأكيد", () {
              if (codeController.text == "1234") {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✅ تم تسجيل الدخول بنجاح")),
                );
                // TODO: الانتقال إلى الواجهة الرئيسية لصاحب الكيا حمل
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
