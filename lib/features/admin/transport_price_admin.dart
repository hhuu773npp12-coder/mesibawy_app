import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TransportPriceAdminScreen extends StatefulWidget {
  const TransportPriceAdminScreen({super.key});

  @override
  State<TransportPriceAdminScreen> createState() =>
      _TransportPriceAdminScreenState();
}

class _TransportPriceAdminScreenState
    extends State<TransportPriceAdminScreen> {
  final TextEditingController priceController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCurrentPrice();
  }

  Future<void> fetchCurrentPrice() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection("settings")
          .doc("transport_prices")
          .get();

      if (snapshot.exists) {
        final price = snapshot.data()?["price_per_day"]?.toString() ?? "3000";
        priceController.text = price;
      } else {
        priceController.text = "3000";
      }
    } catch (e) {
      priceController.text = "3000";
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> updatePrice() async {
    final newPrice = double.tryParse(priceController.text) ?? 3000;

    await FirebaseFirestore.instance
        .collection("settings")
        .doc("transport_prices")
        .set({
      "price_per_day": newPrice,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("تم تحديث السعر بنجاح ✅")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("لوحة التحكم - أسعار النقل"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    "السعر الأساسي لكل طالب في اليوم:",
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "السعر (د.ع)",
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text("حفظ التغييرات"),
                    onPressed: updatePrice,
                  ),
                ],
              ),
            ),
    );
  }
}
