import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/materia_model.dart';
import '../models/actividad_model.dart';
import '../utils/colors.dart';
import 'formulario_actividad_screen.dart';

class MateriaDetalleScreen extends StatelessWidget {
  final Materia materia;
  const MateriaDetalleScreen({super.key, required this.materia});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final todas = provider.actividades.where((a) => a.materiaId == materia.id).toList();
    final pendientes = todas.where((a) => !a.estaCompletada).toList()
      ..sort((a, b) => a.fechaEntrega.compareTo(b.fechaEntrega));
    final completadas = todas.where((a) => a.estaCompletada).toList();
    final colorMateria = Color(int.parse(materia.colorHex));
    final gradiente = AppColors.gradientePara(materia.colorHex);

    final double progreso = todas.isEmpty ? 0 : completadas.length / todas.length;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Cabecera compacta ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradiente,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Fila: ← Nombre 🗑️
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              materia.nombre,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _confirmarEliminar(context, provider),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.delete_outline, color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Barra de progreso
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: progreso,
                                backgroundColor: Colors.white24,
                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                minHeight: 6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${completadas.length}/${todas.length} tareas',
                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Cuerpo ────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 80),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                // ── Pendientes ────────────────────────────────────────
                _SeccionHeader(
                  titulo: 'Pendientes',
                  count: pendientes.length,
                  color: AppColors.rojo,
                ),
                const SizedBox(height: 6),
                if (pendientes.isEmpty)
                  _EmptySection(
                    icon: Icons.task_alt,
                    mensaje: 'Sin tareas pendientes en esta materia.',
                    color: AppColors.verde,
                  )
                else
                  ...pendientes.map((act) => _TarjetaTarea(
                    actividad: act,
                    colorMateria: colorMateria,
                    esPendiente: true,
                    onCheck: () => provider.marcarTareaComoLista(act, true),
                    onDelete: () => provider.eliminarActividad(act.id!),
                  )),

                const SizedBox(height: 12),

                // ── Completadas ────────────────────────────────────────
                _SeccionHeader(
                  titulo: 'Completadas',
                  count: completadas.length,
                  color: AppColors.verde,
                ),
                const SizedBox(height: 6),
                if (completadas.isEmpty)
                  _EmptySection(
                    icon: Icons.hourglass_empty_rounded,
                    mensaje: 'Aún no has completado tareas.',
                    color: Colors.grey,
                  )
                else
                  ...completadas.map((act) => _TarjetaTarea(
                    actividad: act,
                    colorMateria: colorMateria,
                    esPendiente: false,
                    onCheck: () => provider.marcarTareaComoLista(act, false),
                    onDelete: () => provider.eliminarActividad(act.id!),
                  )),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colorMateria,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FormularioActividadScreen(materiaId: materia.id!),
          ),
        ),
        icon: const Icon(Icons.add_task, color: Colors.white),
        label: const Text('Nueva Tarea', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.rojo),
            SizedBox(width: 8),
            Text('Eliminar Materia'),
          ],
        ),
        content: const Text(
          '¿Estás seguro? Se borrarán también todas las tareas asociadas a esta materia.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.rojo,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              provider.eliminarMateria(materia.id!);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ── Encabezado de sección ─────────────────────────────────────────────────
class _SeccionHeader extends StatelessWidget {
  final String titulo;
  final int count;
  final Color color;
  const _SeccionHeader({required this.titulo, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 20, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 10),
        Text(
          titulo,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

// ── Estado vacío de sección ───────────────────────────────────────────────
class _EmptySection extends StatelessWidget {
  final IconData icon;
  final String mensaje;
  final Color color;
  const _EmptySection({required this.icon, required this.mensaje, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: color.withOpacity(0.5), size: 28),
          const SizedBox(width: 12),
          Text(mensaje, style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
        ],
      ),
    );
  }
}

// ── Tarjeta de tarea ──────────────────────────────────────────────────────
class _TarjetaTarea extends StatelessWidget {
  final Actividad actividad;
  final Color colorMateria;
  final bool esPendiente;
  final VoidCallback onCheck;
  final VoidCallback onDelete;

  const _TarjetaTarea({
    required this.actividad,
    required this.colorMateria,
    required this.esPendiente,
    required this.onCheck,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorUrgencia = esPendiente ? AppColors.urgenciaPor(actividad.fechaEntrega) : AppColors.verde;
    final etiqueta = esPendiente ? AppColors.etiquetaUrgencia(actividad.fechaEntrega) : 'Completada';
    final fecha = actividad.fechaEntrega;
    final fechaStr = '${fecha.day}/${fecha.month}/${fecha.year}  ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: esPendiente
              ? Theme.of(context).cardColor
              : Colors.grey.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          boxShadow: esPendiente
              ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))]
              : [],
          border: Border(left: BorderSide(color: colorUrgencia, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      actividad.titulo,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        decoration: esPendiente ? null : TextDecoration.lineThrough,
                        color: esPendiente ? null : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 13, color: Colors.grey.shade400),
                        const SizedBox(width: 4),
                        Text(fechaStr, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: colorUrgencia.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            etiqueta,
                            style: TextStyle(color: colorUrgencia, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      esPendiente ? Icons.check_circle_outline : Icons.undo_rounded,
                      color: esPendiente ? AppColors.verde : AppColors.amarillo,
                      size: 26,
                    ),
                    onPressed: onCheck,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.rojo, size: 22),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
