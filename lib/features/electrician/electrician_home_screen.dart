
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ElectricianHomeScreen extends StatefulWidget {
  const ElectricianHomeScreen({super.key});

  @override
  State<ElectricianHomeScreen> createState() => _ElectricianHomeScreenState();
}

class _ElectricianHomeScreenState extends State<ElectricianHomeScreen> {
  bool isActive = true; // الحالة: نشط/غير نشط
  String electricianId = "electrician_1"; // 🔑 بدّلها بمعرّف الكهربائي الحالي

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("مسيباوي"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, "/profile");
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.account_balance_wallet),
                onPressed: () {
                  Navigator.pushNamed(context, "/wallet");
                },
              ),
              Positioned(
                right: 6,
                bottom: 6,
                child: Row(
                  children: [
                    Text(
                      "15000", // 🔢 اجلب الرصيد من Firestore
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const Text(" د.ع", style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.pushNamed(context, "/notifications");
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔘 زر التبديل بين نشط / غير نشط
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive ? Colors.green : Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  isActive = !isActive;
                });
                FirebaseFirestore.instance
                    .collection("electricians")
                    .doc(electricianId)
                    .update({"active": isActive});
              },
              child: Text(isActive ? "نشط" : "غير نشط"),
            ),
          ),

          const Divider(),

          // 📝 الطلبات
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("orders")
                  .where("electricianId", isEqualTo: electricianId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final orders = snapshot.data!.docs;

                if (orders.isEmpty) {
                  return const Center(child: Text("لا توجد طلبات متاحة"));
                }

                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final doc = orders[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(
                        title: Text("الطلب #${doc.id}"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("👤 الاسم: ${data["customerName"] ?? ""}"),
                            Text("📍 الموقع: ${data["location"] ?? ""}"),
                            Text("📞 الهاتف: ${data["phone"] ?? ""}"),
                          ],
                        ),
                        trailing: ElevatedButton(
                          onPressed: () {
                            _showOrderDetails(context, doc.id, data);
                          },
                          child: const Text("تفاصيل"),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(
      BuildContext context, String orderId, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("تفاصيل الطلب #$orderId"),
          content: Text(data["details"] ?? "لا توجد تفاصيل"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // 🚗 متابعة الطلب
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderTrackingScreen(orderId: orderId),
                  ),
                );
              },
              child: const Text("قبول الطلب"),
            ),
            TextButton(
              onPressed: () {
                FirebaseFirestore.instance
                    .collection("orders")
                    .doc(orderId)
                    .update({"status": "rejected"});
                Navigator.pop(context);
              },
              child: const Text("رفض"),
            ),
          ],
        );
      },
    );
  }
}

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("متابعة الطلب")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                FirebaseFirestore.instance
                    .collection("orders")
                    .doc(orderId)
                    .update({"status": "arrived"});
              },
              child: const Text("لقد وصلت إلى موقع العمل"),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () {
                FirebaseFirestore.instance
                    .collection("orders")
                    .doc(orderId)
                    .update({"status": "canceled"});
              },
              child: const Text("إلغاء الطلب"),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
  style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent),
  onPressed: () async {
    final firestore = FirebaseFirestore.instance;

    // 🔹 تحديث حالة الطلب إلى "مكتمل"
    await firestore.collection("orders").doc(orderId).update({
      "status": "completed",
    });

    // 🔹 جلب بيانات الطلب
    final orderSnap = await firestore.collection("orders").doc(orderId).get();
    final orderData = orderSnap.data();

    if (orderData != null) {
      final double orderPrice = (orderData["price"] ?? 0).toDouble();
      final String electricianId = orderData["electricianId"];

      // نسبة العمولة (مثلاً 10%)
      const double commissionRate = 0.1;
      final double commission = orderPrice * commissionRate;

      // 🔹 تحديث رصيد الكهربائي بخصم العمولة
      final electricianRef =
          firestore.collection("electricians").doc(electricianId);

      await firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(electricianRef);
        final currentBalance =
            (snapshot.data()?["balance"] ?? 0).toDouble();

        transaction.update(electricianRef, {
          "balance": currentBalance - commission,
        });
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ تم الطلب وتم خصم العمولة")),
    );
  },
  child: const Text("تم الطلب"),
),

                // ⚡ هنا يتم خصم العمولة من الكهربائي
              
           
          ],
        ),
      ),
    );
  }
}
