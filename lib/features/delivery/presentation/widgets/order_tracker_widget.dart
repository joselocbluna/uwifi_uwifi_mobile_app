import 'package:flutter/material.dart';

import '../../domain/entities/customer_order.dart';

class OrderTrackerWidget extends StatefulWidget {
  const OrderTrackerWidget({
    required this.order,
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;
  final Order order;

  @override
  State<OrderTrackerWidget> createState() => _OrderTrackerWidgetState();
}

class _OrderTrackerWidgetState extends State<OrderTrackerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late int mappedCurrentStep;

  // Mapeo de estados del API a índices del tracking
  final Map<int, int> stepMapping = {
    1: 0, // Order Placed
    12: 1, // Waiting for Equipment Assignment
    3: 2, // Waiting for Packaging
    4: 3, // Waiting for Delivery
    7: 4, // Sent to Client / On the Way
    11: 5, // Order Finished / Delivered
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // Mapear el currentStep al índice correspondiente
    mappedCurrentStep = stepMapping[widget.order.orderStatus.lastStatusId] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStep("Order Placed", 0, Icons.check_circle),
          _buildVerticalLine(),
          _buildStep("Waiting for Equipment Assignment", 1, Icons.settings),
          _buildVerticalLine(),
          _buildStep("Waiting for Packaging", 2, Icons.inventory),
          _buildVerticalLine(),
          _buildStep("Waiting for Delivery", 3, Icons.local_shipping),
          _buildVerticalLine(),
          _buildStep("On the Way", 4, Icons.directions_bus),
          _buildVerticalLine(),
          _buildStep("Delivered", 5, Icons.home),
        ],
      ),
    );
  }

  Widget _buildStep(String title, int step, IconData icon) {
    bool isActive = step <= mappedCurrentStep;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6), // Reducido de 10 a 6
      child: Row(
        children: [
          _buildActiveCircle(isActive, icon),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.green : Colors.grey,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCircle(bool isActive, IconData icon) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: isActive ? 50 : 40, // Reducido de 60/50 a 50/40
          height: isActive ? 50 : 40, // Reducido de 60/50 a 50/40
          decoration: BoxDecoration(
            color: isActive ? Colors.green : Colors.grey,
            shape: BoxShape.circle,
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.green.withValues(alpha: 0.5),
                      spreadRadius: 2,
                      blurRadius: 8, // Reducido de 10 a 8
                    ),
                  ]
                : [],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isActive)
                Container(
                  width:
                      50 +
                      (_controller.value * 20), // Reducido de 60+30 a 50+20
                  height:
                      50 +
                      (_controller.value * 20), // Reducido de 60+30 a 50+20
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.green.withValues(alpha: 0.6),
                  ),
                ),
              Icon(icon, color: Colors.white, size: 24), // Reducido de 30 a 24
            ],
          ),
        );
      },
    );
  }

  Widget _buildVerticalLine() {
    return Container(
      width: 2,
      color: Colors.green,
      height: 20, // Reducido de 30 a 20
      margin: const EdgeInsets.only(left: 25), // Reducido de 30 a 25
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
