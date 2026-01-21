import 'package:get/get.dart';
import 'package:smoothie_maker/models/ingredient.dart';
import 'package:smoothie_maker/models/order.dart';

class OrderProvider extends GetxController {
  late Rx<Order> currentOrder;

  final RxList<Order> orderHistory = <Order>[].obs;

  int _orderCounter = 1;

  OrderProvider() {
    _initializeCurrentOrder();
  }

  void _initializeCurrentOrder() {
    currentOrder = Order(
      id: _orderCounter++,
      name: '',
      base: null,
      fruits: [],
      supplements: [],
    ).obs;
  }

  void setOrderName(String name) {
    currentOrder.value = currentOrder.value.copyWith(name: name);
  }

  void setBase(Ingredient? ingredient) {
    currentOrder.value = currentOrder.value.copyWith(base: ingredient);
  }

  void addFruit(Ingredient ingredient) {
    final fruits = [...currentOrder.value.fruits, ingredient];
    currentOrder.value = currentOrder.value.copyWith(fruits: fruits);
  }

  void removeFruit(Ingredient ingredient) {
    final fruits = currentOrder.value.fruits
        .where((f) => f.name != ingredient.name)
        .toList();
    currentOrder.value = currentOrder.value.copyWith(fruits: fruits);
  }

  void addSupplement(Ingredient ingredient) {
    final supplements = [...currentOrder.value.supplements, ingredient];
    currentOrder.value = currentOrder.value.copyWith(supplements: supplements);
  }

  void removeSupplement(Ingredient ingredient) {
    final supplements = currentOrder.value.supplements
        .where((s) => s.name != ingredient.name)
        .toList();
    currentOrder.value = currentOrder.value.copyWith(supplements: supplements);
  }

  void resetSelection() {
    currentOrder.value = currentOrder.value.copyWith(
      base: null,
      fruits: [],
      supplements: [],
    );
  }

  void completeOrder() {
    orderHistory.add(currentOrder.value);
    _initializeCurrentOrder();
  }

  Order get order => currentOrder.value;

  bool get hasBase => currentOrder.value.base != null;

  bool get hasFruits => currentOrder.value.fruits.isNotEmpty;

  bool get hasSupplements => currentOrder.value.supplements.isNotEmpty;
}
