import 'package:flutter/material.dart';
import 'stuta_register.dart';
import 'stuta_code.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/ui.dart';
import 'stuta_register_screen.dart';
import 'stuta_code_screen.dart';

class StutaLoginScreen extends StatefulWidget {
  const StutaLoginScreen({super.key});

  @override
  State<StutaLoginScreen> createState() => _StutaLoginScreenState();
}

class _StutaLoginScreenState extends State<StutaLoginScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول صاحب الستوتة")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(label: "الاسم", controller: nameCtrl),
            const SizedBox(height: 20),

            PhoneField(controller: phoneCtrl),
            const SizedBox(height: 30),

            primaryButton("تسجيل", () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const StutaRegisterScreen(),
                ),
              );
            }),
            const SizedBox(height: 15),

            primaryButton("تسجيل الدخول", () {
              // تحقق مؤقت من قاعدة البيانات
              bool existsInDatabase = true;
              if (existsInDatabase) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const StutaCodeScreen(),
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





class StutaRegisterScreen extends StatefulWidget {
  const StutaRegisterScreen({super.key});

  @override
  State<StutaRegisterScreen> createState() => _StutaRegisterScreenState();
}

class _StutaRegisterScreenState extends State<StutaRegisterScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final colorCtrl = TextEditingController();

  XFile? carNumberImage;
  XFile? carImage;

  final ImagePicker picker = ImagePicker();

  Future<void> pickCarNumberImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => carNumberImage = image);
    }
  }

  Future<void> pickCarImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => carImage = image);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل صاحب الستوتة")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(label: "الاسم", controller: nameCtrl),
            const SizedBox(height: 15),

            PhoneField(controller: phoneCtrl),
            const SizedBox(height: 15),

            LabeledField(label: "لون الستوتة", controller: colorCtrl),
            const SizedBox(height: 25),

            // صورة رقم السيارة
            Text("صورة رقم السيارة:", style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: pickCarNumberImage,
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[100],
                ),
                child: carNumberImage == null
                    ? const Center(child: Text("اضغط لإضافة صورة رقم السيارة"))
                    : Image.file(
                        File(carNumberImage!.path),
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const SizedBox(height: 25),

            // صورة السيارة
            Text("صورة السيارة:", style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: pickCarImage,
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[100],
                ),
                child: carImage == null
                    ? const Center(child: Text("اضغط لإضافة صورة السيارة"))
                    : Image.file(
                        File(carImage!.path),
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const SizedBox(height: 30),

            primaryButton("تسجيل", () {
              // هنا يتم حفظ البيانات في Firebase أو قاعدة البيانات
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("تم تسجيل البيانات بنجاح")),
              );
              Navigator.pop(context);
            }),
          ],
        ),
      ),
    );
  }
}



import 'package:flutter/material.dart';
import '../widgets/ui.dart';

class StutaCodeScreen extends StatelessWidget {
  const StutaCodeScreen({super.key});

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
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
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
                // TODO: الانتقال إلى الواجهة الرئيسية لصاحب الستوتة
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
