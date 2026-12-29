import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'cart_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController addressController = TextEditingController();

  String selectedPayment = 'Cash on Delivery';

  // Apna Apps Script wala Web App URL yahan daalein
  final String webAppUrl =
      'https://script.google.com/macros/s/AKfycbw99AkEslGU2T3FHLIHkrcI5nd4VxyCU0OCL4jOUDqkX5jfOrgSIyOxE36PO3xvVeh5/exec';

  double get subtotal {
    double total = 0;

    for (var item in globalCartItems) {
      total += (item['price'] as double) * (item['quantity'] as int);
    }

    return total;
  }

  double get deliveryFee {
    return globalCartItems.isEmpty ? 0 : 40;
  }

  double get total {
    return subtotal + deliveryFee;
  }

  Future<void> placeOrder() async {
    if (addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your delivery address'),
        ),
      );
      return;
    }

    // Items ko string format mein banana
    String itemsString = globalCartItems
        .map((item) => "${item['name']} × ${item['quantity']}")
        .join(', ');

    // Unique Order ID generate karna
    String orderId =
        '#FF${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

    final orderData = {
      'orderId': orderId,
      'date': 'Today',
      'status': 'Processing',
      'items': itemsString,
      'total': total,
      'address': addressController.text.trim(),
      'paymentMethod': selectedPayment,
    };

    try {
      var uri = Uri.parse(webAppUrl);
      var request = http.Request('POST', uri)
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode(orderData);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 302) {
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Order Placed 🎉'),
              content: Text(
                selectedPayment == 'UPI'
                    ? 'Your payment request/order has been placed successfully!'
                    : 'Your food order has been placed successfully!',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    globalCartItems.clear();
                    Navigator.pop(context);
                    Navigator.popUntil(
                      context,
                          (route) => route.isFirst,
                    );
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      } else {
        throw Exception(
            'Failed to place order (Status: ${response.statusCode})');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Delivery Address
            const Text(
              'Delivery Address',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: addressController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter your full address',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Payment Method
            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Card(
              child: RadioListTile<String>(
                value: 'Cash on Delivery',
                groupValue: selectedPayment,
                title: const Text('Cash on Delivery'),
                secondary: const Icon(
                  Icons.money,
                  color: Colors.green,
                ),
                onChanged: (value) {
                  setState(() {
                    selectedPayment = value!;
                  });
                },
              ),
            ),

            Card(
              child: RadioListTile<String>(
                value: 'UPI',
                groupValue: selectedPayment,
                title: const Text('UPI Payment'),
                secondary: const Icon(
                  Icons.qr_code_scanner,
                  color: Colors.blue,
                ),
                onChanged: (value) {
                  setState(() {
                    selectedPayment = value!;
                  });
                },
              ),
            ),

            // DYNAMIC QR CODE CARD (Only visible when UPI is selected)
            if (selectedPayment == 'UPI')
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(16),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.orange.shade200, width: 1.5),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Scan QR Code to Pay',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // High-quality Dynamic Dummy QR Code
                    Image.network(
                      'https://api.qrserver.com/v1/create-qr-code/?size=180x180&data=upi://pay?pa=foodfusion@upi%26pn=Food%20Fusion%26am=${total.toStringAsFixed(0)}',
                      height: 160,
                      width: 160,
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.qr_code_2, size: 140, color: Colors.orange),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'UPI ID: foodfusion@upi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Scan using Google Pay, PhonePe or Paytm\nTotal Amount: ₹${total.toStringAsFixed(0)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 25),

            // Order Summary
            const Text(
              'Order Summary',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [

                    ...globalCartItems.map(
                          (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item['name']} × ${item['quantity']}',
                              ),
                            ),
                            Text(
                              '₹${((item['price'] as double) * (item['quantity'] as int)).toStringAsFixed(0)}',
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Divider(),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal'),
                        Text('₹${subtotal.toStringAsFixed(0)}'),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Delivery Fee'),
                        Text('₹${deliveryFee.toStringAsFixed(0)}'),
                      ],
                    ),

                    const Divider(),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₹${total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Place Order Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: placeOrder,
                child: Text(
                  selectedPayment == 'UPI' ? 'Confirm & Place Order' : 'Place Order',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}