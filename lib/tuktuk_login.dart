import 'package:flutter/material.dart';
import 'tuktuk_register.dart';
import 'tuktuk_code.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/ui.dart';
import 'package:flutter/material.dart';
import '../widgets/ui.dart';

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../widgets/ui.dart';

class CitizenLoginPage extends StatelessWidget {
  final phoneCtrl = TextEditingController();

  CitizenLoginPage({super.key});

  final dbRef = FirebaseDatabase.instance.ref("citizens"); // جدول المواطنين

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول المواطن")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // إدخال رقم الهاتف
            PhoneField(controller: phoneCtrl),
            const SizedBox(height: 20),

            // زر تسجيل الدخول
            primaryButton("تسجيل الدخول", () async {
              final phone = phoneCtrl.text.trim();

              if (phone.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("الرجاء إدخال رقم الهاتف")),
                );
                return;
              }

              // 🔍 تحقق من وجود الرقم في قاعدة البيانات
              final snapshot = await dbRef.orderByChild("phone").equalTo(phone).get();

              if (snapshot.exists) {
                // ✅ إذا موجود → يدخل على الصفحة الرئيسية
                Navigator.pushReplacementNamed(context, "/home");
              } else {
                // ❌ إذا غير موجود → رسالة خطأ
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("رقم الهاتف غير مسجل")),
                );
              }
            }),
          ],
        ),
      ),
    );
  }
}





class TuktukRegisterScreen extends StatefulWidget {
  const TuktukRegisterScreen({super.key});

  @override
  State<TuktukRegisterScreen> createState() => _TuktukRegisterScreenState();
}

class _TuktukRegisterScreenState extends State<TuktukRegisterScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final carNameCtrl = TextEditingController();
  final carColorCtrl = TextEditingController();
  final carNumberCtrl = TextEditingController();
  final passengersCtrl = TextEditingController();

  String? carNumberImage;
  String? carImage;

  Future<void> pickImage(bool isCarNumber) async {
    // TODO: استخدم image_picker لاختيار الصور من المعرض
    setState(() {
      if (isCarNumber) {
        carNumberImage = "تم اختيار صورة رقم التكتك";
      } else {
        carImage = "تم اختيار صورة التكتك";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل صاحب التكتك")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LabeledField(label: "الاسم", controller: nameCtrl),
            const SizedBox(height: 12),

            PhoneField(controller: phoneCtrl),
            const SizedBox(height: 12),

            LabeledField(label: "اسم التكتك", controller: carNameCtrl),
            const SizedBox(height: 12),

            LabeledField(label: "لون التكتك", controller: carColorCtrl),
            const SizedBox(height: 12),

            LabeledField(label: "رقم التكتك", controller: carNumberCtrl),
            const SizedBox(height: 12),

            Row(
              children: [
                ElevatedButton(
                  onPressed: () => pickImage(true),
                  child: const Text("إضافة صورة رقم التكتك"),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(carNumberImage ?? "لم يتم الاختيار"),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                ElevatedButton(
                  onPressed: () => pickImage(false),
                  child: const Text("إضافة صورة التكتك"),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(carImage ?? "لم يتم الاختيار"),
                ),
              ],
            ),
            const SizedBox(height: 12),

            LabeledField(
              label: "عدد الركاب",
              controller: passengersCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 25),

            primaryButton("تسجيل", () {
              // TODO: حفظ البيانات بقاعدة البيانات
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const TuktukLoginScreen()),
              );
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
