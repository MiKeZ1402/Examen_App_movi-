import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  List<dynamic> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  void _fetch() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getCategories();
    
  
    if (!mounted) return; 
    
    setState(() {
      _items = data;
      _isLoading = false;
    });
  }

  void _showViewDialog(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Detalles de la Categoría"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("ID: ${item['category_id'] ?? 'Desconocido'}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Nombre: ${item['category_name'] ?? 'Sin nombre'}"),
            const SizedBox(height: 8),
            Text("Estado: ${item['category_state'] ?? 'Desconocido'}"),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cerrar")),
        ],
      ),
    );
  }

  void _showForm([Map<String, dynamic>? item]) {
    final nameCtrl = TextEditingController(text: item?['category_name']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? "Nueva Categoría" : "Editar Categoría"),
        content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nombre")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () async {
              if (item == null) {
                await ApiService.addCategory({"category_name": nameCtrl.text});
              } else {
                await ApiService.editCategory({
                  "category_id": item['category_id'],
                  "category_name": nameCtrl.text,
                  "category_state": "Activa"
                });
              }
              
              
              if (!mounted) return; 
              Navigator.pop(context);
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
      appBar: AppBar(title: const Text("Categorías")),
      floatingActionButton: FloatingActionButton(onPressed: () => _showForm(), child: const Icon(Icons.add)),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : _items.isEmpty
            ? const Center(child: Text("No hay categorías disponibles"))
            : ListView.builder(
                itemCount: _items.length,
                itemBuilder: (context, i) {
                  final c = _items[i];
                  final nombre = c['category_name']?.toString().trim() ?? '';

                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.category, color: Colors.orange)),
                    title: Text(nombre.isEmpty ? 'Registro vacío' : nombre),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'ver') {
                          _showViewDialog(c);
                        } else if (value == 'editar') {
                          _showForm(c);
                        } else if (value == 'eliminar') {
                          await ApiService.deleteCategory(c['category_id']);
                          
                          
                          if (!mounted) return; 
                          _fetch();
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'ver', child: Text('Ver categoría')),
                        const PopupMenuItem(value: 'editar', child: Text('Editar categoría')),
                        const PopupMenuItem(value: 'eliminar', child: Text('Eliminar categoría', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  );
                },
              ),
    );
  }
}