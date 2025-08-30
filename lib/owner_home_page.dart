import 'package:flutter/material.dart';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';


class OwnerHomePage extends StatelessWidget {
  const OwnerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("مسيباوي"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔹 الشريط العلوي بالأيقونات
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  icon: Icon(Icons.person),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProfilePage()),
                    );
                  },
                ),
                Column(
                  children: [
                    IconButton(
                      icon: Icon(Icons.account_balance_wallet),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => WalletPage()),
                        );
                      },
                    ),
                    Text("1500") // كمية العملة الرقمية
                  ],
                ),
                IconButton(
                  icon: Icon(Icons.notifications),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NotificationsPage()),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.list_alt),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RequestsPage()),
                    );
                  },
                ),
              ],
            ),
          ),

          Divider(),

          // 🔹 أيقونات إنشاء الكارتات وإعدادات الأدمن
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: Icon(Icons.credit_card),
                  title: Text("إنشاء كارتات تعبئة"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CreateCardsPage()),
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.settings),
                  title: Text("إعدادات الأدمن"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AdminSettingsPage()),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),

      // 🔹 زر إضافة عرض جديد
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddOfferPage()),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

// --------------------------------------------
// 👇👇👇 الصفحات الداخلية (Placeholders مؤقتة)
// --------------------------------------------

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text("الملف الشخصي")));
}

class WalletPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text("المحفظة")));
}

class NotificationsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text("الإشعارات")));
}

class RequestsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text("طلبات العروض")));
}

class CreateCardsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text("إنشاء الكارتات")));
}

// 🔹 صفحة إعدادات الأدمن مع إضافة/إزالة مشرفين
class AdminSettingsPage extends StatefulWidget {
  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  List<Map<String, String>> admins = [
    {"name": "أحمد", "phone": "0770000000"},
    {"name": "علي", "phone": "0781111111"},
  ];

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();

  void _addAdmin() {
    if (nameCtrl.text.isNotEmpty && phoneCtrl.text.isNotEmpty) {
      setState(() {
        admins.add({"name": nameCtrl.text, "phone": phoneCtrl.text});
      });
      nameCtrl.clear();
      phoneCtrl.clear();
      Navigator.pop(context);
    }
  }

  void _removeAdmin(int index) {
    setState(() {
      admins.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("إعدادات الأدمن")),
      body: ListView.builder(
        itemCount: admins.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Icon(Icons.admin_panel_settings),
            title: Text(admins[index]["name"]!),
            subtitle: Text(admins[index]["phone"]!),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _removeAdmin(index),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text("إضافة مشرف جديد"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(labelText: "اسم المشرف"),
                  ),
                  TextField(
                    controller: phoneCtrl,
                    decoration: InputDecoration(labelText: "رقم الهاتف"),
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("إلغاء"),
                ),
                ElevatedButton(
                  onPressed: _addAdmin,
                  child: Text("إضافة"),
                ),
              ],
            ),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

// 🔹 صفحة إضافة عرض جديد
class AddOfferPage extends StatelessWidget {
  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController detailsCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("إضافة عرض جديد")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // صورة
            Container(
              height: 150,
              color: Colors.grey[300],
              child: Center(child: Text("إضافة صورة")),
            ),
            SizedBox(height: 10),

            // العنوان
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(labelText: "العنوان"),
            ),

            // المكونات والتفاصيل
            TextField(
              controller: detailsCtrl,
              maxLines: 4,
              decoration: InputDecoration(labelText: "المكونات والتفاصيل"),
            ),

            // السعر
            TextField(
              controller: priceCtrl,
              decoration: InputDecoration(labelText: "السعر"),
              keyboardType: TextInputType.number,
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ShareOfferPage()),
                );
              },
              child: Text("إنشاء العرض"),
            ),
          ],
        ),
      ),
    );
  }
}

// 🔹 صفحة مشاركة العرض
class ShareOfferPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("مشاركة العرض")),
      body: Center(child: Text("مشاركة مع جميع المواطنين ✅")),
    );
  }
}

class CreateCardsPage extends StatefulWidget {
  const CreateCardsPage({super.key});

  @override
  State<CreateCardsPage> createState() => _CreateCardsPageState();
}

class _CreateCardsPageState extends State<CreateCardsPage> {
  final TextEditingController _countController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// توليد كارت عشوائي من 10 أرقام
  String _generateCardNumber() {
    Random random = Random();
    String number = "";
    for (int i = 0; i < 10; i++) {
      number += random.nextInt(10).toString();
    }
    return number;
  }

  /// حفظ الكروت الجديدة في Firestore
  Future<void> _createCards() async {
    int count = int.tryParse(_countController.text) ?? 0;
    if (count > 0) {
      for (int i = 0; i < count; i++) {
        String card = _generateCardNumber();
        await _firestore.collection("cards").add({
          "cardNumber": card,
          "isUsed": false,
          "createdAt": FieldValue.serverTimestamp(),
        });
      }
      _countController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم إنشاء الكروت بنجاح ✅")),
      );
    }
  }

  /// استخدام الكارت (تحديث isUsed = true)
  Future<void> _useCard(String docId, String cardNumber) async {
    await _firestore.collection("cards").doc(docId).update({"isUsed": true});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("تم استخدام الكارت: $cardNumber ✅")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("إدارة كارتات التعبئة"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _countController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "عدد الكارتات",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _createCards,
              child: const Text("إنشاء"),
            ),
            const SizedBox(height: 20),

            /// عرض الكروت من Firestore (غير المستخدمة فقط)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection("cards")
                    .where("isUsed", isEqualTo: false)
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Text("لا توجد كارتات متاحة حالياً");
                  }

                  final cards = snapshot.data!.docs;

                  return SingleChildScrollView(
                    child: DataTable(
                      border: TableBorder.all(color: Colors.grey),
                      columns: const [
                        DataColumn(label: Text("تسلسل")),
                        DataColumn(label: Text("الكارت")),
                        DataColumn(label: Text("إجراء")),
                      ],
                      rows: List.generate(cards.length, (index) {
                        var doc = cards[index];
                        var cardNumber = doc["cardNumber"];
                        return DataRow(
                          cells: [
                            DataCell(Text((index + 1).toString())),
                            DataCell(Text(cardNumber)),
                            DataCell(
                              ElevatedButton(
                                onPressed: () =>
                                    _useCard(doc.id, cardNumber),
                                child: const Text("استخدم"),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
