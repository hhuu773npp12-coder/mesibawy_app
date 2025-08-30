
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


void main() {
  runApp(RestaurantOwnerApp());
}

class RestaurantOwnerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مسيباوي',
      theme: ThemeData(primarySwatch: Colors.green, fontFamily: 'Arial'),
      home: RestaurantOwnerDashboard(),
    );
  }
}

class RestaurantOwnerDashboard extends StatefulWidget {
  @override
  _RestaurantOwnerDashboardState createState() =>
      _RestaurantOwnerDashboardState();
}

class _RestaurantOwnerDashboardState extends State<RestaurantOwnerDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    WalletPage(),
    OrdersPage(),
    AddOfferPage(),
    NotificationsPage(),
    ProfilePage(),
  ];

  void _onIconTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("مسيباوي"),
        centerTitle: true,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onIconTapped,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: "المحفظة"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "الطلبات"),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: "إضافة عروض"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "الإشعارات"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "الملف الشخصي"),
        ],
      ),
    );
  }
}

/// --- صفحة المحفظة ---
class WalletPage extends StatelessWidget {
  final List<Map<String, dynamic>> orders = [
    {"id": "001", "amount": 15000, "date": "2025-08-27"},
    {"id": "002", "amount": 20000, "date": "2025-08-26"},
  ];

  @override
  Widget build(BuildContext context) {
    int total = orders.fold(0, (sum, item) => sum + item["amount"]);

    return Column(
      children: [
        Expanded(
          child: ListView(
            children: orders.map((order) {
              return ListTile(
                title: Text("طلب رقم: ${order["id"]}"),
                subtitle: Text("التاريخ: ${order["date"]}"),
                trailing: Text("${order["amount"]} د.ع"),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text("المجموع: $total د.ع",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton(
                onPressed: () {
                  // هنا كود حذف السجلات بعد الدفع
                },
                child: Text("تم دفع المبلغ"),
              )
            ],
          ),
        )
      ],
    );
  }
}

/// --- صفحة الطلبات ---
class OrdersPage extends StatelessWidget {
  final List<Map<String, dynamic>> foodOrders = [
    {"id": "A101", "title": "طلب طعام", "item": "بيتزا", "price": 12000, "customer": "علي"},
    {"id": "A102", "title": "طلب طعام", "item": "برغر", "price": 8000, "customer": "سارة"},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: foodOrders.map((order) {
        return Card(
          margin: EdgeInsets.all(10),
          child: ListTile(
            title: Text("${order["title"]} - رقم ${order["id"]}"),
            subtitle: Text("العرض: ${order["item"]} | السعر: ${order["price"]} د.ع\nالزبون: ${order["customer"]}"),
            trailing: Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => OrderTrackingPage(orderId: order["id"])),
                    );
                  },
                  child: Text("موافق"),
                ),
                ElevatedButton(
                  onPressed: () {
                    // حذف الطلب
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: Text("رفض"),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// --- متابعة الطلب ---
class OrderTrackingPage extends StatefulWidget {
  final String orderId;

  OrderTrackingPage({required this.orderId});

  @override
  _OrderTrackingPageState createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  int _status = 0;

  final List<String> steps = [
    "قيد التجهيز",
    "تم التجهيز",
    "تم تسليم الطلب الى السائق",
    "تم الطلب"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("متابعة الطلب ${widget.orderId}")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: steps.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Icon(
                    index <= _status ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: index <= _status ? Colors.green : Colors.grey,
                  ),
                  title: Text(steps[index]),
                  onTap: () {
                    setState(() {
                      _status = index;
                    });
                  },
                );
              },
            ),
          ),
          if (_status == steps.length - 1)
            ElevatedButton(
              onPressed: () {
                // هنا نضيف السعر الى المحفظة
              },
              child: Text("إضافة المبلغ إلى المحفظة"),
            )
        ],
      ),
    );
  }
}



class AddOfferPage extends StatelessWidget {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          Text("إضافة عرض جديد",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: "اسم العرض"),
          ),
          SizedBox(height: 10),
          TextField(
            controller: priceController,
            decoration: InputDecoration(labelText: "السعر"),
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 10),
          TextField(
            controller: detailsController,
            decoration: InputDecoration(labelText: "التفاصيل"),
            maxLines: 3,
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              String name = nameController.text;
              String price = priceController.text;
              String details = detailsController.text;

              if (name.isNotEmpty && price.isNotEmpty && details.isNotEmpty) {
                await FirebaseFirestore.instance.collection("offers").add({
                  "name": name,
                  "price": int.parse(price),
                  "details": details,
                  "createdAt": FieldValue.serverTimestamp(),
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("تم إنشاء العرض وإرساله للمواطنين")),
                );

                nameController.clear();
                priceController.clear();
                detailsController.clear();
              }
            },
            child: Text("إضافة العرض"),
          ),
        ],
      ),
    );
  }
}


