import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<dynamic> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  void _fetch() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getProducts();
    setState(() {
      _products = data;
      _isLoading = false;
    });
  }

  
  void _procesarCompra(Map<String, dynamic> item) {
    Navigator.pop(context); 
    
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("🛍️ Confirmar Compra"),
        content: Text("¿Deseas comprar ${item['product_name']} por \$${item['product_price']}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Cancelar", style: TextStyle(color: Colors.red))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context); // Cierra la confirmación
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("✅ ¡Compra realizada con éxito!"),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text("Confirmar y Pagar"),
          )
        ],
      ),
    );
  }

  void _showViewDialog(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Detalles del Producto", textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item['product_image'] != null && item['product_image'].toString().startsWith('http'))
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(item['product_image'], height: 150, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => const Icon(Icons.image_not_supported, size: 100),
                ),
              )
            else
              const Icon(Icons.inventory, size: 100, color: Colors.indigo),
            const SizedBox(height: 15),
            Text("${item['product_name'] ?? 'Sin nombre'}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text("Precio: \$${item['product_price'] ?? '0'}", style: const TextStyle(fontSize: 18, color: Colors.green)),
            const SizedBox(height: 8),
            Text("Estado: ${item['product_state'] ?? 'Desconocido'}", style: const TextStyle(color: Colors.grey)),
          ],
        ),
        actionsAlignment: MainAxisAlignment.spaceAround,
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cerrar")),
          // BOTÓN DE COMPRA
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            onPressed: () => _procesarCompra(item),
            icon: const Icon(Icons.shopping_cart_checkout),
            label: const Text("Comprar"),
          )
        ],
      ),
    );
  }

  void _showForm([Map<String, dynamic>? item]) {
    final nameCtrl = TextEditingController(text: item?['product_name']?.toString() ?? '');
    final priceCtrl = TextEditingController(text: item?['product_price']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? "Nuevo Producto" : "Editar Producto"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nombre")),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: "Precio"), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () async {
              if (item == null) {
                await ApiService.addProduct({
                  "product_name": nameCtrl.text,
                  "product_price": int.tryParse(priceCtrl.text) ?? 0,
                  "product_image": "https://emprendepyme.net/wp-content/uploads/2023/03/cualidades-producto-1200x900.jpg"
                });
              } else {
                await ApiService.editProduct({
                  "product_id": item['product_id'],
                  "product_name": nameCtrl.text,
                  "product_price": int.tryParse(priceCtrl.text) ?? 0,
                  "product_image": item['product_image'] ?? "https://emprendepyme.net/wp-content/uploads/2023/03/cualidades-producto-1200x900.jpg",
                  "product_state": "Activo"
                });
              }
              if (mounted) Navigator.pop(context);
              _fetch();
            },
            child: const Text("Guardar"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100, 
      appBar: AppBar(
        title: const Text("Tienda / Productos"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        onPressed: () => _showForm(), 
        child: const Icon(Icons.add)
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : _products.isEmpty
            ? const Center(child: Text("No hay productos disponibles"))
            : ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: _products.length,
                itemBuilder: (context, i) {
                  final p = _products[i];
                  final nombre = p['product_name']?.toString().trim() ?? '';
                  final precio = p['product_price']?.toString() ?? '0';

                  
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(10),
                      leading: p['product_image'] != null && p['product_image'].toString().startsWith('http')
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(p['product_image'], width: 60, height: 60, fit: BoxFit.cover,
                              errorBuilder: (c,e,s) => const CircleAvatar(child: Icon(Icons.image_not_supported)),
                            ),
                          )
                        : const CircleAvatar(backgroundColor: Colors.indigo, child: Icon(Icons.inventory, color: Colors.white)),
                      title: Text(nombre.isEmpty ? 'Registro en blanco' : nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("\$$precio", style: const TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.w500)),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'ver') {
                            _showViewDialog(p);
                          } else if (value == 'editar') {
                            _showForm(p);
                          } else if (value == 'eliminar') {
                            await ApiService.deleteProduct(p['product_id']);
                            _fetch();
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'ver', child: Row(children: [Icon(Icons.visibility, color: Colors.blue), SizedBox(width: 10), Text('Ver / Comprar')])),
                          const PopupMenuItem(value: 'editar', child: Row(children: [Icon(Icons.edit, color: Colors.orange), SizedBox(width: 10), Text('Editar')])),
                          const PopupMenuItem(value: 'eliminar', child: Row(children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 10), Text('Eliminar', style: TextStyle(color: Colors.red))])),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}