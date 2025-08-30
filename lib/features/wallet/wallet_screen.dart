import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WalletPage extends StatefulWidget {
  @override
  _WalletPageState createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  String currentTab = "deposit"; // deposit | history
  TextEditingController cardController = TextEditingController();
  final user = FirebaseAuth.instance.currentUser;

  Future<void> deposit() async {
    String cardNumber = cardController.text.trim();

    if (cardNumber.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("الرجاء إدخال رقم بطاقة صحيح (10 أرقام)")),
      );
      return;
    }

    var cardRef = FirebaseFirestore.instance.collection("cards").doc(cardNumber);
    var cardSnap = await cardRef.get();

    if (!cardSnap.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("البطاقة غير موجودة")),
      );
      return;
    }

    if (cardSnap['used'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("البطاقة مستخدمة بالفعل")),
      );
      return;
    }

    var walletRef = FirebaseFirestore.instance.collection("wallets").doc(user!.uid);
    var walletSnap = await walletRef.get();

    int balance = 0;
    if (walletSnap.exists) {
      balance = walletSnap['balance'];
    }

    await walletRef.set({
      "balance": balance + 10000,
    });

    await walletRef.collection("history").add({
      "cardNumber": cardNumber,
      "amount": 10000,
      "date": DateTime.now(),
    });

    await cardRef.update({"used": true});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("تم الإيداع بنجاح ✅")),
    );

    cardController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("محفظتي")),
      body: Column(
        children: [
          // ✅ عرض الرصيد المباشر
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection("wallets")
                .doc(user!.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return SizedBox();
              var data = snapshot.data;
              int balance = data != null && data.exists ? data['balance'] : 0;
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  "الرصيد الحالي: $balance د.ع",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              );
            },
          ),

          Divider(),

          // Tabs
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => setState(() => currentTab = "deposit"),
                child: Text("إيداع الرصيد"),
              ),
              TextButton(
                onPressed: () => setState(() => currentTab = "history"),
                child: Text("السجل"),
              ),
            ],
          ),

          Divider(),

          // محتوى التبويبات
          Expanded(
            child: currentTab == "deposit"
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text("الرجاء إدخال رقم البطاقة"),
                        TextField(
                          controller: cardController,
                          maxLength: 10,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: "XXXXXXXXXX",
                          ),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: deposit,
                          child: Text("تأكيد"),
                        ),
                      ],
                    ),
                  )
                : StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("wallets")
                        .doc(user!.uid)
                        .collection("history")
                        .orderBy("date", descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

                      var docs = snapshot.data!.docs;
                      if (docs.isEmpty) return Center(child: Text("لا يوجد سجل إيداع"));

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          var data = docs[index];
                          return ListTile(
                            title: Text("إيداع: ${data['amount']} د.ع"),
                            subtitle: Text("الكارت: ${data['cardNumber']}"),
                            trailing: Text(
                              "${(data['date'] as Timestamp).toDate()}",
                              style: TextStyle(fontSize: 12),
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
}
