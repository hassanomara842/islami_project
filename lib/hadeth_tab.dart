import 'package:carousel_slider/carousel_slider.dart';
import 'package:eslamy/app_assets.dart';
import 'package:eslamy/app_colors.dart';
import 'package:eslamy/hadeth_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HadethData {
  final String title;
  final String content;

  HadethData({required this.title, required this.content});
}

class HadethTab extends StatefulWidget {
  const HadethTab({super.key});

  @override
  State<HadethTab> createState() => _HadethTabState();
}

class _HadethTabState extends State<HadethTab> {
  List<HadethData> allHadeth = [];

  @override
  void initState() {
    super.initState();
    loadHadethFiles();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          AppAssets.hadethBackground,
          fit: BoxFit.fill,
          width: double.infinity,
          height: double.infinity,
        ),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, AppColors.black],
              stops: [0.2, 0.8],
            ),
          ),
        ),
        Column(
          children: [
            const SizedBox(height: 40),
            Image.asset(AppAssets.header, height: 150),
            Expanded(
              child: allHadeth.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : CarouselSlider.builder(
                      itemCount: allHadeth.length,
                      options: CarouselOptions(
                        height: double.infinity,
                        viewportFraction: 0.75,
                        initialPage: 0,
                        enlargeCenterPage: true,
                        enlargeStrategy: CenterPageEnlargeStrategy.scale,
                      ),
                      itemBuilder: (context, index, realIndex) {
                        return InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              HadethDetailsScreen.routeName,
                              arguments: allHadeth[index],
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Stack(
                              children: [
                                Align(
                                  alignment: Alignment.center,
                                  child: Image.asset(
                                    AppAssets.hadethCardBackground,
                                    height: MediaQuery.of(context).size.height * 0.35,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(20),
                                      bottomRight: Radius.circular(20),
                                    ),
                                    child: Image.asset(
                                      AppAssets.hadethFooter,
                                      width: double.infinity,
                                      fit: BoxFit.fitWidth,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 5,
                                  left: 5,
                                  child: Image.asset(AppAssets.leftCorner, color: AppColors.black),
                                ),
                                Positioned(
                                  top: 5,
                                  right: 5,
                                  child: Image.asset(AppAssets.rightCorner, color: AppColors.black),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(20, 45, 20, 80),
                                  child: Column(
                                    children: [
                                      Text(
                                        allHadeth[index].title,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: AppColors.black,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 15),
                                      Expanded(
                                        child: SingleChildScrollView(
                                          child: Text(
                                            allHadeth[index].content,
                                            textAlign: TextAlign.center,
                                            textDirection: TextDirection.rtl,
                                            style: const TextStyle(
                                              color: AppColors.black,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              height: 1.5,
                                            ),
                                          ),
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
                    ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ],
    );
  }

  void loadHadethFiles() async {
    List<HadethData> hadethList = [];
    for (int i = 1; i <= 50; i++) {
      try {
        String content = await rootBundle.loadString('assets/Hadeeth/h$i.txt');
        List<String> lines = content.trim().split('\n');
        if (lines.isNotEmpty) {
          String title = lines[0];
          lines.removeAt(0);
          hadethList.add(HadethData(title: title, content: lines.join('\n')));
        }
      } catch (e) {
        debugPrint("Error loading hadeth $i: $e");
      }
    }
    if (mounted) setState(() => allHadeth = hadethList);
  }
}
