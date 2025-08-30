import 'package:flutter/material.dart';
import 'dart:math';

// واجهة الأدمن الرئيسية
class AdminHomePage extends StatefulWidget {
  @override
  _AdminHomePageState createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _selectedIndex = 0;

  final List<String> _tabs = [
    "الطلبات",
    "إنشاء حملات",
    "ضبط الخطوط",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("مسيباوي"),
        actions: [
          // أيقونة الملف الشخصي
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfilePage()),
              );
            },
          ),
          // أيقونة المحفظة مع الرصيد
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.account_balance_wallet),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => WalletPage()),
                  );
                },
              ),
              Text("15000 د.ع"), // مثال رصيد
            ],
          ),
          // أيقونة الإشعارات
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NotificationsPage()),
              );
            },
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        items: _tabs
            .map((title) => BottomNavigationBarItem(
                  icon: Icon(Icons.circle),
                  label: title,
                ))
            .toList(),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildOrders();
      case 1:
        return _buildCampaigns();
      case 2:
        return _buildTransportLines();
      default:
        return Center(child: Text("غير متاح"));
    }
  }

  // الطلبات
  Widget _buildOrders() {
    return Center(child: Text("قائمة الطلبات هنا"));
  }

  // إنشاء حملات
 // صفحة الحملات
class CampaignsPage extends StatefulWidget {
  @override
  _CampaignsPageState createState() => _CampaignsPageState();
}

class _CampaignsPageState extends State<CampaignsPage> {
  List<Map<String, dynamic>> campaigns = [];

  void _addCampaign() {
    String title = "";
    int count = 0;
    int price = 0;
    DateTime? date;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("إضافة حملة جديدة"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(labelText: "عنوان الوجهة"),
                  onChanged: (val) => title = val,
                ),
                TextField(
                  decoration: InputDecoration(labelText: "العدد المطلوب"),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => count = int.tryParse(val) ?? 0,
                ),
                TextField(
                  decoration: InputDecoration(labelText: "سعر الفرد (د.ع)"),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => price = int.tryParse(val) ?? 0,
                ),
                ElevatedButton(
                  child: Text("اختيار موعد الانطلاق"),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        date = picked;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: Text("إلغاء"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: Text("تأكيد"),
              onPressed: () {
                if (title.isNotEmpty && count > 0 && price > 0 && date != null) {
                  setState(() {
                    campaigns.add({
                      "title": title,
                      "count": count,
                      "price": price,
                      "date": date,
                      "registered": 0,
                    });
                  });
                  Navigator.pop(context);
                  // مباشرة يعتبر مشترك مع المواطنين
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("تمت مشاركة الحملة مع المواطنين ✅")),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _registerPerson(int index) {
    setState(() {
      if (campaigns[index]["registered"] < campaigns[index]["count"]) {
        campaigns[index]["registered"]++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: campaigns.isEmpty
          ? Center(child: Text("لا توجد حملات حالياً"))
          : ListView.builder(
              itemCount: campaigns.length,
              itemBuilder: (context, index) {
                final campaign = campaigns[index];
                bool isFull = campaign["registered"] >= campaign["count"];
                return Card(
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    title: Text("زيارة: ${campaign["title"]}"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("عدد المسجلين: ${campaign["registered"]}/${campaign["count"]}"),
                        Text("سعر الفرد: ${campaign["price"]} د.ع"),
                        Text("موعد الانطلاق: ${campaign["date"]}"),
                      ],
                    ),
                    trailing: isFull
                        ? ElevatedButton(
                            child: Text("مشاركة مع صاحب السيارة"),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("تمت المشاركة مع أصحاب السيارات ✅")),
                              );
                            },
                          )
                        : null, // ما يظهر زر إلا لما يكتمل العدد
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCampaign,
        child: Icon(Icons.add),
      ),
    );
  }
}

  // ضبط الخطوط


/// نموذج بيانات الطالب (يجي من واجهة المواطن)
class StudentRequest {
  final String name;
  final String phone;
  final String school;
  final double latitude;
  final double longitude;

  StudentRequest({
    required this.name,
    required this.phone,
    required this.school,
    required this.latitude,
    required this.longitude,
  });
}

/// قائمة الطلبات (تيجي من واجهة ثانية)
List<StudentRequest> requests = [];

/// نموذج بيانات المدرسة مع احداثياتها
class School {
  final String name;
  final double latitude;
  final double longitude;

  School(this.name, this.latitude, this.longitude);
}

/// قائمة المدارس وإحداثياتها
List<School> schools = [
  School("مدرسة النهضة", 32.000, 44.350),
  School("مدرسة المستقبل", 32.010, 44.360),
  School("مدرسة الفرات", 32.020, 44.340),
];

/// دالة لحساب المسافة بين إحداثيين (كيلومتر)
double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const R = 6371; // نصف قطر الأرض بالكيلومتر
  double dLat = (lat2 - lat1) * pi / 180;
  double dLon = (lon2 - lon1) * pi / 180;
  double a = sin(dLat / 2) * sin(dLat / 2) +
      cos(lat1 * pi / 180) * cos(lat2 * pi / 180) *
          sin(dLon / 2) * sin(dLon / 2);
  double c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return R * c;
}

/// ======================
/// واجهة الأدمن لضبط خطوط النقل
/// ======================
class AdminLineControlPage extends StatelessWidget {
  // تقسيم الطلاب حسب المدرسة
  Map<String, List<StudentRequest>> groupBySchool() {
    Map<String, List<StudentRequest>> grouped = {};

    for (var req in requests) {
      if (!grouped.containsKey(req.school)) {
        grouped[req.school] = [];
      }
      grouped[req.school]!.add(req);
    }

    // ترتيب الطلاب داخل كل مدرسة حسب قربهم من المدرسة نفسها
    grouped.forEach((schoolName, list) {
      final school = schools.firstWhere(
        (s) => s.name == schoolName,
        orElse: () => School(schoolName, 32.0, 44.0), // افتراضي
      );

      list.sort((a, b) {
        double distA =
            calculateDistance(a.latitude, a.longitude, school.latitude, school.longitude);
        double distB =
            calculateDistance(b.latitude, b.longitude, school.latitude, school.longitude);
        return distA.compareTo(distB);
      });
    });

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final groupedRequests = groupBySchool();

    return Scaffold(
      appBar: AppBar(title: Text("ضبط خطوط النقل")),
      body: groupedRequests.isEmpty
          ? Center(child: Text("لا توجد طلبات"))
          : ListView(
              children: groupedRequests.entries.map((entry) {
                final schoolName = entry.key;
                final students = entry.value;

                // تقسيم كل 12 طالب في جدول
                List<Widget> tables = [];
                for (int i = 0; i < students.length; i += 12) {
                  final batch = students.skip(i).take(12).toList();
                  tables.add(
                    Card(
                      margin: EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              "مدرسة: $schoolName",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataTable(
                            columns: [
                              DataColumn(label: Text("الاسم")),
                              DataColumn(label: Text("الهاتف")),
                              DataColumn(label: Text("Latitude")),
                              DataColumn(label: Text("Longitude")),
                            ],
                            rows: batch
                                .map((s) => DataRow(cells: [
                                      DataCell(Text(s.name)),
                                      DataCell(Text(s.phone)),
                                      DataCell(Text(s.latitude.toStringAsFixed(4))),
                                      DataCell(Text(s.longitude.toStringAsFixed(4))),
                                    ]))
                                .toList(),
                          ),
                          Center(
                            child: ElevatedButton(
                              onPressed: () {
                                // مشاركة الخط مع صاحب العربة
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("تمت مشاركة الخط مع صاحب العربة")),
                                );
                              },
                              child: Text("مشاركة مع صاحب العربة"),
                            ),
                          ),
                          SizedBox(height: 10),
                        ],
                      ),
                    ),
                  );
                }

                return Column(children: tables);
              }).toList(),
            ),
    );
  }
}

  }
}

// ملاحظات: 
// - أنت عندك الكود الخاص بـ ProfilePage / WalletPage / NotificationsPage
//   لذلك وضعتهم كصفحات جاهزة تستدعيهم بالـ Navigator.
// - يمكنك تعديل الرصيد ليكون متغير ديناميكي بدل النص الثابت.

