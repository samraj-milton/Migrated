import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class ProductListScreen extends StatefulWidget {
  const ProductListScreen({Key? key}) : super(key: key);

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<dynamic> _products = [];
  bool _loading = true;
  String? _error;

  Future<void> _fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5000/api/Products'),
      );
      if (response.statusCode == 200) {
        setState(() {
          _products = jsonDecode(response.body);
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load products';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _loading = false;
      });
    }
  }

  Future<void> _addProduct(Map<String, dynamic> product) async {
    final response = await http.post(
      Uri.parse('http://localhost:5000/api/Products'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product),
    );
    if (response.statusCode == 200) {
      _fetchProducts();
    } else {
      setState(() {
        _error = 'Failed to add product';
      });
    }
  }

  Future<void> _editProduct(int id, Map<String, dynamic> product) async {
    final response = await http.put(
      Uri.parse('http://localhost:5000/api/Products/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product),
    );
    if (response.statusCode == 200) {
      _fetchProducts();
    } else {
      setState(() {
        _error = 'Failed to edit product';
      });
    }
  }

  Future<void> _deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('http://localhost:5000/api/Products/$id'),
    );
    if (response.statusCode == 200) {
      _fetchProducts();
    } else {
      setState(() {
        _error = 'Failed to delete product';
      });
    }
  }

  void _showProductDialog({Map<String, dynamic>? product}) {
    final nameController = TextEditingController(text: product?['Name'] ?? '');
    final priceController = TextEditingController(text: product?['Price']?.toString() ?? '');
    final descController = TextEditingController(text: product?['Description'] ?? '');
    final catController = TextEditingController(text: product?['Category'] ?? '');
    final stockController = TextEditingController(text: product?['Stock']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(product == null ? 'Add Product' : 'Edit Product'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextField(
                  controller: catController,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                TextField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: 'Stock'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final newProduct = {
                  'Name': nameController.text,
                  'Price': double.tryParse(priceController.text) ?? 0,
                  'Description': descController.text,
                  'Category': catController.text,
                  'Stock': int.tryParse(stockController.text) ?? 0,
                };
                if (product == null) {
                  _addProduct(newProduct);
                } else {
                  _editProduct(product['Id'], {...product, ...newProduct});
                }
                Navigator.pop(context);
              },
              child: Text(product == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    final double fontSize = MediaQuery.of(context).size.width >= 768 ? 16 : 14;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product List'),
        backgroundColor: const Color(0xFF258cfb),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF258cfb),
        onPressed: () => _showProductDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text('Product List', style: TextStyle(fontSize: fontSize + 6, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          Expanded(
                            child: ListView.builder(
                              itemCount: _products.length,
                              itemBuilder: (context, index) {
                                final product = _products[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  child: ListTile(
                                    title: Text(product['Name'] ?? '', style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSize)),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Price: ${product['Price'] ?? ''}', style: TextStyle(fontSize: fontSize)),
                                        Text('Description: ${product['Description'] ?? ''}', style: TextStyle(fontSize: fontSize)),
                                        Text('Category: ${product['Category'] ?? ''}', style: TextStyle(fontSize: fontSize)),
                                        Text('Stock: ${product['Stock'] ?? ''}', style: TextStyle(fontSize: fontSize)),
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Color(0xFF258cfb)),
                                          onPressed: () => _showProductDialog(product: product),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.red),
                                          onPressed: () => _deleteProduct(product['Id']),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}
// ...existing code...
