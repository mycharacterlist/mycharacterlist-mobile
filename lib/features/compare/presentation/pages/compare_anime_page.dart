import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mycharacterlist/app/widgets/layout/app_appbar.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/side_rectangle.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_character_picker.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_stat_row.dart';

class CompareAnimePage extends ConsumerStatefulWidget {
  const CompareAnimePage({super.key});

  @override
  ConsumerState<CompareAnimePage> createState() =>
      _CompareAnimePageState();
}

class _CompareAnimePageState extends ConsumerState<CompareAnimePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        title: 'Compare page',
        backgroundColor: const Color(0xFF0D0F24),
        titleColor: const Color(0xFFFDFFCD),
        backButtonColor: const Color(0xFFFDFFCD),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/Compare_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),

          Positioned(
            top: 5,
            left: 10,
            right: 10,
            bottom: 15,
            child: Image.asset(
              'assets/images/cropped_rectangle_gray.png',
              fit: BoxFit.fill,
            ),
          ),

          Positioned(
            top: 5,
            left: 10,
            right: 10,
            bottom: 15,
            child: Stack(
              children: [
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SideRectangle(),
                ),

                const Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SideRectangle(),
                ),

                Positioned(
                  top: 160,
                  left: 0,
                  right: 0,
                  bottom: 160,
                  child: Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    trackVisibility: true,
                    thickness: 5,
                    radius: const Radius.circular(10),
                    child: ListView(
                      controller: _scrollController,
                      padding: const EdgeInsets.only(
                        left: 10,
                        right: 8,
                        top: 5,
                        bottom: 20,
                      ),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: FractionallySizedBox(
                                widthFactor: 0.85,
                                child: CompareCharacterPicker(),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: FractionallySizedBox(
                                widthFactor: 0.85,
                                child: CompareCharacterPicker(),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 3),

                        Row(
                          children: const [
                            Expanded(
                              child: Text(
                                'Character name',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'JosefinSans',
                                ),
                              ),
                            ),
                            SizedBox(width: 20),
                            Expanded(
                              child: Text(
                                'Character name',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'JosefinSans',
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: '9.0',
                          title: 'Overall grade',
                          rightValue: '8.2',
                          rightColor: Color(0xFF9E9E9E),
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: '10',
                          title: 'Appearance',
                          rightValue: '9',
                          rightColor: Color(0xFF9E9E9E),
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: '9',
                          title: 'Character',
                          rightValue: '9',
                          rightColor: Color(0xFF9E9E9E),
                          leftColor: Color(0xFF9E9E9E),
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: '9',
                          title: 'Outfit',
                          rightValue: '8',
                          rightColor: Color(0xFF9E9E9E),
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: '9',
                          title: 'Haircut',
                          rightValue: '7',
                          rightColor: Color(0xFF9E9E9E),
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: '8',
                          title: 'Eyes',
                          rightValue: '8',
                          rightColor: Color(0xFF9E9E9E),
                          leftColor: Color(0xFF9E9E9E),
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: '#12',
                          title: 'Highest rank position',
                          rightValue: '#3',
                          leftColor: Color(0xFF9E9E9E),
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: '17',
                          title: 'Age',
                          rightValue: '18',
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: '167',
                          title: 'Height',
                          rightValue: '159',
                        ),

                        const SizedBox(height: 10),

                        const CompareStatRow(
                          leftValue: 'Tsundere',
                          title: 'Archetype',
                          rightValue: 'Deredere',
                          leftFontSize: 22,
                          rightFontSize: 22,
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}