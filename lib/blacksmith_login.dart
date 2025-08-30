import 'package:flutter/material.dart';
import 'blacksmith_register.dart';
import 'blacksmith_code.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BlacksmithLoginScreen extends StatefulWidget {
  const BlacksmithLoginScreen({super.key});

  @override
  State<BlacksmithLoginScreen> createState() => _BlacksmithLoginScreenState();
}

class _BlacksmithLoginScreenState extends State<BlacksmithLoginScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  Future<void> loginBlacksmith(BuildContext context) async {
    String name = nameController.text.trim();
    String phone = phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى إدخال الاسم ورقم الهاتف")),
      );
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection("blacksmiths")
          .where("name", isEqualTo: name)
          .where("phone", isEqualTo: phone)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BlacksmithCodeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ البيانات غير موجودة")),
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
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول الحداد")),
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BlacksmithRegisterScreen()),
                );
              },
              child: const Text("تسجيل"),
            ),
            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: () => loginBlacksmith(context),
              child: const Text("تسجيل الدخول"),
            ),
          ],
        ),
      ),
    );
  }
}

// 🔹 شاشة الكود (مؤقتة)
class BlacksmithCodeScreen extends StatelessWidget {
  const BlacksmithCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إدخال الكود")),
      body: const Center(
        child: Text("هنا يتم إدخال كود الحداد"),
      ),
    );
  }
}

// 🔹 شاشة التسجيل (مؤقتة)
class BlacksmithRegisterScreen extends StatelessWidget {
  const BlacksmithRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل الحداد")),
      body: const Center(
        child: Text("هنا يتم تسجيل بيانات الحداد"),
      ),
    );
  }
}




import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class BlacksmithRegisterScreen extends StatefulWidget {
  const BlacksmithRegisterScreen({super.key});

  @override
  State<BlacksmithRegisterScreen> createState() => _BlacksmithRegisterScreenState();
}

class _BlacksmithRegisterScreenState extends State<BlacksmithRegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController skillsController = TextEditingController();

  final List<File> workImages = [];
  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage() async {
    if (workImages.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يمكنك رفع 3 صور فقط")),
      );
      return;
    }

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        workImages.add(File(image.path));
      });
    }
  }

  Future<void> saveBlacksmithData() async {
    String name = nameController.text.trim();
    String phone = phoneController.text.trim();
    String skills = skillsController.text.trim();

    if (name.isEmpty || phone.isEmpty || skills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى ملء جميع الحقول")),
      );
      return;
    }

    try {
      // ✅ رفع الصور إلى Firebase Storage
      List<String> imageUrls = [];
      for (int i = 0; i < workImages.length; i++) {
        final ref = FirebaseStorage.instance
            .ref()
            .child("blacksmiths")
            .child("${DateTime.now().millisecondsSinceEpoch}_$i.jpg");

        await ref.putFile(workImages[i]);
        final url = await ref.getDownloadURL();
        imageUrls.add(url);
      }

      // ✅ حفظ البيانات في Firestore
      await FirebaseFirestore.instance.collection("blacksmiths").add({
        "name": name,
        "phone": phone,
        "skills": skills,
        "images": imageUrls,
        "createdAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ تم التسجيل بنجاح")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BlacksmithLoginScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ خطأ أثناء التسجيل: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل الحداد")),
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
            const SizedBox(height: 10),

            Wrap(
              children: workImages.map((file) {
                return Padding(
                  padding: const EdgeInsets.all(5),
                  child: Image.file(file, width: 80, height: 80, fit: BoxFit.cover),
                );
              }).toList(),
            ),
            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: saveBlacksmithData,
              child: const Text("تسجيل"),
            ),
          ],
        ),
      ),
    );
  }
}

// 🔹 شاشة تسجيل الدخول (مؤقتة)
class BlacksmithLoginScreen extends StatelessWidget {
  const BlacksmithLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول الحداد")),
      body: const Center(
        child: Text("واجهة تسجيل الدخول"),
      ),
    );
  }
}



import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BlacksmithCodeScreen extends StatelessWidget {
  const BlacksmithCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController codeController = TextEditingController();

    Future<void> checkCode() async {
      String code = codeController.text.trim();

      if (code.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("⚠️ يرجى إدخال الكود")),
        );
        return;
      }

      try {
        // ابحث عن حداد يملك هذا الكود
        var snapshot = await FirebaseFirestore.instance
            .collection("blacksmiths")
            .where("code", isEqualTo: code)
            .get();

        if (snapshot.docs.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ تم تسجيل الدخول بنجاح")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const BlacksmithHomeScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("❌ الكود غير صحيح")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("خطأ: $e")),
        );
      }
    }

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
              onPressed: checkCode,
              child: const Text("تأكيد"),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🔹 الصفحة الرئيسية للحداد (مؤقتة)
class BlacksmithHomeScreen extends StatelessWidget {
  const BlacksmithHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text("مرحباً بك أيها الحداد 👨‍🏭")),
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
