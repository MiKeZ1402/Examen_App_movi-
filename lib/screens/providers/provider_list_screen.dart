import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ProviderListScreen extends StatefulWidget {
  const ProviderListScreen({super.key});

  @override
  State<ProviderListScreen> createState() => _ProviderListScreenState();
}

class _ProviderListScreenState extends State<ProviderListScreen> {
  List<dynamic> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  void _fetch() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getProviders();
    
    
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
        title: const Text("Detalles del Proveedor"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("ID: ${item['provider_id'] ?? 'Desconocido'}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Nombre: ${item['provider_name'] ?? 'Sin nombre'}"),
            const SizedBox(height: 8),
            Text("Apellido: ${item['provider_last_name'] ?? 'Sin apellido'}"),
            const SizedBox(height: 8),
            Text("Correo: ${item['provider_mail'] ?? 'Sin correo'}"),
            const SizedBox(height: 8),
            Text("Estado: ${item['provider_state'] ?? 'Desconocido'}"),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cerrar")),
        ],
      ),
    );
  }

  void _showForm([Map<String, dynamic>? item]) {
    final nameCtrl = TextEditingController(text: item?['provider_name']?.toString() ?? '');
    final lastCtrl = TextEditingController(text: item?['provider_last_name']?.toString() ?? '');
    final mailCtrl = TextEditingController(text: item?['provider_mail']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? "Nuevo Proveedor" : "Editar Proveedor"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nombre")),
              TextField(controller: lastCtrl, decoration: const InputDecoration(labelText: "Apellido")),
              TextField(controller: mailCtrl, decoration: const InputDecoration(labelText: "Correo")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () async {
              final body = {
                "provider_name": nameCtrl.text,
                "provider_last_name": lastCtrl.text,
                "provider_mail": mailCtrl.text,
                "provider_state": "Activo"
              };
              if (item == null) {
                await ApiService.addProvider(body);
              } else {
                body["provider_id"] = item['provider_id'];
                await ApiService.editProvider(body);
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
      appBar: AppBar(title: const Text("Proveedores")),
      floatingActionButton: FloatingActionButton(onPressed: () => _showForm(), child: const Icon(Icons.add)),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : _items.isEmpty
            ? const Center(child: Text("No hay proveedores disponibles"))
            : ListView.builder(
                itemCount: _items.length,
                itemBuilder: (context, i) {
                  final p = _items[i];
                  final nombre = p['provider_name']?.toString().trim() ?? '';
                  final apellido = p['provider_last_name']?.toString().trim() ?? '';
                  final nombreCompleto = '$nombre $apellido'.trim();
                  final correo = p['provider_mail']?.toString() ?? 'Sin correo';

                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.local_shipping, color: Colors.green)),
                    title: Text(nombreCompleto.isEmpty ? 'Registro vacío' : nombreCompleto),
                    subtitle: Text(correo),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'ver') {
                          _showViewDialog(p);
                        } else if (value == 'editar') {
                          _showForm(p);
                        } else if (value == 'eliminar') {
                          await ApiService.deleteProvider(p['provider_id']);
                          
                        
                          if (!mounted) return;
                          _fetch();
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'ver', child: Text('Ver proveedor')),
                        const PopupMenuItem(value: 'editar', child: Text('Editar proveedor')),
                        const PopupMenuItem(value: 'eliminar', child: Text('Eliminar proveedor', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  );
                },
              ),
    );
  }
}