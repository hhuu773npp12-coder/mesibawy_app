import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BlacksmithHomeScreen extends StatefulWidget {
  const BlacksmithHomeScreen({super.key});

  @override
  State<BlacksmithHomeScreen> createState() => _BlacksmithHomeScreenState();
}

class _BlacksmithHomeScreenState extends State<BlacksmithHomeScreen> {
  bool isActive = true;
  String blacksmithId = "blacksmith_1"; // معرف الحداد الحالي

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("مسيباوي"),
        actions: [
          IconButton(
              icon: const Icon(Icons.person),
              onPressed: () => Navigator.pushNamed(context, "/profile")),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                  icon: const Icon(Icons.account_balance_wallet),
                  onPressed: () => Navigator.pushNamed(context, "/wallet")),
              Positioned(
                right: 6,
                bottom: 6,
                child: Row(children: const [
                  Text("20000",
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  Text(" د.ع", style: TextStyle(fontSize: 12)),
                ]),
              ),
            ],
          ),
          IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () => Navigator.pushNamed(context, "/notifications")),
        ],
      ),
      body: Column(
        children: [
          // زر الحالة
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: isActive ? Colors.green : Colors.grey),
              onPressed: () {
                setState(() => isActive = !isActive);
                FirebaseFirestore.instance
                    .collection("blacksmiths")
                    .doc(blacksmithId)
                    .update({"active": isActive});
              },
              child: Text(isActive ? "نشط" : "غير نشط"),
            ),
          ),
          const Divider(),
          // الطلبات
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("blacksmith_orders")
                  .where("blacksmithId", isEqualTo: blacksmithId)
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
                  itemBuilder: (context, i) {
                    final doc = orders[i];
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
                            onPressed: () => _showOrderDetails(
                                context, doc.id, data, "blacksmith_orders", "blacksmiths"),
                            child: const Text("تفاصيل")),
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

  void _showOrderDetails(BuildContext ctx, String orderId,
      Map<String, dynamic> data, String orderCol, String workerCol) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text("تفاصيل الطلب #$orderId"),
        content: Text(data["details"] ?? "لا توجد تفاصيل"),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                    ctx,
                    MaterialPageRoute(
                        builder: (_) =>
                            BlacksmithOrderTrackingScreen(orderId: orderId)));
              },
              child: const Text("قبول")),
          TextButton(
              onPressed: () {
                FirebaseFirestore.instance
                    .collection(orderCol)
                    .doc(orderId)
                    .update({"status": "rejected"});
                Navigator.pop(ctx);
              },
              child: const Text("رفض")),
        ],
      ),
    );
  }
}

class BlacksmithOrderTrackingScreen extends StatelessWidget {
  final String orderId;
  const BlacksmithOrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("متابعة الطلب")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          ElevatedButton(
              onPressed: () {
                FirebaseFirestore.instance
                    .collection("blacksmith_orders")
                    .doc(orderId)
                    .update({"status": "arrived"});
              },
              child: const Text("لقد وصلت")),
          const SizedBox(height: 12),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () {
                FirebaseFirestore.instance
                    .collection("blacksmith_orders")
                    .doc(orderId)
                    .update({"status": "canceled"});
              },
              child: const Text("إلغاء")),
          const SizedBox(height: 12),
          ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent),
              onPressed: () async {
                final fs = FirebaseFirestore.instance;
                await fs.collection("blacksmith_orders").doc(orderId).update({
                  "status": "completed",
                });
                final snap =
                    await fs.collection("blacksmith_orders").doc(orderId).get();
                final data = snap.data();
                if (data != null) {
                  final price = (data["price"] ?? 0).toDouble();
                  final id = data["blacksmithId"];
                  const rate = 0.1;
                  final comm = price * rate;
                  final ref = fs.collection("blacksmiths").doc(id);
                  await fs.runTransaction((t) async {
                    final s = await t.get(ref);
                    final bal = (s.data()?["balance"] ?? 0).toDouble();
                    t.update(ref, {"balance": bal - comm});
                  });
                }
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("✅ تم الطلب وتم خصم العمولة")));
              },
              child: const Text("تم الطلب")),
        ]),
      ),
    );
  }
}
