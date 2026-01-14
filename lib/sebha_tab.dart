import 'dart:math';
import 'package:flutter/material.dart';
import 'package:eslamy/app_colors.dart';

class SebhaTab extends StatefulWidget {
  const SebhaTab({super.key});

  @override
  State<SebhaTab> createState() => _SebhaTabState();
}

class _SebhaTabState extends State<SebhaTab> {
  int counter = 0;
  double angle = 0;
  int index = 0;
  List<String> tasbeeh = [
    "سبحان الله",
    "الحمد لله",
    "الله أكبر",
    "لا إله إلا الله",
  ];

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/Sebha_background.png"),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Image.asset(
            "assets/header.png",
            height: size.height * 0.15,
          ),
          const SizedBox(height: 10),
          const Text(
            "سَبِّحِ اسْمَ رَبِّكَ الْأَعْلَى",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onSebhaClick,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: size.width * 0.11),
                  child: Image.asset(
                    "assets/راس السبحه.png",
                    height: size.height * 0.12,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: size.height * 0.09),
                  child: Transform.rotate(
                    angle: angle,
                    child: Image.asset(
                      "assets/sebha_body 1.png",
                      height: size.height * 0.42,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 80),
                      Text(
                        tasbeeh[index],
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "$counter",
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }

  void onSebhaClick() {
    counter++;
    angle += (2 * pi / 33);
    if (counter == 33) {
      counter = 0;
      index++;
      if (index == tasbeeh.length) {
        index = 0;
      }
    }
    setState(() {});
  }
}
