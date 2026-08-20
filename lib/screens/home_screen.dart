import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/materia_model.dart';
import '../utils/colors.dart';
import 'materia_detalle_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _saludo() {
    final hora = DateTime.now().hour;
    if (hora < 12) return '¡Buenos días! ☀️';
    if (hora < 18) return '¡Buenas tardes! 🌤️';
    return '¡Buenas noches! 🌙';
  }

  String _fechaHoy() {
    const meses = [
      '', 'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    final now = DateTime.now();
    return '${now.day} de ${meses[now.month]} de ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final pendientes = provider.actividades.where((a) => !a.estaCompletada).toList()
      ..sort((a, b) => a.fechaEntrega.compareTo(b.fechaEntrega));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // ── Header Expandible ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 110,
            pinned: true,
            toolbarHeight: 0,
            backgroundColor: AppColors.verde,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF005C2E), AppColors.verde],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Studia',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _saludo(),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          _fechaHoy(),
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Cuerpo ────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                // ── Sección Materias ────────────────────────────────────
                const Text(
                  'Mis Materias',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.verde,
                  ),
                ),
                const SizedBox(height: 8),

                // Grid de materias
                provider.materias.isEmpty
                    ? _widgetVacioMaterias()
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 3 / 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: provider.materias.length,
                        itemBuilder: (context, index) {
                          return _TarjetaMateria(
                            materia: provider.materias[index],
                            pendientesCount: provider.actividades
                                .where((a) => a.materiaId == provider.materias[index].id && !a.estaCompletada)
                                .length,
                            onTap: () => Navigator.push(
                              context,
                              _slideRoute(MateriaDetalleScreen(materia: provider.materias[index])),
                            ),
                          );
                        },
                      ),

                const SizedBox(height: 14),

                // ── Sección Tareas Pendientes ───────────────────────────
                const Text(
                  'Tareas Próximas',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.verde,
                  ),
                ),
                const SizedBox(height: 6),

                pendientes.isEmpty
                    ? _widgetSinTareas()
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: pendientes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final actividad = pendientes[index];
                          final materia = provider.materias.firstWhere(
                            (m) => m.id == actividad.materiaId,
                            orElse: () => Materia(nombre: 'Desconocida', colorHex: '0xFF9E9E9E'),
                          );
                          return _TarjetaTareaPendiente(
                            titulo: actividad.titulo,
                            nombreMateria: materia.nombre,
                            colorMateria: Color(int.parse(materia.colorHex)),
                            fechaEntrega: actividad.fechaEntrega,
                            onCheck: () => provider.marcarTareaComoLista(actividad, true),
                          );
                        },
                      ),

                const SizedBox(height: 10),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.amarillo,
        onPressed: () => _mostrarDialogoNuevaMateria(context, provider),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  // ── Transición slide ──────────────────────────────────────────────────
  PageRouteBuilder _slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  // ── Estado vacío: sin materias ────────────────────────────────────────
  Widget _widgetVacioMaterias() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.school_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            'Aún no tienes materias',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Toca "Nueva" o el botón + para agregar una.',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── Estado vacío: sin tareas ──────────────────────────────────────────
  Widget _widgetSinTareas() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.verde, size: 40),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('¡Todo al día!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('No tienes tareas pendientes.', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
            ],
          )
        ],
      ),
    );
  }

  // ── Diálogo nueva materia ─────────────────────────────────────────────
  void _mostrarDialogoNuevaMateria(BuildContext context, AppProvider provider) {
    final nombreController = TextEditingController();
    String colorSeleccionado = '0xFF007A3D';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Nueva Materia', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Nombre de la materia',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.verde, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Color de la materia', style: TextStyle(fontSize: 13, color: Colors.grey)),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: [
                    '0xFF007A3D', '0xFFFFD700', '0xFFFF0000', '0xFF2196F3', '0xFF9C27B0',
                  ].map((hex) {
                    final color = Color(int.parse(hex));
                    final isSelected = colorSeleccionado == hex;
                    return GestureDetector(
                      onTap: () => setStateDialog(() => colorSeleccionado = hex),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.black : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8, spreadRadius: 2)]
                              : [],
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nombreController.text.isNotEmpty) {
                    provider.agregarMateria(Materia(
                      nombre: nombreController.text,
                      colorHex: colorSeleccionado,
                    ));
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.verde,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Guardar', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        });
      },
    );
  }
}

// ── Widget Tarjeta de Materia ─────────────────────────────────────────────
class _TarjetaMateria extends StatelessWidget {
  final Materia materia;
  final int pendientesCount;
  final VoidCallback onTap;

  const _TarjetaMateria({
    required this.materia,
    required this.pendientesCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gradiente = AppColors.gradientePara(materia.colorHex);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradiente,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gradiente.first.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.book_rounded, color: Colors.white70, size: 24),
                  if (pendientesCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$pendientesCount pendiente${pendientesCount > 1 ? 's' : ''}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
              Text(
                materia.nombre,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Widget Tarjeta Tarea Pendiente ────────────────────────────────────────
class _TarjetaTareaPendiente extends StatelessWidget {
  final String titulo;
  final String nombreMateria;
  final Color colorMateria;
  final DateTime fechaEntrega;
  final VoidCallback onCheck;

  const _TarjetaTareaPendiente({
    required this.titulo,
    required this.nombreMateria,
    required this.colorMateria,
    required this.fechaEntrega,
    required this.onCheck,
  });

  @override
  Widget build(BuildContext context) {
    final colorUrgencia = AppColors.urgenciaPor(fechaEntrega);
    final etiqueta = AppColors.etiquetaUrgencia(fechaEntrega);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2)),
        ],
        border: Border(left: BorderSide(color: colorUrgencia, width: 4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: colorMateria, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(nombreMateria, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: colorUrgencia.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    etiqueta,
                    style: TextStyle(color: colorUrgencia, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: onCheck,
                  child: const Icon(Icons.check_circle_outline, color: AppColors.verde, size: 28),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
