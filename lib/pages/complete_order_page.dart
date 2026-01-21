import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smoothie_maker/pages/view_orders_page.dart';
import 'package:smoothie_maker/providers/order_provider.dart';

class CompleteOrderPage extends StatefulWidget {
  const CompleteOrderPage({super.key});
  @override
  State<CompleteOrderPage> createState() => _CompleteOrderPageState();
}

class _CompleteOrderPageState extends State<CompleteOrderPage> {
  final OrderProvider orderManager = Get.find<OrderProvider>();
  bool hasCompletedOrder = false;
  final TextEditingController orderNameController = TextEditingController();

  late Color step2Color;
  late Color step3Color;

  @override
  void initState() {
    super.initState();
    step2Color = blendColors(
      orderManager.currentOrder.value.fruits.map((item) => item.color).toList(),
    );
    step3Color = blendColors(
      orderManager.currentOrder.value.supplements
          .map((item) => item.color)
          .toList(),
    );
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
                padding: const EdgeInsets.all(32.0),
                child: hasCompletedOrder
                    ? afterhasCompletedOrderLeft()
                    : beforeHasCompletedOrderLeft(),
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
                  Center(
                    child: Transform.scale(
                      scale: 1.2,
                      child: ShaderMask(
                        shaderCallback: (bounds) {
                          return LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            stops: const [
                              0.0,
                              0.35,

                              0.35,
                              0.45,

                              0.45,
                              0.52,

                              0.52,
                              //dont overflow the cup
                              1.0,
                            ],
                            colors: getFilledProgressColors(),
                          ).createShader(bounds);
                        },
                        child: Image.asset("assets/images/cup.png"),
                      ),
                    ),
                  ),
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

  Column beforeHasCompletedOrderLeft() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      spacing: 12,
      children: [
        Row(
          spacing: 16,
          children: [
            IconButton(
              style: const ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(Colors.white),
              ),
              color: Colors.white,
              onPressed: () => Get.back(),
              icon: Icon(Icons.arrow_back, color: Color(0xffFC8A41)),
            ),
            Text(
              "Pas je bestelling aan",
              style: TextStyle(
                color: Color(0xffFC8A41),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Container(
          height: Get.height / 4,
          padding: EdgeInsets.all(32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: Column(
            spacing: 12,
            children: [
              Flexible(
                child: Text(
                  "Geef je smoothie een naam",
                  style: TextStyle(
                    fontSize: 24,
                    color: Color(0xff6C3D51),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                child: TextField(
                  controller: orderNameController,
                  onChanged: (value) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: "Voer een naam in...",
                    hintStyle: TextStyle(
                      color: Color(0xffD8A3BF),
                      fontSize: 16,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(32),
                      borderSide: BorderSide(
                        color: Color(0xffC085B5),
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(32),
                      borderSide: BorderSide(
                        color: Color(0xffC085B5),
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(32),
                      borderSide: BorderSide(
                        color: Color(0xffA76B9B),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                width: double.maxFinite,
                child: TextButton(
                  style: ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(16),
                      ),
                    ),
                    backgroundColor: WidgetStatePropertyAll(
                      orderNameController.value.text.isEmpty
                          ? Color(0xff6C3D51).withAlpha(80)
                          : Color(0xff6C3D51),
                    ),
                  ),
                  onPressed: () {
                    orderManager.setOrderName(orderNameController.value.text);
                    orderManager.completeOrder();
                    setState(() {
                      hasCompletedOrder = true;
                    });
                  },
                  child: Text(
                    "Bestellen",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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

  List<Color> getFilledProgressColors() {
    // Use a safe fallback when the base hasn't been selected to avoid null crashes
    final Color baseColor =
        orderManager.currentOrder.value.base?.color ?? Colors.white;

    final Color blendedColor = blendColors([baseColor, step2Color, step3Color]);
    print(hasCompletedOrder);
    if (hasCompletedOrder) {
      return <Color>[
        blendedColor,
        blendedColor,
        blendedColor,
        blendedColor,
        blendedColor,
        blendedColor,

        Colors.white,
        Colors.white,
      ];
    } else {
      return <Color>[
        baseColor,
        baseColor,

        step2Color,
        step2Color,

        step3Color,
        step3Color,

        Colors.white,
        Colors.white,
      ];
    }
  }

  Widget afterhasCompletedOrderLeft() {
    final bool hasHistory = orderManager.orderHistory.isNotEmpty;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Container(
          height: Get.height / 3,
          width: double.maxFinite,
          padding: EdgeInsets.all(32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Bestelnummer",
                style: TextStyle(
                  fontSize: 24,
                  color: Color(0xff6C3D51),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                hasHistory
                    ? "'${orderManager.orderHistory.last.name}'"
                    : "Geen bestelling gevonden",
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xffFC8A41),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                hasHistory ? orderManager.orderHistory.last.id.toString() : "-",
                style: TextStyle(
                  fontSize: 128,
                  color: Color(0xff6C3D51),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        Row(
          spacing: 16,
          children: [
            Text(
              "Bestel een nieuwe smoothie",
              style: TextStyle(
                color: Color(0xffFC8A41),
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              style: const ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(Colors.white),
              ),
              color: Colors.white,
              onPressed: () => Get.to(() => ViewOrdersPage()),
              icon: Icon(Icons.arrow_forward, color: Color(0xffFC8A41)),
            ),
          ],
        ),
      ],
    );
  }
}
