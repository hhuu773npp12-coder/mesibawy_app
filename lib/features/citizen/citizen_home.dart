import 'package:flutter/material.dart';
import 'offer_details.dart'; // 🔹 استدعاء واجهة تفاصيل العرض

class CitizenHomeScreen extends StatelessWidget {
  const CitizenHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // قائمة عروض تجريبية (تأتي من قاعدة البيانات لاحقاً)
    List<Map<String, String>> offers = [
      {
        "title": "خصم 20% على طلب الطعام اليوم",
        "details": "استمتع بخصم 20% على جميع الوجبات عند الطلب عبر تطبيق المسيباوي. العرض ساري اليوم فقط!"
      },
      {
        "title": "عرض خاص: نقل مجاني داخل المسيب",
        "details": "انقل بضاعتك أو أغراضك مجاناً داخل مركز قضاء المسيب عند الحجز عبر التطبيق."
      },
      {
        "title": "تنصيب طاقة شمسية بالتقسيط",
        "details": "نوفر لك منظومات طاقة شمسية أصلية بالتقسيط المريح على 12 شهر. ضمان سنتين كامل."
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("المسيباوي"),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              // فتح الملف الشخصي
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            onPressed: () {
              // فتح المحفظة
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // فتح الإشعارات
            },
          ),
          IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () {
              // فتح واجهة طلباتي
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Container(
            color: Colors.black12,
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            child: const Text(
              "الرصيد: 0 دينار عراقي",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // 🔹 قسم العروض
          if (offers.isNotEmpty)
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: offers.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      // عند الضغط على العرض يفتح التفاصيل
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              OfferDetailsScreen(offer: offers[index]),
                        ),
                      );
                    },
                    child: Container(
                      width: 250,
                      margin: const EdgeInsets.all(8),
                      child: Card(
                        elevation: 4,
                        color: Colors.amber.shade100,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Text(
                              offers[index]["title"]!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

          // 🔹 شبكة الخدمات
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.all(16),
              children: [
                _buildServiceButton(context, "طاقة شمسية", Icons.sunny, () {}),
                _buildServiceButton(context, "كهربائي", Icons.electric_bolt, () {}),
                _buildServiceButton(context, "فني تبريد", Icons.ac_unit, () {}),
                _buildServiceButton(context, "سباك", Icons.plumbing, () {}),
                _buildServiceButton(context, "حداد", Icons.handyman, () {}),
                _buildServiceButton(context, "تكسي", Icons.local_taxi, () {}),
                _buildServiceButton(context, "تكتك", Icons.two_wheeler, () {}),
                _buildServiceButton(context, "كيا حمل", Icons.local_shipping, () {}),
                _buildServiceButton(context, "ستوتة", Icons.delivery_dining, () {}),
                _buildServiceButton(context, "خط طلاب", Icons.directions_bus, () {}),
                _buildServiceButton(context, "حملات الزيارة", Icons.mosque, () {}),
                _buildServiceButton(context, "طلب طعام", Icons.fastfood, () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceButton(
      BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: Colors.blueAccent),
              const SizedBox(height: 10),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}


class OfferDetailsScreen extends StatelessWidget {
  final Map<String, String> offer;

  const OfferDetailsScreen({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("تفاصيل العرض"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  offer["title"]!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Text(
                  offer["details"]!,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(fontSize: 16),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () {
                    // مثال: إضافة زر طلب العرض
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("تم تقديم طلب العرض")),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text("اطلب الآن"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
