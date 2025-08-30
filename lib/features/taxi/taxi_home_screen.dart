import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TaxiHomeScreen extends StatefulWidget {
  const TaxiHomeScreen({super.key});

  @override
  State<TaxiHomeScreen> createState() => _TaxiHomeScreenState();
}

class _TaxiHomeScreenState extends State<TaxiHomeScreen> {
  bool isActive = true;
  String driverId = "taxi_driver_1"; // معرف السائق الحالي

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
          // زر الحالة
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: isActive ? Colors.green : Colors.grey),
              onPressed: () {
                setState(() => isActive = !isActive);
                FirebaseFirestore.instance
                    .collection("taxi_drivers")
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
                  .collection("taxi_orders")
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
                        title: Text("🚖 الطلب #${doc.id}"),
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
                                    .collection("taxi_orders")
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
                TaxiOrderTrackingScreen(orderId: orderId, data: data)));
  }
}

class TaxiOrderTrackingScreen extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic> data;
  const TaxiOrderTrackingScreen(
      {super.key, required this.orderId, required this.data});

  @override
  State<TaxiOrderTrackingScreen> createState() =>
      _TaxiOrderTrackingScreenState();
}

class _TaxiOrderTrackingScreenState extends State<TaxiOrderTrackingScreen> {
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
                      .collection("taxi_orders")
                      .doc(widget.orderId)
                      .update({"status": "arrived_customer"});
                },
                child: const Text("تم الوصول الى موقع الزبون")),
          if (reachedCustomer && !tripStarted)
            ElevatedButton(
                onPressed: () {
                  setState(() => tripStarted = true);
                  FirebaseFirestore.instance
                      .collection("taxi_orders")
                      .doc(widget.orderId)
                      .update({"status": "trip_started"});
                },
                child: const Text("بدأ الرحلة")),
          if (tripStarted)
            ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  FirebaseFirestore.instance
                      .collection("taxi_orders")
                      .doc(widget.orderId)
                      .update({"status": "canceled"});
                  Navigator.pop(context);
                },
                child: const Text("إلغاء الرحلة")),
          if (tripStarted)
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
        ]),
      ),
    );
  }
}
