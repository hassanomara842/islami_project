import 'package:eslamy/app_assets.dart';
import 'package:eslamy/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SouraDetailsScreen extends StatefulWidget {
  static const String routeName = 'soura_details';

  const SouraDetailsScreen({super.key});

  @override
  State<SouraDetailsScreen> createState() => _SouraDetailsScreenState();
}

class _SouraDetailsScreenState extends State<SouraDetailsScreen> {
  List<String> verses = [];

  @override
  Widget build(BuildContext context) {
    var args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    String suraName = args['suraName'];
    String suraNameArabic = args['suraNameArabic'];
    int suraIndex = args['suraIndex'];

    if (verses.isEmpty) {
      loadSuraFile(suraIndex);
    }

    return Stack(
      children: [
        Image.asset(
          AppAssets.souraDetailsBackground,
          fit: BoxFit.fill,
          width: double.infinity,
          height: double.infinity,
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back,
                color: AppColors.primary,
              ),
            ),
            title: Text(
              suraName,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(AppAssets.leftCorner),
                    Text(
                      suraNameArabic,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Image.asset(AppAssets.rightCorner),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: verses.isEmpty
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          verses.asMap().entries.map((e) => "[${e.key + 1}] ${e.value}").join(" "),
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            height: 2.0,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ],
    );
  }

  void loadSuraFile(int index) async {
    String content = await rootBundle.loadString('assets/Suras/$index.txt');
    List<String> lines = content.split('\n');
    lines = lines.map((line) => line.trim()).where((line) => line.isNotEmpty).toList();
    setState(() {
      verses = lines;
    });
  }
}
