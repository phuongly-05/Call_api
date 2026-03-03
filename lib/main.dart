import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'models/food.dart';
import 'services/firebase_service.dart';
import 'firebase_options.dart';

void main() async {
  // Bắt buộc phải có dòng này khi sử dụng async trong hàm main
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo Firebase ngay tại đây để tránh khởi tạo nhiều lần trong Widget Tree
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform.copyWith(
          databaseURL:
              'https://call-api-30044-default-rtdb.asia-southeast1.firebasedatabase.app/',
        ),
      );
    }
  } catch (e) {
    // Nếu đã tồn tại app, chúng ta bỏ qua lỗi duplicate và tiếp tục chạy
    debugPrint("Firebase info: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ứng dụng Đồ Ăn',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late Future<List<Food>> _futureFoods;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _futureFoods = FirebaseService().fetchFoods();
  }

  void _refreshData() {
    setState(() {
      _futureFoods = FirebaseService().fetchFoods();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              Text(
                'Đinh Phương Ly',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text('2351060463', style: TextStyle(fontSize: 12)),
            ],
          ),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Tìm kiếm'),
              Tab(text: 'Tất cả'),
            ],
          ),
          actions: [
            IconButton(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: FutureBuilder<List<Food>>(
          future: _futureFoods,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning, size: 64, color: Colors.amber),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Lỗi: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _refreshData,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              );
            }

            final foods = snapshot.data ?? [];
            if (foods.isEmpty) {
              return const Center(
                child: Text('Không có dữ liệu trên Firebase!'),
              );
            }

            return TabBarView(
              children: [
                // Tab Tìm kiếm
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Tìm thức ăn...',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => setState(() {}),
                      ),
                    ),
                    Expanded(
                      child: _buildList(
                        foods
                            .where(
                              (f) => f.name.toLowerCase().contains(
                                _searchController.text.toLowerCase(),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
                // Tab Tất cả
                _buildList(foods),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(List<Food> foods) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: foods.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final f = foods[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    f.imageUrl,
                    width: 100,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 100,
                      height: 80,
                      color: Colors.grey[200],
                      child: const Icon(Icons.fastfood, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${f.price.toStringAsFixed(0)} đ',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
