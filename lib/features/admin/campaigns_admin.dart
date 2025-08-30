import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CampaignsAdminScreen extends StatelessWidget {
  const CampaignsAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("لوحة التحكم - الحملات"),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddCampaignScreen()),
          );
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("campaigns")
            .orderBy("date")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final campaigns = snapshot.data!.docs;

          if (campaigns.isEmpty) {
            return const Center(child: Text("لا توجد حملات مضافة بعد"));
          }

          return ListView.builder(
            itemCount: campaigns.length,
            itemBuilder: (context, index) {
              final doc = campaigns[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  title: Text(data["title"] ?? "حملة"),
                  subtitle: Text(
                    "🚐 ${data["carType"]} | 🪑 ${data["remainingSeats"]} مقعد | 💰 ${data["price"]} د.ع",
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddCampaignScreen(
                                campaignId: doc.id,
                                existingData: data,
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection("campaigns")
                              .doc(doc.id)
                              .delete();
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
    );
  }
}

class AddCampaignScreen extends StatefulWidget {
  final String? campaignId;
  final Map<String, dynamic>? existingData;

  const AddCampaignScreen({super.key, this.campaignId, this.existingData});

  @override
  State<AddCampaignScreen> createState() => _AddCampaignScreenState();
}

class _AddCampaignScreenState extends State<AddCampaignScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController carTypeController = TextEditingController();
  final TextEditingController seatsController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      titleController.text = widget.existingData!["title"] ?? "";
      carTypeController.text = widget.existingData!["carType"] ?? "";
      seatsController.text =
          (widget.existingData!["remainingSeats"] ?? "").toString();
      dateController.text = widget.existingData!["date"] ?? "";
      timeController.text = widget.existingData!["time"] ?? "";
      priceController.text =
          (widget.existingData!["price"] ?? "").toString();
    }
  }

  Future<void> saveCampaign() async {
    if (_formKey.currentState!.validate()) {
      final campaignData = {
        "title": titleController.text,
        "carType": carTypeController.text,
        "remainingSeats": int.tryParse(seatsController.text) ?? 0,
        "date": dateController.text,
        "time": timeController.text,
        "price": int.tryParse(priceController.text) ?? 0,
      };

      final campaignsRef = FirebaseFirestore.instance.collection("campaigns");

      if (widget.campaignId == null) {
        await campaignsRef.add(campaignData);
      } else {
        await campaignsRef.doc(widget.campaignId).update(campaignData);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.campaignId == null
            ? "إضافة حملة جديدة"
            : "تعديل بيانات الحملة"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "عنوان الحملة"),
                validator: (value) =>
                    value!.isEmpty ? "الرجاء إدخال عنوان الحملة" : null,
              ),
              TextFormField(
                controller: carTypeController,
                decoration: const InputDecoration(labelText: "نوع السيارة"),
                validator: (value) =>
                    value!.isEmpty ? "الرجاء إدخال نوع السيارة" : null,
              ),
              TextFormField(
                controller: seatsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "عدد المقاعد"),
              ),
              TextFormField(
                controller: dateController,
                decoration: const InputDecoration(labelText: "تاريخ الانطلاق"),
              ),
              TextFormField(
                controller: timeController,
                decoration: const InputDecoration(labelText: "الوقت"),
              ),
              TextFormField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "السعر للفرد"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: saveCampaign,
                child: Text(widget.campaignId == null
                    ? "إضافة الحملة"
                    : "حفظ التغييرات"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
