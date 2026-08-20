import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/actividad_model.dart';
import '../utils/colors.dart';

class FormularioActividadScreen extends StatefulWidget {
  final int materiaId;
  const FormularioActividadScreen({super.key, required this.materiaId});

  @override
  State<FormularioActividadScreen> createState() => _FormularioActividadScreenState();
}

class _FormularioActividadScreenState extends State<FormularioActividadScreen> {
  final _tituloController = TextEditingController();
  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;

  bool get _formularioCompleto =>
      _tituloController.text.trim().isNotEmpty &&
      _fechaSeleccionada != null &&
      _horaSeleccionada != null;

  String _recordatorioInfo() {
    if (_fechaSeleccionada == null || _horaSeleccionada == null) return '';
    final entrega = DateTime(
      _fechaSeleccionada!.year, _fechaSeleccionada!.month, _fechaSeleccionada!.day,
      _horaSeleccionada!.hour, _horaSeleccionada!.minute,
    );
    final recordatorio = entrega.subtract(const Duration(hours: 5));
    if (recordatorio.isBefore(DateTime.now())) {
      return 'El recordatorio ya no podrá enviarse (menos de 5 h).';
    }
    final meses = ['', 'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    return 'Recordatorio: ${recordatorio.day} ${meses[recordatorio.month]}, '
        '${recordatorio.hour}:${recordatorio.minute.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _tituloController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tituloController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Tarea', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.verde,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [

          // ── Título ──────────────────────────────────────────────────
          _SectionLabel(label: 'Título de la tarea', icon: Icons.edit_note_rounded),
          const SizedBox(height: 8),
          TextField(
            controller: _tituloController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Ej: Entregar informe de laboratorio',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.verde, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),

          const SizedBox(height: 14),

          // ── Fecha ───────────────────────────────────────────────────
          _SectionLabel(label: 'Fecha de entrega', icon: Icons.calendar_month_rounded),
          const SizedBox(height: 8),
          _SelectorCard(
            icon: Icons.calendar_today_rounded,
            iconColor: AppColors.verde,
            titulo: _fechaSeleccionada == null
                ? 'Seleccionar fecha'
                : '${_fechaSeleccionada!.day}/${_fechaSeleccionada!.month}/${_fechaSeleccionada!.year}',
            subtitulo: _fechaSeleccionada == null ? 'Toca para abrir el calendario' : 'Fecha seleccionada',
            seleccionado: _fechaSeleccionada != null,
            onTap: _seleccionarFecha,
          ),

          const SizedBox(height: 10),

          // ── Hora ────────────────────────────────────────────────────
          _SectionLabel(label: 'Hora de entrega', icon: Icons.schedule_rounded),
          const SizedBox(height: 8),
          _SelectorCard(
            icon: Icons.access_time_rounded,
            iconColor: AppColors.verde,
            titulo: _horaSeleccionada == null
                ? 'Seleccionar hora'
                : _horaSeleccionada!.format(context),
            subtitulo: _horaSeleccionada == null ? 'Toca para abrir el reloj' : 'Hora seleccionada',
            seleccionado: _horaSeleccionada != null,
            onTap: _seleccionarHora,
          ),

          // ── Vista previa del recordatorio ────────────────────────────
          if (_fechaSeleccionada != null && _horaSeleccionada != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.verde.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.verde.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active_outlined, color: AppColors.verde, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _recordatorioInfo(),
                      style: const TextStyle(color: AppColors.verde, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 40),

          // ── Botón Guardar ────────────────────────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _formularioCompleto ? AppColors.amarillo : Colors.grey.shade300,
                elevation: _formularioCompleto ? 4 : 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _formularioCompleto ? _guardarTarea : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.save_rounded,
                    color: _formularioCompleto ? Colors.black : Colors.grey,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Guardar Tarea',
                    style: TextStyle(
                      color: _formularioCompleto ? Colors.black : Colors.grey,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _seleccionarFecha() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.verde,
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) setState(() => _fechaSeleccionada = date);
  }

  Future<void> _seleccionarHora() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.verde,
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (time != null) setState(() => _horaSeleccionada = time);
  }

  void _guardarTarea() {
    final fechaHoraFinal = DateTime(
      _fechaSeleccionada!.year, _fechaSeleccionada!.month, _fechaSeleccionada!.day,
      _horaSeleccionada!.hour, _horaSeleccionada!.minute,
    );

    if (fechaHoraFinal.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La fecha y hora de entrega no puede ser en el pasado.'),
          backgroundColor: AppColors.rojo,
        ),
      );
      return;
    }

    Provider.of<AppProvider>(context, listen: false).agregarActividad(
      Actividad(
        materiaId: widget.materiaId,
        titulo: _tituloController.text.trim(),
        fechaEntrega: fechaHoraFinal,
      ),
    );
    Navigator.pop(context);
  }
}

// ── Etiqueta de sección ───────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  final IconData icon;
  const _SectionLabel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.verde),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      ],
    );
  }
}

// ── Tarjeta selector ──────────────────────────────────────────────────────
class _SelectorCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String titulo;
  final String subtitulo;
  final bool seleccionado;
  final VoidCallback onTap;

  const _SelectorCard({
    required this.icon,
    required this.iconColor,
    required this.titulo,
    required this.subtitulo,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: seleccionado ? AppColors.verde.withOpacity(0.07) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: seleccionado ? AppColors.verde : Colors.grey.shade300,
            width: seleccionado ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: seleccionado ? AppColors.verde : null,
                    ),
                  ),
                  Text(subtitulo, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                ],
              ),
            ),
            Icon(
              seleccionado ? Icons.check_circle : Icons.chevron_right,
              color: seleccionado ? AppColors.verde : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
