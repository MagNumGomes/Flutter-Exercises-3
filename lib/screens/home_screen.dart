import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final exercises = [
      {'label': 'Exercício 1', 'desc': 'Perfil de Usuário (JSON)', 'route': '/exercicio1', 'icon': Icons.person_outline},
      {'label': 'Exercício 2', 'desc': 'Gerenciador de Despesas (JSON)', 'route': '/exercicio2', 'icon': Icons.attach_money},
      {'label': 'Exercício 3', 'desc': 'Registro de Frequência (SQLite)', 'route': '/exercicio3', 'icon': Icons.checklist_rtl},
      {'label': 'Exercício 4', 'desc': 'Controle de Estoque (SQLite)', 'route': '/exercicio4', 'icon': Icons.inventory_2_outlined},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Atividades'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Módulos',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: exercises.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final exercise = exercises[index];
                  return Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: Icon(exercise['icon'] as IconData, size: 32, color: Theme.of(context).colorScheme.primary),
                      title: Text(exercise['label'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(exercise['desc'] as String),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.of(context).pushNamed(exercise['route'] as String);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}