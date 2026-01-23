import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get_instance/get_instance.dart';
import 'package:get/route_manager.dart';
import 'package:smoothie_maker/components/step_container.dart';
import 'package:smoothie_maker/data/ingredient_data.dart';
import 'package:smoothie_maker/pages/complete_order_page.dart';
import 'package:smoothie_maker/providers/order_provider.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage>
    with SingleTickerProviderStateMixin {
  final OrderProvider orderManager = Get.find<OrderProvider>();
  int currentStep = 1;
  Color step1Color = Colors.white;
  Color step2Color = Colors.white;
  Color step3Color = Colors.white;
  late final AnimationController _waveController;
  Timer? _waveStopTimer;
  int _activeWaveLayer = 0;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _waveStopTimer?.cancel();
    _waveController.dispose();
    super.dispose();
  }

  void _triggerWave(int layer) {
    _waveStopTimer?.cancel();
    _waveController.forward(from: 0);
    setState(() {
      _activeWaveLayer = layer;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffFFC7A2), Color(0xffFFEEE4)],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Column(
                    spacing: 16,
                    children: [
                      StepContainer(
                        isExpanded: currentStep == 1,
                        onTap: () {
                          setState(() {
                            currentStep = 1;
                          });
                        },
                        height: currentStep == 1 ? Get.height / 1.8 : 100,
                        expandedChild: expandedStep1Child(),
                        child: SmallStepWidget(
                          stepTitle: "Stap 1",
                          stepType: "Basis",
                          selectedIngrients:
                              orderManager.currentOrder.value.base?.name ?? "",
                        ),
                      ),
                      StepContainer(
                        isExpanded: currentStep == 2,
                        onTap: () {
                          setState(() {
                            currentStep = 2;
                          });
                        },
                        height: currentStep == 2 ? Get.height / 1.6 : 100,
                        expandedChild: expandedStep2Child(),
                        child: SmallStepWidget(
                          stepTitle: "Stap 2",
                          stepType: "Fruit",
                          selectedIngrients: orderManager
                              .currentOrder
                              .value
                              .fruits
                              .map((ingr) => ingr.name)
                              .join(", "),
                        ),
                      ),
                      StepContainer(
                        isExpanded: currentStep == 3,
                        onTap: () {
                          setState(() {
                            currentStep = 3;
                          });
                        },
                        height: currentStep == 3 ? Get.height / 2 : 100,
                        expandedChild: expandedStep3Child(),
                        child: SmallStepWidget(
                          stepTitle: "Stap 3",
                          stepType: "Extra’s",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Container(
                    margin: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xffFFEEE4), Color(0xffFFC7A2)],
                      ),
                    ),
                  ),
                  cupWidget(),
                  Align(
                    alignment: Alignment.topRight,
                    child: SizedBox(
                      width: 300,
                      child: Image.asset("assets/images/blender_blende.png"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Padding expandedStep2Child() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SmallStepWidget(stepTitle: "Stap 2", stepType: "Fruit"),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Kies minimaal 1 ingredient"),
                for (int i = 0; i < step2Options.length; i++)
                  InkWell(
                    onTap: () {
                      if (orderManager.currentOrder.value.fruits.contains(
                        step2Options[i],
                      )) {
                        setState(() {
                          orderManager.removeFruit(step2Options[i]);
                          step2Color = blendColors(
                            orderManager.currentOrder.value.fruits
                                .map((item) => item.color)
                                .toList(),
                          );
                        });
                      } else {
                        setState(() {
                          orderManager.addFruit(step2Options[i]);
                          step2Color = blendColors(
                            orderManager.currentOrder.value.fruits
                                .map((item) => item.color)
                                .toList(),
                          );
                        });
                        _triggerWave(2);
                      }
                    },
                    child: Container(
                      alignment: AlignmentDirectional.centerStart,
                      height: 52,
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(width: 2, color: Color(0xffFC8A41)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            step2Options[i].name,
                            style: TextStyle(
                              fontSize: 17,
                              color: Color(0xffFC8A41),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (orderManager.currentOrder.value.fruits.contains(
                            step2Options[i],
                          ))
                            Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Image.asset("assets/images/check.png"),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              height: 52,
              width: double.maxFinite,
              child: TextButton(
                style: ButtonStyle(
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(4),
                    ),
                  ),
                  backgroundColor: WidgetStatePropertyAll(
                    orderManager.hasFruits
                        ? Color(0xffFC8A41)
                        : Color(0xffFC8A41).withAlpha(80),
                  ),
                ),
                onPressed: orderManager.hasFruits
                    ? () {
                        setState(() {
                          currentStep++;
                        });
                      }
                    : null,
                child: Text(
                  "Kies je extra's",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Padding expandedStep1Child() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        spacing: 12,
        children: [
          SmallStepWidget(stepTitle: "Stap 1", stepType: "Basis"),
          for (int i = 0; i < step1Options.length; i++)
            InkWell(
              onTap: () {
                setState(() {
                  orderManager.setBase(step1Options[i]);
                  step1Color = step1Options[i].color;
                });
                _triggerWave(1);
              },
              child: Container(
                alignment: AlignmentDirectional.centerStart,
                height: 52,
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(width: 2, color: Color(0xffFC8A41)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      step1Options[i].name,
                      style: TextStyle(
                        fontSize: 17,
                        color: Color(0xffFC8A41),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (orderManager.currentOrder.value.base?.name ==
                        step1Options[i].name)
                      Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Image.asset("assets/images/check.png"),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Center cupWidget() {
    return Center(
      child: Transform.scale(
        scale: 1.2,
        child: AnimatedBuilder(
          animation: _waveController,
          builder: (context, child) {
            return ShaderMask(
              shaderCallback: (bounds) {
                return WaveGradientShader(
                  bounds: bounds,
                  step1Color: step1Color,
                  step2Color: step2Color,
                  step3Color: step3Color,
                  waveProgress: _waveController.value,
                  activeLayer: _activeWaveLayer,
                ).createShader();
              },
              child: child,
            );
          },
          child: Image.asset("assets/images/cup.png"),
        ),
      ),
    );
  }

  Padding expandedStep3Child() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SmallStepWidget(stepTitle: "Stap 3", stepType: "Extra's"),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Je kunt er meerdere selecteren"),
                for (int i = 0; i < step3Options.length; i++)
                  InkWell(
                    onTap: () {
                      if (orderManager.currentOrder.value.supplements.contains(
                        step3Options[i],
                      )) {
                        setState(() {
                          orderManager.removeSupplement(step3Options[i]);
                          step3Color = blendColors(
                            orderManager.currentOrder.value.supplements
                                .map((item) => item.color)
                                .toList(),
                          );
                        });
                      } else {
                        setState(() {
                          orderManager.addSupplement(step3Options[i]);
                          step3Color = blendColors(
                            orderManager.currentOrder.value.supplements
                                .map((item) => item.color)
                                .toList(),
                          );
                        });
                        _triggerWave(3);
                      }
                    },
                    child: Container(
                      alignment: AlignmentDirectional.centerStart,
                      height: 52,
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(width: 2, color: Color(0xffFC8A41)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            step3Options[i].name,
                            style: TextStyle(
                              fontSize: 17,
                              color: Color(0xffFC8A41),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (orderManager.currentOrder.value.supplements
                              .contains(step3Options[i]))
                            Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Image.asset("assets/images/check.png"),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              height: 52,
              width: double.maxFinite,
              child: TextButton(
                style: ButtonStyle(
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(4),
                    ),
                  ),
                  backgroundColor: WidgetStatePropertyAll(Color(0xffFC8A41)),
                ),
                onPressed: () {
                  Get.to(() => CompleteOrderPage());
                },
                child: Text(
                  "Door naar bestellen",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color blendColors(List<Color> colors) {
    if (colors.isEmpty) return Colors.white;

    Color result = colors.first;
    for (int i = 1; i < colors.length; i++) {
      result = Color.lerp(result, colors[i], 1 / (i + 1))!;
    }
    return result;
  }
}

class WavePainter extends CustomPainter {
  final double animationValue;
  final Color color;

  WavePainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();

    final amplitude = 20 * (1 - animationValue);
    final waveLength = size.width / 2;
    final offset = animationValue * waveLength * 2;

    path.moveTo(0, size.height / 2);

    for (double x = 0; x <= size.width; x++) {
      final y =
          size.height / 2 +
          amplitude * math.sin((x + offset) * 2 * math.pi / waveLength);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.color != color;
  }
}

class WaveGradientShader {
  final Rect bounds;
  final Color step1Color;
  final Color step2Color;
  final Color step3Color;
  final double waveProgress;
  final int activeLayer;

  WaveGradientShader({
    required this.bounds,
    required this.step1Color,
    required this.step2Color,
    required this.step3Color,
    required this.waveProgress,
    required this.activeLayer,
  });

  Shader createShader() {
    const layer1Start = 0.0;
    const layer1End = 0.35;
    const layer2Start = 0.35;
    const layer2End = 0.45;
    const layer3Start = 0.45;
    const layer3End = 0.52;

    final amplitude = 0.02 * (1 - waveProgress);
    final frequency = 4.0;
    final phase = waveProgress * 2 * math.pi * 2;

    List<double> stops = [];
    List<Color> colors = [];

    void addWaveStops(
      double layerStart,
      double layerEnd,
      Color color,
      bool hasWave,
    ) {
      if (hasWave && amplitude > 0.001) {
        int steps = 20;
        for (int i = 0; i <= steps; i++) {
          double t = i / steps;
          double wave =
              amplitude * math.sin(frequency * 2 * math.pi * t + phase);

          stops.add(layerStart + (layerEnd - layerStart) * t - wave);
          colors.add(color);
        }
      } else {
        stops.add(layerStart);
        colors.add(color);
        stops.add(layerEnd);
        colors.add(color);
      }
    }

    addWaveStops(layer1Start, layer1End, step1Color, activeLayer == 1);

    addWaveStops(layer2Start, layer2End, step2Color, activeLayer == 2);

    addWaveStops(layer3Start, layer3End, step3Color, activeLayer == 3);

    stops.add(layer3End);
    colors.add(Colors.white);
    stops.add(1.0);
    colors.add(Colors.white);
    final double rotateProgress = math.sin(waveProgress * 2 * math.pi) * 0.2;

    return LinearGradient(
      begin: Alignment.bottomCenter.add(
        AlignmentGeometry.xy(rotateProgress, 0),
      ),
      end: Alignment.topCenter.add(AlignmentGeometry.xy(-rotateProgress, 0)),
      stops: stops,
      colors: colors,
    ).createShader(bounds);
  }
}

class SmallStepWidget extends StatelessWidget {
  const SmallStepWidget({
    super.key,
    required this.stepTitle,
    required this.stepType,
    this.selectedIngrients = "",
  });
  final String stepTitle;
  final String stepType;
  final String selectedIngrients;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stepTitle,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xff6C3D51),
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            spacing: 12,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                stepType,
                style: TextStyle(
                  fontSize: 28,
                  color: Color(0xff6C3D51),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                selectedIngrients,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  color: Color(0xffFC8A41),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
