import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import '../models/actividad_model.dart';

class NotificacionesService {
  static final NotificacionesService _instance = NotificacionesService._internal();
  factory NotificacionesService() => _instance;
  NotificacionesService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
  }

  Future<void> requestPermissions() async {
    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestExactAlarmsPermission();
  }

  Future<void> programarRecordatorio(Actividad actividad, String nombreMateria) async {
    if (actividad.id == null) return;
    
    // Calcular 5 horas antes
    final DateTime recordatorioTime = actividad.fechaEntrega.subtract(const Duration(hours: 5));
    
    if (recordatorioTime.isBefore(DateTime.now())) {
      // Si ya pasó el tiempo para el recordatorio de 24 horas, no lo programamos.
      return;
    }

    final int notificationId = actividad.id!;

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: notificationId,
      title: '¡Recordatorio de Studia!',
      body: 'Tarea de $nombreMateria: "${actividad.titulo}" para mañana.',
      scheduledDate: tz.TZDateTime.from(recordatorioTime, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'studia_reminders_channel',
          'Recordatorios de Tareas',
          channelDescription: 'Canal para recordatorios de tareas de Studia',
          importance: Importance.max,
          priority: Priority.high,
          color: Color(0xFF007A3D),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelarRecordatorio(int actividadId) async {
    await flutterLocalNotificationsPlugin.cancel(id: actividadId);
  }
}
