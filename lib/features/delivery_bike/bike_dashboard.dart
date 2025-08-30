
import 'package:flutter/material.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double driverBalance = 25000; // رصيد صاحب الدراجة (يتم تحديثه من قاعدة البيانات)
    List<Map<String, dynamic>> orders = [
      {
        "name": "أحمد علي",
        "phone": "07701234567",
        "location": "بغداد - الكرادة",
        "restaurant": "مطعم الأمل",
        "price": 15000,
      },
      {
        "name": "سارة محمد",
        "phone": "07709876543",
        "location": "بغداد - المنصور",
        "restaurant": "مطعم القمر",
        "price": 20000,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("مسيباوي", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔹 الشريط العلوي (الملف الشخصي، المحفظة، الرصيد، الإشعارات، الطلبات)
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.blue.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  icon: const Icon(Icons.person, size: 30),
                  onPressed: () {
                    Navigator.pushNamed(context, "/profile");
                  },
                ),
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.account_balance_wallet, size: 30),
                      onPressed: () {
                        Navigator.pushNamed(context, "/wallet");
                      },
                    ),
                    Text("$driverBalance د.ع",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.notifications, size: 30),
                  onPressed: () {
                    Navigator.pushNamed(context, "/notifications");
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.list_alt, size: 30),
                  onPressed: () {
                    Navigator.pushNamed(context, "/orders_history");
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 🔹 قائمة الطلبات الجديدة
          Expanded(
            child: ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                var order = orders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("الاسم: ${order["name"]}",
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text("الهاتف: ${order["phone"]}"),
                        Text("الموقع: ${order["location"]}"),
                        Text("المطعم: ${order["restaurant"]}"),
                        Text("السعر: ${order["price"]} د.ع",
                            style: const TextStyle(color: Colors.green)),

                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          OrderTrackingScreen(order: order)),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green),
                              child: const Text("موافقة"),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                // حذف الطلب من القائمة (رفض)
                                orders.removeAt(index);
                                (context as Element).markNeedsBuild();
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red),
                              child: const Text("رفض"),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ✅ واجهة متابعة الطلب
class OrderTrackingScreen extends StatefulWidget {
  final Map<String, dynamic> order;
  const OrderTrackingScreen({super.key, required this.order});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  int step = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("متابعة الطلب")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔹 معلومات الطلب
            Text("الطلب من مطعم: ${widget.order["restaurant"]}",
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text("إلى: ${widget.order["location"]}"),
            Text("صاحب الطلب: ${widget.order["name"]} - ${widget.order["phone"]}"),
            Text("المبلغ: ${widget.order["price"]} د.ع"),

            const SizedBox(height: 20),

            // 🔹 خطوات الطلب
            Stepper(
              currentStep: step,
              onStepContinue: () {
                if (step < 3) {
                  setState(() => step++);
                  // 🔔 هنا ترسل إشعار للمواطن عبر Firebase
                }
              },
              steps: const [
                Step(title: Text("تم الوصول إلى المطعم"), content: SizedBox.shrink()),
                Step(title: Text("تم استلام الوجبة"), content: SizedBox.shrink()),
                Step(title: Text("تم الوصول إلى المواطن"), content: SizedBox.shrink()),
                Step(title: Text("تم تسليم الطلب"), content: SizedBox.shrink()),
              ],
            ),

            const Spacer(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
  onPressed: () {
    double orderPrice = widget.order["price"].toDouble();
    double commission = orderPrice * 0.10; // 10% عمولة

    // ✅ تحويل العمولة فقط إلى محفظة المالك
    // محفظة المالك ثابتة (owner_wallet)
    // FirebaseFirestore.instance.collection("wallets").doc("owner_wallet").update({
    //   "balance": FieldValue.increment(commission),
    // });

    // 🔔 إشعار المواطن أن الطلب اكتمل
    // sendNotificationToUser(widget.order["userId"], "تم تسليم طلبك بنجاح");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("تم استقطاع عمولة $commission د.ع لصالح المالك")),
    );

    Navigator.pop(context);
  },
  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
  child: const Text("تم الطلب"),
),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text("إلغاء الطلب"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
