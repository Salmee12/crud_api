import 'package:flutter/material.dart';
import 'package:crud_api/productcontroller.dart';
import 'package:crud_api/widgets/product_card.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ProductController productController = ProductController();

  Future<void> fetchData() async {
    await productController.fetchProduct();
    if (mounted) setState(() {});
  }

  void productDialog(
      BuildContext dialogContext, {
        String? id,
        String? name,
        String? img,
        int? qty,
        int? uniPrice,
        int? totalPrice,
        required bool isUpdate,
      }) {
    final TextEditingController productNameController =
    TextEditingController(text: name ?? '');
    final TextEditingController productIMGController =
    TextEditingController(text: img ?? '');
    final TextEditingController productQTYController =
    TextEditingController(text: qty?.toString() ?? '');
    final TextEditingController productUnitPriceController =
    TextEditingController(text: uniPrice?.toString() ?? '');
    final TextEditingController productTotalPriceController =
    TextEditingController(text: totalPrice?.toString() ?? '');

    print('Attempting to show dialog: isUpdate=$isUpdate');

    showDialog(
      context: dialogContext,
      builder: (context) => AlertDialog(
        title: Text(isUpdate ? 'Update Product' : 'Add Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: productNameController,
                decoration:
                const InputDecoration(labelText: 'Product Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: productIMGController,
                decoration:
                const InputDecoration(labelText: 'Product Image URL'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: productQTYController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantity'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: productUnitPriceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Unit Price'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: productTotalPriceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Total Price'),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      try {
                        final int qty =
                            int.tryParse(productQTYController.text) ?? 0;
                        final int unitPrice =
                            int.tryParse(productUnitPriceController.text) ?? 0;
                        final int totalPrice =
                            int.tryParse(productTotalPriceController.text) ?? 0;

                        bool success = false;
                        if (isUpdate) {
                          success = await productController.UpdateProduct(
                            id!,
                            productNameController.text,
                            productIMGController.text,
                            qty,
                            unitPrice,
                            totalPrice,
                          );
                        } else {
                          success = await productController.createProduct(
                            productNameController.text,
                            productIMGController.text,
                            qty,
                            unitPrice,
                            totalPrice,
                          );
                        }

                        if (success) {
                          await fetchData();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(
                              content: Text(isUpdate
                                  ? 'Product updated successfully!'
                                  : 'Product added successfully!'),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            const SnackBar(
                              content:
                              Text('Operation failed! Please try again.'),
                            ),
                          );
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Product CRUD',
                style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.green.shade800,
          ),
          body: RefreshIndicator(
            onRefresh: fetchData,
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.8,
              ),
              itemCount: productController.products.length,
              itemBuilder: (context, index) {
                final product = productController.products[index];
                return ProductCard(
                  product: product,
                  onDelete: () async {
                    final bool deleted =
                    await productController.DeleteProduct(product.sId!);
                    if (deleted) {
                      await fetchData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Product deleted!')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to delete product.'),
                        ),
                      );
                    }
                  },
                  onEdit: () {
                    productDialog(
                      context,
                      id: product.sId,
                      name: product.productName,
                      img: product.img,
                      qty: product.qty,
                      uniPrice: product.unitPrice,
                      totalPrice: product.totalPrice,
                      isUpdate: true,
                    );
                  },
                );
              },
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.black12,
            onPressed: () => productDialog(context, isUpdate: false),
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}
