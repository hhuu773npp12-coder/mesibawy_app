import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RequestStudentTransportScreen extends StatefulWidget {
  const RequestStudentTransportScreen({super.key});

  @override
  State<RequestStudentTransportScreen> createState() =>
      _RequestStudentTransportScreenState();
}

class _RequestStudentTransportScreenState
    extends State<RequestStudentTransportScreen> {
  final TextEditingController parentNameController = TextEditingController();
  final TextEditingController parentPhoneController = TextEditingController();
  final TextEditingController studentsCountController = TextEditingController();

  List<TextEditingController> studentNameControllers = [];
  List<String> studentGender = [];

  int studentsCount = 0;

  double basePricePerDay = 0; // السعر الأساسي للطالب الواحد (من Firestore)
  double pricePerDay = 0;
  double pricePerWeek = 0;
  double pricePerMonth = 0;

  bool isLoadingPrice = true;

  @override
  void initState() {
    super.initState();
    fetchBasePrice();
  }

  Future<void> fetchBasePrice() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection("settings")
          .doc("transport_prices")
          .get();

      if (snapshot.exists) {
        setState(() {
          basePricePerDay = snapshot.data()?["price_per_day"]?.toDouble() ?? 3000;
          isLoadingPrice = false;
          calculatePrice();
        });
      } else {
        setState(() {
          basePricePerDay = 3000; // قيمة افتراضية لو ما موجودة
          isLoadingPrice = false;
        });
      }
    } catch (e) {
      setState(() {
        basePricePerDay = 3000;
        isLoadingPrice = false;
      });
    }
  }

  void updateStudentsFields(String value) {
    final count = int.tryParse(value) ?? 0;
    setState(() {
      studentsCount = count;
      studentNameControllers =
          List.generate(count, (_) => TextEditingController());
      studentGender = List.generate(count, (_) => "ذكر");
      calculatePrice();
    });
  }

  void calculatePrice() {
    pricePerDay = basePricePerDay * studentsCount;
    pricePerWeek = pricePerDay * 6;
    pricePerMonth = pricePerDay * 24;
  }

  void submitOrder() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => const StudentTransportSubmittedScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("طلب خط طلاب"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoadingPrice
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // اسم ولي الأمر
                  TextField(
                    controller: parentNameController,
                    decoration: const InputDecoration(
                      labelText: "اسم ولي أمر الطالب",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // رقم ولي الأمر
                  TextField(
                    controller: parentPhoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "رقم ولي الأمر",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // عدد الطلاب
                  TextField(
                    controller: studentsCountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "عدد الطلاب",
                      border: OutlineInputBorder(),
                    ),
                    onChanged: updateStudentsFields,
                  ),
                  const SizedBox(height: 16),

                  // أسماء الطلاب + الجنس
                  if (studentsCount > 0)
                    Column(
                      children: List.generate(studentsCount, (index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: studentNameControllers[index],
                                  decoration: InputDecoration(
                                    labelText: "اسم الطالب ${index + 1}",
                                    border: const OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: studentGender[index],
                                  items: const [
                                    DropdownMenuItem(
                                      value: "ذكر",
                                      child: Text("ذكر"),
                                    ),
                                    DropdownMenuItem(
                                      value: "أنثى",
                                      child: Text("أنثى"),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      studentGender[index] = value ?? "ذكر";
                                    });
                                  },
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    labelText: "الجنس",
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),

                  const SizedBox(height: 16),

                  // تحديد الموقع
                  Row(
                    children: [
                      const Text("تحديد موقعك: "),
                      IconButton(
                        icon: const Icon(Icons.location_on, color: Colors.red),
                        onPressed: () {
                          // TODO: الانتقال لواجهة تحديد الموقع
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Text("تحديد موقع المدرسة / الجامعة: "),
                      IconButton(
                        icon: const Icon(Icons.school, color: Colors.blue),
                        onPressed: () {
                          // TODO: الانتقال لواجهة تحديد موقع المدرسة
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // الأسعار
                  Text("السعر في اليوم: $pricePerDay د.ع",
                      style: const TextStyle(fontSize: 16)),
                  Text("السعر في الأسبوع: $pricePerWeek د.ع",
                      style: const TextStyle(fontSize: 16)),
                  Text("السعر في الشهر: $pricePerMonth د.ع",
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 20),

                  // زر تأكيد الطلب
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check),
                      label: const Text("تأكيد الطلب"),
                      onPressed: submitOrder,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class StudentTransportSubmittedScreen extends StatelessWidget {
  const StudentTransportSubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("تم استلام الطلب"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.directions_bus, color: Colors.green, size: 80),
              SizedBox(height: 20),
              Text(
                "لقد تم استلام طلبك للتسجيل في خط.\nسوف يتم الاتصال بك لتأكيد الطلب.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
