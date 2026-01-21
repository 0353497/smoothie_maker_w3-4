import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smoothie_maker/models/order.dart';
import 'package:smoothie_maker/pages/homepage.dart';
import 'package:smoothie_maker/providers/order_provider.dart';

class ViewOrdersPage extends StatelessWidget {
  ViewOrdersPage({super.key});

  final OrderProvider orderManager = Get.find<OrderProvider>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffFFC7A2), Color(0xffFFEEE4)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 16,
                  children: [
                    IconButton(
                      style: const ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(Colors.white),
                      ),
                      color: Colors.white,
                      onPressed: () => Get.to(() => Homepage()),
                      icon: Icon(Icons.arrow_back, color: Color(0xffFC8A41)),
                    ),
                    Text(
                      "Mijn smoothies",
                      style: TextStyle(
                        color: Color(0xffFC8A41),
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Obx(() {
                    final orders = orderManager.orderHistory;

                    if (orders.isEmpty) {
                      return Center(
                        child: Text(
                          "Nog geen bestellingen",
                          style: TextStyle(
                            color: Color(0xff6C3D51),
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return _OrderCard(order: order);
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  Color _blendColors(List<Color> colors) {
    if (colors.isEmpty) return Colors.white;

    Color result = colors.first;
    for (int i = 1; i < colors.length; i++) {
      result = Color.lerp(result, colors[i], 1 / (i + 1))!;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final Color baseColor = order.base?.color ?? Colors.white;
    final Color fruitColor = _blendColors(
      order.fruits.map((f) => f.color).toList(),
    );
    final Color supplementColor = _blendColors(
      order.supplements.map((s) => s.color).toList(),
    );

    return Container(
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.name.isEmpty ? "Naamloze smoothie" : order.name,
                  style: TextStyle(
                    color: Color(0xff6C3D51),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "#${order.id}",
                  style: TextStyle(
                    color: Color(0xffFC8A41),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  "Gemaakt op ${order.createdAt.toLocal().toString().split(' ').first}",
                  style: TextStyle(
                    color: Color(0xff6C3D51).withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
                Text(
                  _buildSummary(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Color(0xff6C3D51), fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _CupPreview(
            baseColor: baseColor,
            fruitColor: fruitColor,
            supplementColor: supplementColor,
          ),
        ],
      ),
    );
  }

  String _buildSummary() {
    final baseName = order.base?.name ?? "Geen basis";
    final fruits = order.fruits.map((f) => f.name).join(', ');
    final supplements = order.supplements.map((s) => s.name).join(', ');

    return "Basis: $baseName | Fruit: ${fruits.isEmpty ? "-" : fruits} | Extra's: ${supplements.isEmpty ? "-" : supplements}";
  }
}

class _CupPreview extends StatelessWidget {
  const _CupPreview({
    required this.baseColor,
    required this.fruitColor,
    required this.supplementColor,
  });

  final Color baseColor;
  final Color fruitColor;
  final Color supplementColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: ShaderMask(
        shaderCallback: (bounds) {
          return LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            stops: const [0.0, 0.35, 0.35, 0.45, 0.45, 0.52, 0.52, 1.0],
            colors: [
              baseColor,
              baseColor,
              fruitColor,
              fruitColor,
              supplementColor,
              supplementColor,
              Colors.white,
              Colors.white,
            ],
          ).createShader(bounds);
        },
        child: Image.asset("assets/images/cup.png"),
      ),
    );
  }
}
