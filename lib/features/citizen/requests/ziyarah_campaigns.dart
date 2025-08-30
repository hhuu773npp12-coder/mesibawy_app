import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ZiyaraCampaignsScreen extends StatelessWidget {
  const ZiyaraCampaignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("حملات زيارة المراقد المقدسة"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("campaigns")
            .orderBy("date")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "لا توجد حملات اليوم",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final campaigns = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: campaigns.length,
            itemBuilder: (context, index) {
              final data = campaigns[index].data() as Map<String, dynamic>;
              return CampaignCard(
                id: campaigns[index].id,
                title: data["title"] ?? "حملة",
                carType: data["carType"] ?? "غير محدد",
                remainingSeats: data["remainingSeats"] ?? 0,
                date: data["date"] ?? "",
                time: data["time"] ?? "",
                price: data["price"] ?? 0,
              );
            },
          );
        },
      ),
    );
  }
}

class CampaignCard extends StatelessWidget {
  final String id;
  final String title;
  final String carType;
  final int remainingSeats;
  final String date;
  final String time;
  final int price;

  const CampaignCard({
    super.key,
    required this.id,
    required this.title,
    required this.carType,
    required this.remainingSeats,
    required this.date,
    required this.time,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("🚐 نوع السيارة: $carType"),
            Text("🪑 المقاعد المتبقية: $remainingSeats"),
            Text("⏰ موعد الانطلاق: $date - $time"),
            Text("💰 سعر الفرد: $price د.ع"),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: remainingSeats > 0
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CampaignBookingScreen(
                            campaignId: id,
                            title: title,
                            price: price,
                          ),
                        ),
                      );
                    }
                  : null,
              child: const Text("حجز مقعد الآن"),
            ),
          ],
        ),
      ),
    );
  }
}

class CampaignBookingScreen extends StatefulWidget {
  final String campaignId;
  final String title;
  final int price;

  const CampaignBookingScreen({
    super.key,
    required this.campaignId,
    required this.title,
    required this.price,
  });

  @override
  State<CampaignBookingScreen> createState() => _CampaignBookingScreenState();
}

class _CampaignBookingScreenState extends State<CampaignBookingScreen> {
  final TextEditingController seatCountController = TextEditingController();
  String? location;

  Future<void> confirmBooking() async {
    final seats = int.tryParse(seatCountController.text) ?? 1;

    await FirebaseFirestore.instance
        .collection("campaigns")
        .doc(widget.campaignId)
        .collection("bookings")
        .add({
      "location": location ?? "لم يحدد",
      "seats": seats,
      "timestamp": FieldValue.serverTimestamp(),
    });

    // تقليل المقاعد المتبقية
    final campaignRef =
        FirebaseFirestore.instance.collection("campaigns").doc(widget.campaignId);
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(campaignRef);
      final remaining = snapshot["remainingSeats"] ?? 0;
      transaction.update(campaignRef, {
        "remainingSeats": remaining - seats,
      });
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const CampaignSubmittedScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("حجز ${widget.title}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("حدد موقعك:"),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.location_on),
              label: const Text("تحديد الموقع"),
              onPressed: () {
                setState(() {
                  location = "📍 موقع المستخدم"; // مؤقتاً
                });
              },
            ),
            if (location != null) Text(location!),
            const SizedBox(height: 16),
            TextField(
              controller: seatCountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "عدد المقاعد",
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: confirmBooking,
                child: const Text("تأكيد الحجز"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CampaignSubmittedScreen extends StatelessWidget {
  const CampaignSubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("تم إرسال الطلب"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
        ),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            "✅ تم إرسال طلبك إلى المشرفين.\nسوف يتم الاتصال بك لتأكيد الحجز.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
