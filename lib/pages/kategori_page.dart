import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'home_page.dart';
import 'my_courses_page.dart';
import 'schedule_page.dart';
import 'profile_page.dart';
import '../widgets/custom_buttom_navbar.dart';
import 'category_courses_page.dart';

class CategoriesPage extends StatelessWidget {
  final ValueNotifier<ThemeMode> themeNotifier;

  const CategoriesPage({
    super.key,
    required this.themeNotifier,
  });

  // ======================
  // HTTP REQUEST #2
  // ======================
  Future<List<dynamic>> fetchCategories() async {
    final response = await http.get(
      Uri.parse('https://dummyjson.com/products/categories'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load categories');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      // ======================
      // BOTTOM NAVBAR
      // ======================
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: 1,
        themeNotifier: themeNotifier,
        onTap: (i) {
          Widget nextPage;

          switch (i) {
            case 0:
              nextPage = HomePage(themeNotifier: themeNotifier);
              break;
            case 2:
              nextPage = MyCoursesPage(themeNotifier: themeNotifier);
              break;
            case 3:
              nextPage = SchedulePage(themeNotifier: themeNotifier);
              break;
            case 4:
              nextPage = ProfilePage(themeNotifier: themeNotifier);
              break;
            default:
              return;
          }

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => nextPage),
          );
        },
      ),

      // ======================
      // BODY
      // ======================
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ======================
              // HEADER
              // ======================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: const Icon(Icons.arrow_back, size: 26),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "Categories",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: () {
                      // nanti bisa isi BottomSheet
                    },
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // ======================
              // HTTP DATA (GRID)
              // ======================
              FutureBuilder<List<dynamic>>(
                future: fetchCategories(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 50),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text("Failed to load categories"),
                    );
                  }

                  final categories = snapshot.data!;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CategoryCoursesPage(
                                categorySlug: category['slug'],
                                categoryName: category['name'],
                              ),
                            ),
                          );
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F4F9),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            category['name']
                                .toString()
                                .toUpperCase(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 30),

              // ======================
              // CATEGORY CHIPS (UI ONLY)
              // ======================
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _categoryChip("All", isActive: true),
                    _categoryChip("Design"),
                    _categoryChip("Coding"),
                    _categoryChip("Marketing"),
                    _categoryChip("Business"),
                    _categoryChip("Lifestyle"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ======================
  // CHIP WIDGET
  // ======================
  Widget _categoryChip(String text, {bool isActive = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF1565C0) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1565C0)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isActive ? Colors.white : const Color(0xFF1565C0),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
