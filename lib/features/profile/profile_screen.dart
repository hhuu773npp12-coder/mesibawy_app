import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _image;
  String userName = "اسم المستخدم";
  String phoneNumber = "07700000000";
  String? imageUrl;

  final user = FirebaseAuth.instance.currentUser;
  final firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (user != null) {
      DocumentSnapshot doc = await firestore.collection("users").doc(user!.uid).get();
      if (doc.exists) {
        setState(() {
          userName = doc["name"] ?? "اسم المستخدم";
          phoneNumber = doc["phone"] ?? "07700000000";
          imageUrl = doc["imageUrl"];
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      File file = File(picked.path);

      // رفع الصورة الى Firebase Storage
      String fileName = "${user!.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg";
      UploadTask uploadTask = FirebaseStorage.instance
          .ref()
          .child("profile_images")
          .child(fileName)
          .putFile(file);

      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      // تحديث الرابط في Firestore
      await firestore.collection("users").doc(user!.uid).update({
        "imageUrl": downloadUrl,
      });

      setState(() {
        _image = file;
        imageUrl = downloadUrl;
      });
    }
  }

  Future<void> _editField(String field, String currentValue) async {
    TextEditingController controller = TextEditingController(text: currentValue);

    String? result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("تعديل $field"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: "أدخل $field الجديد"),
        ),
        actions: [
          TextButton(
            child: Text("إلغاء"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: Text("حفظ"),
            onPressed: () => Navigator.pop(context, controller.text),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      await firestore.collection("users").doc(user!.uid).update({
        field == "الاسم" ? "name" : "phone": result,
      });

      setState(() {
        if (field == "الاسم") {
          userName = result;
        } else if (field == "رقم الهاتف") {
          phoneNumber = result;
        }
      });
    }
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, "/login"); // ← غيرها لمسار واجهة تسجيل الدخول عندك
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("الملف الشخصي")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // صورة الملف الشخصي
            Stack(
              alignment: Alignment.center,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: _image != null
                      ? FileImage(_image!)
                      : (imageUrl != null ? NetworkImage(imageUrl!) : null) as ImageProvider?,
                  child: (imageUrl == null && _image == null)
                      ? Text("👤", style: TextStyle(fontSize: 40))
                      : null,
                ),
                Positioned(
                  bottom: -5,
                  child: IconButton(
                    icon: Icon(Icons.add_circle, color: Colors.blue, size: 35),
                    onPressed: _pickImage,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            // الاسم + تعديل
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(userName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => _editField("الاسم", userName),
                ),
              ],
            ),

            // رقم الهاتف + تعديل
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(phoneNumber, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => _editField("رقم الهاتف", phoneNumber),
                ),
              ],
            ),

            SizedBox(height: 30),

            // زر تسجيل الخروج
            ElevatedButton(
              onPressed: _logout,
              child: Text("تسجيل الخروج"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
