import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class KiaHomeScreen extends StatefulWidget {
  const KiaHomeScreen({super.key});

  @override
  State<KiaHomeScreen> createState() => _KiaHomeScreenState();
}

class _KiaHomeScreenState extends State<KiaHomeScreen> {
  bool isActive = true;
  String driverId = "kia_driver_1";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("مسيباوي - كيا حمل"),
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
                  Text("35000",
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
          IconButton(
              icon: const Icon(Icons.list_alt),
              onPressed: () => Navigator.pushNamed(context, "/orders")),
        ],
      ),
      body: Column(
        children: [
          // الحالة
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: isActive ? Colors.green : Colors.grey),
              onPressed: () {
                setState(() => isActive = !isActive);
                FirebaseFirestore.instance
                    .collection("kia_drivers")
                    .doc(driverId)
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
                  .collection("kia_orders")
                  .where("driverId", isEqualTo: driverId)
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
                        title: Text("🚛 الطلب #${doc.id}"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("👤 الاسم: ${data["customerName"] ?? ""}"),
                            Text("📞 الهاتف: ${data["phone"] ?? ""}"),
                            Text("📍 الانطلاق: ${data["from"] ?? ""}"),
                            Text("🏁 الوجهة: ${data["to"] ?? ""}"),
                            Text("💰 السعر: ${data["price"] ?? ""} د.ع"),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check_circle,
                                  color: Colors.green),
                              onPressed: () {
                                _acceptOrder(context, doc.id, data);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel,
                                  color: Colors.redAccent),
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection("kia_orders")
                                    .doc(doc.id)
                                    .update({"status": "rejected"});
                              },
                            ),
                          ],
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

  void _acceptOrder(BuildContext ctx, String orderId, Map<String, dynamic> data) {
    Navigator.push(
        ctx,
        MaterialPageRoute(
            builder: (_) =>
                KiaOrderTrackingScreen(orderId: orderId, data: data)));
  }
}

class KiaOrderTrackingScreen extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic> data;
  const KiaOrderTrackingScreen(
      {super.key, required this.orderId, required this.data});

  @override
  State<KiaOrderTrackingScreen> createState() =>
      _KiaOrderTrackingScreenState();
}

class _KiaOrderTrackingScreenState extends State<KiaOrderTrackingScreen> {
  bool reachedCustomer = false;
  bool tripStarted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("متابعة الرحلة")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          if (!reachedCustomer)
            ElevatedButton(
                onPressed: () {
                  setState(() => reachedCustomer = true);
                  FirebaseFirestore.instance
                      .collection("kia_orders")
                      .doc(widget.orderId)
                      .update({"status": "arrived_customer"});
                },
                child: const Text("تم الوصول الى موقع الزبون")),
          if (reachedCustomer && !tripStarted)
            ElevatedButton(
                onPressed: () {
                  setState(() => tripStarted = true);
                  FirebaseFirestore.instance
                      .collection("kia_orders")
                      .doc(widget.orderId)
                      .update({"status": "trip_started"});
                },
                child: const Text("بدأ الرحلة")),
          if (tripStarted)
            ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  FirebaseFirestore.instance
                      .collection("kia_orders")
                      .doc(widget.orderId)
                      .update({"status": "canceled"});
                  Navigator.pop(context);
                },
                child: const Text("إلغاء الرحلة")),
          if (tripStarted)
            ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  final fs = FirebaseFirestore.instance;
                  await fs.collection("kia_orders").doc(widget.orderId).update({
                    "status": "completed",
                  });
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("✅ تمت الرحلة وتم خصم العمولة")));
                  Navigator.pop(context);
                },
                child: const Text("تمت الرحلة")),
        ]),
      ),
    );
  }
}
