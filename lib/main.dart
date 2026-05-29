import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'חיפוש מדינות',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const CountryScreen(),
    );
  }
}

class CountryScreen extends StatefulWidget {
  const CountryScreen({Key? key}) : super(key: key);

  @override
  _CountryScreenState createState() => _CountryScreenState();
}

class _CountryScreenState extends State<CountryScreen> {
  // משתנים לשמירת הנתונים, מצב הטעינה והודעות שגיאה
  Map<String, dynamic>? countryData;
  bool isLoading = false;
  String errorMessage = '';

  // בקר (Controller) לקריאת הטקסט שמוקלד בתיבת החיפוש
  final TextEditingController _controller = TextEditingController();

  // הפונקציה שפונה ל-API ומביאה את הנתונים לפי שם המדינה שהוקלד
  Future<void> fetchCountryData(String countryName) async {
    if (countryName.isEmpty) return; // אם לא הוקלד כלום, נצא מהפונקציה

    setState(() {
      isLoading = true; // התחלת טעינה
      errorMessage = ''; // איפוס הודעת שגיאה קודמת
      countryData = null; // ניקוי נתונים קודמים מהמסך
    });

    // חיבור שם המדינה לשורת הכתובת בצורה דינמית
    final url = Uri.parse('https://restcountries.com/v3.1/name/$countryName');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      setState(() {
        countryData = data[0]; // שמירת נתוני המדינה
        isLoading = false; // סיום טעינה
      });
    } else {
      // טיפול במצב שבו המדינה לא נמצאה
      setState(() {
        isLoading = false;
        errorMessage =
            'המדינה לא נמצאה. ודא/י שהשם מאוית נכון באנגלית (למשל: france).';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('חיפוש מדינות בעולם'),
        centerTitle: true,
      ),
      body: Center(
        // SingleChildScrollView מונע שגיאות תצוגה כשהמקלדת נפתחת
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // תיבת חיפוש מעוצבת
                TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'הקלד/י שם של מדינה באנגלית...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 20),

                // כפתור הפעלת החיפוש
                ElevatedButton(
                  onPressed: () {
                    // הפעלת הפונקציה עם הטקסט שהוזן
                    fetchCountryData(_controller.text.trim());
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'חפש מדינה',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(height: 30),

                // תצוגת טעינה, הודעת שגיאה או כרטיסיית הנתונים
                if (isLoading)
                  const CircularProgressIndicator()
                else if (errorMessage.isNotEmpty)
                  Text(
                    errorMessage,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                    textAlign: TextAlign.center,
                  )
                else if (countryData != null)
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              countryData!['flags']['png'],
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            countryData!['name']['common'],
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.blueAccent,
                            ),
                          ),
                          const SizedBox(height: 10),
                          // בדיקה אם יש למדינה עיר בירה לפני ההצגה
                          Text(
                            'עיר בירה: ${countryData!['capital'] != null ? countryData!['capital'][0] : 'אין עיר בירה'}',
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'אוכלוסייה: ${countryData!['population']}',
                            style: const TextStyle(fontSize: 18),
                          ),
                        ],
                      ),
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
