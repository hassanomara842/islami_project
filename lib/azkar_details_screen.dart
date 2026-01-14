import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:eslamy/app_assets.dart';
import 'package:eslamy/app_colors.dart';
import 'package:eslamy/models/azkar_model.dart';

class AzkarDetailsScreen extends StatelessWidget {
  static const String routeName = 'azkar_details';

  const AzkarDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var args = ModalRoute.of(context)!.settings.arguments as Map<String, String>;
    String title = args['title']!;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppAssets.background),
            fit: BoxFit.fill,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primary),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder(
                future: loadAzkar(title),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                  }
                  var azkarList = snapshot.data as List<AzkarModel>;
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: azkarList.length,
                    itemBuilder: (context, index) {
                      return azkarItem(azkarList[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<List<AzkarModel>> loadAzkar(String category) async {
    String jsonString = await rootBundle.loadString("assets/azkar/azkar.json");
    Map<String, dynamic> jsonMap = jsonDecode(jsonString);
    
    List<dynamic> azkarJson = [];
    if (category == "أذكار بعد الصلاة") {
      azkarJson = jsonMap["أذكار بعد السلام من الصلاة المفروضة"];
    } else {
      azkarJson = jsonMap[category] ?? [];
    }

    List<AzkarModel> azkarList = [];
    for (var item in azkarJson) {
      if (item is List) {
        for (var subItem in item) {
          azkarList.add(AzkarModel.fromJson(subItem));
        }
      } else if (item is Map<String, dynamic>) {
        if (item['category'] != "stop") {
          azkarList.add(AzkarModel.fromJson(item));
        }
      }
    }
    return azkarList;
  }

  String cleanText(String text) {
    return text
        .replaceAll("\\n", "")
        .replaceAll("\n", "")
        .replaceAll("'", "")
        .replaceAll("[", "")
        .replaceAll("]", "")
        .replaceAll(",", "")
        .trim();
  }

  Widget azkarItem(AzkarModel zekr) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Column(
        children: [
          Text(
            cleanText(zekr.content ?? ""),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 15),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "التكرار: ${zekr.count}",
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
