import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const DoctorAppointmentApp());
}

class DoctorAppointmentApp extends StatelessWidget {
  const DoctorAppointmentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Doctor Appointment App',
      theme: CupertinoThemeData(
        primaryColor: CupertinoColors.systemBlue,
        brightness: Brightness.light,
      ),
      home: MainTabView(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainTabView extends StatelessWidget {
  const MainTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.calendar_today),
            label: 'Citas',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.doc_text_search),
            label: 'Expediente',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person_2),
            label: 'Doctores',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chat_bubble_2),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
      tabBuilder: (BuildContext context, int index) {
        switch (index) {
          case 0:
            return const AppointmentTab();
          case 1:
            return const MedicalRecordsTab();
          case 2:
            return const DoctorsTab();
          case 3:
            return const ChatTab();
          case 4:
            return const SettingsTab();
          default:
            return const AppointmentTab();
        }
      },
    );
  }
}

// Pestaña de Citas Médicas
class AppointmentTab extends StatefulWidget {
  const AppointmentTab({super.key});

  @override
  State<AppointmentTab> createState() => _AppointmentTabState();
}

class _AppointmentTabState extends State<AppointmentTab> {
  bool _notificationsEnabled = true;
  bool _emergencyMode = false;
  String _patientName = '';
  String _selectedDoctor = 'Dr. García';
  DateTime _selectedDate = DateTime.now();
  String _selectedTime = '10:00 AM';
  bool _isLoading = false;
  String _appointmentType = 'Consulta General';
  String _notes = '';

  final List<String> _doctors = [
    'Dr. García - Cardiología',
    'Dr. López - Dermatología',
    'Dr. Martínez - Pediatría',
    'Dr. Rodríguez - Neurología',
    'Dr. Fernández - Oncología',
    'Dra. Sánchez - Ginecología',
    'Dr. Torres - Traumatología',
  ];

  final List<String> _timeSlots = [
    '8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM',
    '2:00 PM', '3:00 PM', '4:00 PM', '5:00 PM', '6:00 PM'
  ];

  final List<String> _appointmentTypes = [
    'Consulta General',
    'Seguimiento',
    'Emergencia',
    'Exámenes',
    'Cirugía Menor',
    'Revisión Anual'
  ];

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Agendar Cita Médica'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _showQuickActions(context),
              child: const Icon(CupertinoIcons.ellipsis_circle),
            ),
            backgroundColor: _emergencyMode 
                ? CupertinoColors.systemRed.withOpacity(0.1)
                : null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Switch de Modo Emergencia
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _emergencyMode 
                          ? CupertinoColors.systemRed.withOpacity(0.1)
                          : CupertinoColors.systemGrey6,
                      borderRadius: BorderRadius.circular(12),
                      border: _emergencyMode 
                          ? Border.all(color: CupertinoColors.systemRed, width: 2)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _emergencyMode 
                              ? CupertinoIcons.alarm_fill 
                              : CupertinoIcons.alarm,
                          color: _emergencyMode 
                              ? CupertinoColors.systemRed 
                              : CupertinoColors.activeBlue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _emergencyMode 
                                ? 'MODO EMERGENCIA ACTIVADO'
                                : 'Activar Modo Emergencia',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: _emergencyMode 
                                  ? CupertinoColors.systemRed 
                                  : CupertinoColors.label,
                            ),
                          ),
                        ),
                        CupertinoSwitch(
                          value: _emergencyMode,
                          activeColor: CupertinoColors.systemRed,
                          onChanged: (bool value) {
                            setState(() => _emergencyMode = value);
                            HapticFeedback.mediumImpact();
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Información del Paciente
                  _buildSectionTitle('Información del Paciente'),
                  const SizedBox(height: 12),
                  
                  CupertinoTextField(
                    placeholder: 'Nombre completo del paciente',
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Icon(CupertinoIcons.person, color: CupertinoColors.systemGrey),
                    ),
                    onChanged: (value) => setState(() => _patientName = value),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemGrey6,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Selector de Doctor y Especialidad
                  _buildSectionTitle('Doctor y Especialidad'),
                  const SizedBox(height: 12),
                  
                  _buildSelectionButton(
                    _selectedDoctor,
                    CupertinoIcons.person_badge_plus,
                    () => _showDoctorPicker(context),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Tipo de Cita
                  _buildSectionTitle('Tipo de Cita'),
                  const SizedBox(height: 12),
                  
                  _buildSelectionButton(
                    _appointmentType,
                    CupertinoIcons.doc_text,
                    () => _showAppointmentTypePicker(context),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Fecha y Hora
                  _buildSectionTitle('Fecha y Hora de la Cita'),
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _buildSelectionButton(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          CupertinoIcons.calendar,
                          () => _showDatePicker(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSelectionButton(
                          _selectedTime,
                          CupertinoIcons.clock,
                          () => _showTimePicker(context),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Notas adicionales
                  _buildSectionTitle('Notas Adicionales (Opcional)'),
                  const SizedBox(height: 12),
                  
                  CupertinoTextField(
                    placeholder: 'Describe tus síntomas o motivo de consulta...',
                    maxLines: 4,
                    onChanged: (value) => setState(() => _notes = value),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemGrey6,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.all(12.0),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Configuraciones
                  _buildSectionTitle('Configuraciones'),
                  const SizedBox(height: 12),
                  
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemGrey6,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _notificationsEnabled 
                                      ? CupertinoIcons.bell_fill 
                                      : CupertinoIcons.bell_slash,
                                  color: _notificationsEnabled 
                                      ? CupertinoColors.activeBlue 
                                      : CupertinoColors.systemGrey,
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Notificaciones Push',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            CupertinoSwitch(
                              value: _notificationsEnabled,
                              onChanged: (bool value) {
                                setState(() => _notificationsEnabled = value);
                                HapticFeedback.lightImpact();
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => _showReminderSettings(context),
                          child: Row(
                            children: [
                              const Icon(CupertinoIcons.alarm, color: CupertinoColors.activeBlue),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Configurar Recordatorios',
                                  style: TextStyle(color: CupertinoColors.label),
                                ),
                              ),
                              const Icon(CupertinoIcons.chevron_right, color: CupertinoColors.systemGrey),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Botones de Acción
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoButton.filled(
                          borderRadius: BorderRadius.circular(12),
                          onPressed: _patientName.isNotEmpty && !_isLoading 
                              ? () => _bookAppointment(context) 
                              : null,
                          child: _isLoading
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const CupertinoActivityIndicator(color: CupertinoColors.white),
                                    const SizedBox(width: 12),
                                    Text(_emergencyMode 
                                        ? 'Agendando Emergencia...' 
                                        : 'Agendando Cita...'),
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(_emergencyMode 
                                        ? CupertinoIcons.alarm_fill 
                                        : CupertinoIcons.checkmark_circle),
                                    const SizedBox(width: 8),
                                    Text(_emergencyMode 
                                        ? 'Agendar Cita de Emergencia' 
                                        : 'Agendar Cita'),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoButton(
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(CupertinoIcons.eye),
                              SizedBox(width: 8),
                              Text('Ver Mis Citas'),
                            ],
                          ),
                          onPressed: () => _showMyAppointments(context),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: CupertinoColors.label,
      ),
    );
  }

  Widget _buildSelectionButton(String text, IconData icon, VoidCallback onPressed) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: CupertinoColors.systemGrey6,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: CupertinoColors.systemGrey4),
        ),
        child: Row(
          children: [
            Icon(icon, color: CupertinoColors.activeBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: CupertinoColors.label,
                  fontSize: 16,
                ),
              ),
            ),
            const Icon(CupertinoIcons.chevron_down, 
                 color: CupertinoColors.systemGrey, size: 16),
          ],
        ),
      ),
    );
  }

  void _showQuickActions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Acciones Rápidas'),
        message: const Text('Selecciona una opción'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _clearForm();
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.refresh),
                SizedBox(width: 8),
                Text('Limpiar Formulario'),
              ],
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _saveAsDraft();
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.doc),
                SizedBox(width: 8),
                Text('Guardar Borrador'),
              ],
            ),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showDoctorPicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      child: const Text('Cancelar'),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text('Seleccionar Doctor', 
                         style: TextStyle(fontWeight: FontWeight.w600)),
                    CupertinoButton(
                      child: const Text('Listo'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 32,
                  onSelectedItemChanged: (index) {
                    setState(() => _selectedDoctor = _doctors[index]);
                    HapticFeedback.selectionClick();
                  },
                  children: _doctors.map((doctor) => Text(doctor)).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAppointmentTypePicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Tipo de Cita'),
        message: const Text('Selecciona el tipo de consulta'),
        actions: _appointmentTypes.map((type) => 
          CupertinoActionSheetAction(
            onPressed: () {
              setState(() => _appointmentType = type);
              Navigator.pop(context);
              HapticFeedback.selectionClick();
            },
            child: Text(type),
          ),
        ).toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      child: const Text('Cancelar'),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text('Seleccionar Fecha', 
                         style: TextStyle(fontWeight: FontWeight.w600)),
                    CupertinoButton(
                      child: const Text('Listo'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: _selectedDate,
                  minimumDate: DateTime.now(),
                  maximumDate: DateTime.now().add(const Duration(days: 365)),
                  onDateTimeChanged: (newDate) {
                    setState(() => _selectedDate = newDate);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTimePicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Horarios Disponibles'),
        message: const Text('Selecciona la hora preferida'),
        actions: _timeSlots.map((time) => 
          CupertinoActionSheetAction(
            onPressed: () {
              setState(() => _selectedTime = time);
              Navigator.pop(context);
              HapticFeedback.selectionClick();
            },
            child: Text(time),
          ),
        ).toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showReminderSettings(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Recordatorios'),
        content: const Text(
          'Configuraremos recordatorios automáticos:\n\n'
          '• 24 horas antes\n'
          '• 2 horas antes\n'
          '• 30 minutos antes'
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _bookAppointment(BuildContext context) async {
    if (_patientName.isEmpty) {
      _showAlert(context, 'Error', 'Por favor ingresa el nombre del paciente');
      return;
    }

    setState(() => _isLoading = true);
    
    // Simular proceso de agendamiento
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() => _isLoading = false);
    
    HapticFeedback.heavyImpact();
    
    final formattedDate = '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';
    
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_emergencyMode 
                ? CupertinoIcons.alarm_fill 
                : CupertinoIcons.checkmark_circle_fill, 
                color: _emergencyMode 
                ? CupertinoColors.systemRed 
                : CupertinoColors.systemGreen),
            const SizedBox(width: 8),
            Text(_emergencyMode ? '¡Emergencia Agendada!' : '¡Cita Agendada!'),
          ],
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(
            'Paciente: $_patientName\n'
            'Doctor: $_selectedDoctor\n'
            'Tipo: $_appointmentType\n'
            'Fecha: $formattedDate\n'
            'Hora: $_selectedTime\n'
            'Notificaciones: ${_notificationsEnabled ? "Activadas" : "Desactivadas"}'
            '${_notes.isNotEmpty ? "\n\nNotas: $_notes" : ""}'
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              _addToCalendar();
            },
            child: const Text('Agregar al Calendario'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            isDefaultAction: true,
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showMyAppointments(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Mis Próximas Citas'),
        content: const Text(
          'Tienes 3 citas programadas:\n\n'
          '• Dr. García - Mañana 10:00 AM\n'
          '• Dra. López - Viernes 2:00 PM\n'
          '• Dr. Martínez - 25 Nov 9:00 AM'
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Info', 'Vista detallada próximamente');
            },
            child: const Text('Ver Detalles'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _clearForm() {
    setState(() {
      _patientName = '';
      _selectedDoctor = _doctors.first;
      _selectedDate = DateTime.now();
      _selectedTime = _timeSlots.first;
      _appointmentType = _appointmentTypes.first;
      _notes = '';
      _emergencyMode = false;
    });
    HapticFeedback.mediumImpact();
    _showAlert(context, 'Listo', 'Formulario limpiado correctamente');
  }

  void _saveAsDraft() {
    HapticFeedback.lightImpact();
    _showAlert(context, 'Guardado', 'Borrador guardado exitosamente');
  }

  void _addToCalendar() {
    _showAlert(context, 'Calendario', '¡Cita agregada al calendario!');
  }

  void _showAlert(BuildContext context, String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// Pestaña de Expedientes Médicos
class MedicalRecordsTab extends StatefulWidget {
  const MedicalRecordsTab({super.key});

  @override
  State<MedicalRecordsTab> createState() => _MedicalRecordsTabState();
}

class _MedicalRecordsTabState extends State<MedicalRecordsTab> {
  String _searchText = '';
  bool _showAllRecords = false;
  
  final List<Map<String, dynamic>> _medicalRecords = [
    {
      'date': '2024-11-08',
      'doctor': 'Dr. García',
      'type': 'Consulta Cardiológica',
      'diagnosis': 'Control rutinario - Todo normal',
      'status': 'Completado',
      'icon': CupertinoIcons.heart_fill,
      'color': CupertinoColors.systemRed,
    },
    {
      'date': '2024-10-15',
      'doctor': 'Dra. López',
      'type': 'Revisión Dermatológica',
      'diagnosis': 'Revisión de lunares - Sin novedades',
      'status': 'Completado',
      'icon': CupertinoIcons.eye_fill,
      'color': CupertinoColors.systemOrange,
    },
    {
      'date': '2024-09-22',
      'doctor': 'Dr. Martínez',
      'type': 'Control Pediátrico',
      'diagnosis': 'Desarrollo normal para la edad',
      'status': 'Completado',
      'icon': CupertinoIcons.smiley_fill,
      'color': CupertinoColors.systemGreen,
    },
    {
      'date': '2024-08-10',
      'doctor': 'Dr. Rodríguez',
      'type': 'Evaluación Neurológica',
      'diagnosis': 'Exámenes pendientes',
      'status': 'En proceso',
      'icon': CupertinoIcons.person_crop_circle,
      'color': CupertinoColors.systemBlue,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredRecords = _medicalRecords.where((record) {
      final matchesSearch = _searchText.isEmpty ||
          record['type'].toLowerCase().contains(_searchText.toLowerCase()) ||
          record['doctor'].toLowerCase().contains(_searchText.toLowerCase());
      return matchesSearch;
    }).toList();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(
            largeTitle: Text('Expediente Médico'),
            trailing: Icon(CupertinoIcons.add_circled),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Barra de búsqueda
                  CupertinoSearchTextField(
                    placeholder: 'Buscar en expediente...',
                    onChanged: (value) => setState(() => _searchText = value),
                  ),
                  const SizedBox(height: 16),
                  
                  // Toggle para mostrar todos los registros
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemGrey6,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(CupertinoIcons.doc_text, color: CupertinoColors.activeBlue),
                            SizedBox(width: 12),
                            Text('Mostrar historial completo', 
                                 style: TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        CupertinoSwitch(
                          value: _showAllRecords,
                          onChanged: (value) {
                            setState(() => _showAllRecords = value);
                            HapticFeedback.lightImpact();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Estadísticas rápidas
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatsCard('Total Consultas', '12', CupertinoIcons.doc_text_fill, CupertinoColors.systemBlue),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatsCard('Este Año', '8', CupertinoIcons.calendar, CupertinoColors.systemGreen),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (!_showAllRecords && index >= 3) return const SizedBox.shrink();
                if (index >= filteredRecords.length) return const SizedBox.shrink();
                
                final record = filteredRecords[index];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _showRecordDetail(context, record),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: CupertinoColors.systemGrey4),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: record['color'].withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(record['icon'], color: record['color'], size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record['type'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  record['doctor'],
                                  style: const TextStyle(
                                    color: CupertinoColors.activeBlue,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      record['date'],
                                      style: const TextStyle(
                                        color: CupertinoColors.systemGrey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: record['status'] == 'Completado' 
                                            ? CupertinoColors.systemGreen
                                            : CupertinoColors.systemOrange,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        record['status'],
                                        style: const TextStyle(
                                          color: CupertinoColors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(CupertinoIcons.chevron_right, color: CupertinoColors.systemGrey),
                        ],
                      ),
                    ),
                  ),
                );
              },
              childCount: _showAllRecords ? filteredRecords.length : 
                          (filteredRecords.length > 3 ? 3 : filteredRecords.length),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: CupertinoColors.systemGrey,
            ),
          ),
        ],
      ),
    );
  }

  void _showRecordDetail(BuildContext context, Map<String, dynamic> record) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(record['type']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text('Doctor: ${record['doctor']}'),
            const SizedBox(height: 8),
            Text('Fecha: ${record['date']}'),
            const SizedBox(height: 8),
            Text('Diagnóstico: ${record['diagnosis']}'),
            const SizedBox(height: 8),
            Text('Estado: ${record['status']}'),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Descarga', 'Descargando reporte en PDF...');
            },
            child: const Text('Descargar PDF'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showAlert(BuildContext context, String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// Pestaña de Doctores
class DoctorsTab extends StatefulWidget {
  const DoctorsTab({super.key});

  @override
  State<DoctorsTab> createState() => _DoctorsTabState();
}

class _DoctorsTabState extends State<DoctorsTab> {
  String _searchText = '';
  String _selectedSpecialty = 'Todas';
  
  final List<String> _specialties = [
    'Todas', 'Cardiología', 'Dermatología', 'Neurología', 
    'Pediatría', 'Oncología', 'Ginecología', 'Traumatología'
  ];
  
  final List<Map<String, dynamic>> _doctors = [
    {
      'name': 'Dr. Miguel García',
      'specialty': 'Cardiología',
      'rating': 4.9,
      'experience': '15 años',
      'available': true,
      'consultations': 1250,
      'nextAvailable': 'Hoy 3:00 PM',
      'avatar': '👨‍⚕️',
      'color': CupertinoColors.systemRed,
    },
    {
      'name': 'Dra. Sara López',
      'specialty': 'Dermatología',
      'rating': 4.8,
      'experience': '12 años',
      'available': false,
      'consultations': 980,
      'nextAvailable': 'Mañana 10:00 AM',
      'avatar': '👩‍⚕️',
      'color': CupertinoColors.systemOrange,
    },
    {
      'name': 'Dr. Carlos Martínez',
      'specialty': 'Pediatría',
      'rating': 4.9,
      'experience': '8 años',
      'available': true,
      'consultations': 750,
      'nextAvailable': 'Hoy 5:00 PM',
      'avatar': '👨‍⚕️',
      'color': CupertinoColors.systemGreen,
    },
    {
      'name': 'Dr. Luis Rodríguez',
      'specialty': 'Neurología',
      'rating': 4.7,
      'experience': '20 años',
      'available': true,
      'consultations': 1100,
      'nextAvailable': 'Mañana 2:00 PM',
      'avatar': '👨‍⚕️',
      'color': CupertinoColors.systemBlue,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredDoctors = _doctors.where((doctor) {
      final matchesSearch = _searchText.isEmpty ||
          doctor['name'].toLowerCase().contains(_searchText.toLowerCase()) ||
          doctor['specialty'].toLowerCase().contains(_searchText.toLowerCase());
      final matchesSpecialty = _selectedSpecialty == 'Todas' || 
          doctor['specialty'] == _selectedSpecialty;
      return matchesSearch && matchesSpecialty;
    }).toList();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Nuestros Doctores'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _showFilterOptions(context),
              child: const Icon(CupertinoIcons.slider_horizontal_3),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Barra de búsqueda
                  CupertinoSearchTextField(
                    placeholder: 'Buscar doctores...',
                    onChanged: (value) => setState(() => _searchText = value),
                  ),
                  const SizedBox(height: 16),
                  
                  // Selector de especialidad
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _showSpecialtyPicker(context),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey6,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(CupertinoIcons.heart, color: CupertinoColors.activeBlue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text('Especialidad: $_selectedSpecialty', 
                                 style: const TextStyle(color: CupertinoColors.label)),
                          ),
                          const Icon(CupertinoIcons.chevron_down, color: CupertinoColors.systemGrey),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index >= filteredDoctors.length) return null;
                final doctor = filteredDoctors[index];
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _showDoctorProfile(context, doctor),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CupertinoColors.systemGrey4),
                      ),
                      child: Row(
                        children: [
                          // Avatar del doctor
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: doctor['color'].withOpacity(0.1),
                              borderRadius: BorderRadius.circular(35),
                            ),
                            child: Center(
                              child: Text(doctor['avatar'], style: const TextStyle(fontSize: 32)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          
                          // Información del doctor
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        doctor['name'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: doctor['available'] 
                                            ? CupertinoColors.systemGreen
                                            : CupertinoColors.systemGrey,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        doctor['available'] ? 'Disponible' : 'Ocupado',
                                        style: const TextStyle(
                                          color: CupertinoColors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  doctor['specialty'],
                                  style: TextStyle(
                                    color: doctor['color'],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(CupertinoIcons.star_fill, 
                                         color: CupertinoColors.systemYellow, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${doctor['rating']} • ${doctor['experience']}',
                                      style: const TextStyle(
                                        color: CupertinoColors.systemGrey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Próximo: ${doctor['nextAvailable']}',
                                  style: const TextStyle(
                                    color: CupertinoColors.activeBlue,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(width: 8),
                          const Icon(CupertinoIcons.chevron_right, color: CupertinoColors.systemGrey),
                        ],
                      ),
                    ),
                  ),
                );
              },
              childCount: filteredDoctors.length,
            ),
          ),
        ],
      ),
    );
  }

  void _showSpecialtyPicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Seleccionar Especialidad'),
        message: const Text('Filtra doctores por especialidad'),
        actions: _specialties.map((specialty) => 
          CupertinoActionSheetAction(
            onPressed: () {
              setState(() => _selectedSpecialty = specialty);
              Navigator.pop(context);
              HapticFeedback.selectionClick();
            },
            child: Text(specialty),
          ),
        ).toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showFilterOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Filtros Avanzados'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Filtro', 'Mostrando solo doctores disponibles hoy');
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.checkmark_circle),
                SizedBox(width: 8),
                Text('Disponibles Hoy'),
              ],
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Filtro', 'Ordenado por calificación más alta');
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.star_fill),
                SizedBox(width: 8),
                Text('Mejor Calificados'),
              ],
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Filtro', 'Ordenado por experiencia');
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.time),
                SizedBox(width: 8),
                Text('Más Experiencia'),
              ],
            ),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showDoctorProfile(BuildContext context, Map<String, dynamic> doctor) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(doctor['name']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(doctor['avatar'], style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('${doctor['specialty']}\n'
                 'Experiencia: ${doctor['experience']}\n'
                 'Calificación: ${doctor['rating']}/5.0\n'
                 'Consultas realizadas: ${doctor['consultations']}\n'
                 'Próximo disponible: ${doctor['nextAvailable']}'),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Cita', 'Redirigiendo a agendar cita...');
            },
            child: const Text('Agendar Cita'),
          ),
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Chat', 'Iniciando chat médico...');
            },
            child: const Text('Chatear'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showAlert(BuildContext context, String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// Pestaña de Chat
class ChatTab extends StatefulWidget {
  const ChatTab({super.key});

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      'text': '¡Hola! Soy tu asistente médico virtual. ¿En qué puedo ayudarte hoy?',
      'isBot': true,
      'time': '09:30 AM',
      'avatar': '🤖'
    },
    {
      'text': 'Tengo una pregunta sobre mi próxima cita',
      'isBot': false,
      'time': '09:31 AM',
      'avatar': '👤'
    },
    {
      'text': 'Por supuesto, estaré encantado de ayudarte. ¿Qué te gustaría saber sobre tu cita?',
      'isBot': true,
      'time': '09:31 AM',
      'avatar': '🤖'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Column(
        children: [
          // Header del chat
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              bottom: 16,
            ),
            decoration: const BoxDecoration(
              color: CupertinoColors.systemGrey6,
              border: Border(bottom: BorderSide(color: CupertinoColors.systemGrey4)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: CupertinoColors.activeBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('🤖', style: TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Asistente Médico',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                      Text(
                        'En línea • Respuesta inmediata',
                        style: TextStyle(color: CupertinoColors.systemGreen, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _showChatOptions(context),
                  child: const Icon(CupertinoIcons.phone),
                ),
              ],
            ),
          ),
          
          // Lista de mensajes
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          
          // Input de mensaje
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: CupertinoColors.systemGrey6,
              border: Border(top: BorderSide(color: CupertinoColors.systemGrey4)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _showAttachmentOptions(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: CupertinoColors.activeBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(CupertinoIcons.add, color: CupertinoColors.activeBlue),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: CupertinoColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: CupertinoColors.systemGrey4),
                      ),
                      child: CupertinoTextField(
                        controller: _messageController,
                        placeholder: 'Escribe tu mensaje...',
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (text) => _sendMessage(),
                        decoration: const BoxDecoration(),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: CupertinoColors.activeBlue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(CupertinoIcons.paperplane_fill, color: CupertinoColors.white),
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

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isBot = message['isBot'] as bool;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isBot) ...[
            Container(
              margin: const EdgeInsets.only(right: 8, bottom: 8),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: CupertinoColors.activeBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(message['avatar'], style: const TextStyle(fontSize: 16)),
            ),
          ],
          
          Flexible(
            child: Column(
              crossAxisAlignment: isBot ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isBot 
                        ? CupertinoColors.systemGrey5 
                        : CupertinoColors.activeBlue,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isBot ? 4 : 18),
                      bottomRight: Radius.circular(isBot ? 18 : 4),
                    ),
                  ),
                  child: Text(
                    message['text'],
                    style: TextStyle(
                      color: isBot ? CupertinoColors.black : CupertinoColors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message['time'],
                  style: const TextStyle(
                    fontSize: 11,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
              ],
            ),
          ),
          
          if (!isBot) ...[
            Container(
              margin: const EdgeInsets.only(left: 8, bottom: 8),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: CupertinoColors.systemGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(message['avatar'], style: const TextStyle(fontSize: 16)),
            ),
          ],
        ],
      ),
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      final now = DateTime.now();
      final timeString = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      
      setState(() {
        _messages.add({
          'text': _messageController.text.trim(),
          'isBot': false,
          'time': timeString,
          'avatar': '👤'
        });
      });
      
      final userMessage = _messageController.text.trim();
      _messageController.clear();
      
      // Simular respuesta del bot
      Future.delayed(const Duration(seconds: 1), () {
        String botResponse = _generateBotResponse(userMessage);
        
        setState(() {
          _messages.add({
            'text': botResponse,
            'isBot': true,
            'time': timeString,
            'avatar': '🤖'
          });
        });
      });
    }
  }

  String _generateBotResponse(String userMessage) {
    final message = userMessage.toLowerCase();
    
    if (message.contains('cita') || message.contains('appointment')) {
      return 'Te puedo ayudar con información sobre tus citas. ¿Quieres ver tus próximas citas, agendar una nueva, o modificar una existente?';
    } else if (message.contains('dolor') || message.contains('síntoma')) {
      return 'Entiendo tu preocupación. Te recomiendo agendar una consulta con un especialista. ¿Te gustaría que te ayude a encontrar el doctor más apropiado?';
    } else if (message.contains('medicamento') || message.contains('medicina')) {
      return 'Para información sobre medicamentos, es importante consultar con tu médico. ¿Tienes alguna pregunta específica que pueda responder?';
    } else if (message.contains('gracias') || message.contains('thank')) {
      return '¡De nada! Estoy aquí para ayudarte. ¿Hay algo más en lo que pueda asistirte?';
    } else {
      return 'Entiendo. ¿Podrías ser más específico sobre lo que necesitas? Puedo ayudarte con citas médicas, información general de salud, o conectarte con el doctor apropiado.';
    }
  }

  void _showAttachmentOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Adjuntar Archivo'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Cámara', 'Abriendo cámara para tomar foto...');
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.camera),
                SizedBox(width: 8),
                Text('Tomar Foto'),
              ],
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Galería', 'Seleccionando imagen de galería...');
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.photo),
                SizedBox(width: 8),
                Text('Seleccionar Imagen'),
              ],
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Documento', 'Seleccionando documento...');
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.doc),
                SizedBox(width: 8),
                Text('Subir Documento'),
              ],
            ),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showChatOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Opciones de Contacto'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Llamada', 'Iniciando llamada de voz...');
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.phone),
                SizedBox(width: 8),
                Text('Llamada de Voz'),
              ],
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Video', 'Iniciando videollamada...');
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.video_camera),
                SizedBox(width: 8),
                Text('Videollamada'),
              ],
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Emergencia', 'Conectando con servicio de emergencias...');
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.alarm),
                SizedBox(width: 8),
                Text('Emergencia Médica'),
              ],
            ),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showAlert(BuildContext context, String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// Pestaña de Configuración
class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  bool _darkMode = false;
  bool _notifications = true;
  bool _biometricAuth = false;
  bool _autoBackup = true;
  double _fontSize = 1.0;
  String _language = 'Español';

  final List<String> _languages = ['Español', 'English', 'Português', 'Français'];

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(
            largeTitle: Text('Configuración'),
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Perfil del usuario
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: CupertinoColors.activeBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: CupertinoColors.activeBlue,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Center(
                          child: Text('👤', style: TextStyle(fontSize: 30)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Juan Pérez',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'juan.perez@email.com',
                              style: TextStyle(color: CupertinoColors.systemGrey),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Paciente desde 2020',
                              style: TextStyle(color: CupertinoColors.activeBlue, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => _showProfileOptions(context),
                        child: const Icon(CupertinoIcons.pencil_circle, size: 24),
                      ),
                    ],
                  ),
                ),

                // Sección de Cuenta
                _buildSettingsSection(
                  'CUENTA',
                  [
                    _buildSettingsTile(
                      'Información Personal',
                      CupertinoIcons.person_circle,
                      () => _showAlert(context, 'Perfil', 'Configuración de perfil próximamente'),
                    ),
                    _buildSettingsTile(
                      'Información Médica',
                      CupertinoIcons.heart,
                      () => _showAlert(context, 'Médico', 'Configuración médica próximamente'),
                    ),
                    _buildSettingsTile(
                      'Métodos de Pago',
                      CupertinoIcons.creditcard,
                      () => _showPaymentMethods(context),
                    ),
                  ],
                ),

                // Sección de Preferencias
                _buildSettingsSection(
                  'PREFERENCIAS',
                  [
                    _buildSwitchTile(
                      'Modo Oscuro',
                      CupertinoIcons.moon,
                      _darkMode,
                      (value) => setState(() => _darkMode = value),
                    ),
                    _buildSwitchTile(
                      'Notificaciones',
                      CupertinoIcons.bell,
                      _notifications,
                      (value) => setState(() => _notifications = value),
                    ),
                    _buildSwitchTile(
                      'Autenticación Biométrica',
                      CupertinoIcons.lock_shield,
                      _biometricAuth,
                      (value) => setState(() => _biometricAuth = value),
                    ),
                    _buildSwitchTile(
                      'Respaldo Automático',
                      CupertinoIcons.cloud,
                      _autoBackup,
                      (value) => setState(() => _autoBackup = value),
                    ),
                  ],
                ),

                // Sección de Personalización
                _buildSettingsSection(
                  'PERSONALIZACIÓN',
                  [
                    Container(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(CupertinoIcons.textformat_size, color: CupertinoColors.activeBlue),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text('Tamaño de Texto', style: TextStyle(fontSize: 16)),
                              ),
                              Text('${(_fontSize * 100).round()}%', 
                                   style: const TextStyle(color: CupertinoColors.systemGrey)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          CupertinoSlider(
                            value: _fontSize,
                            min: 0.8,
                            max: 1.4,
                            divisions: 6,
                            onChanged: (value) => setState(() => _fontSize = value),
                          ),
                        ],
                      ),
                    ),
                    _buildSettingsTile(
                      'Idioma: $_language',
                      CupertinoIcons.globe,
                      () => _showLanguagePicker(context),
                    ),
                  ],
                ),

                // Sección de Soporte
                _buildSettingsSection(
                  'SOPORTE Y AYUDA',
                  [
                    _buildSettingsTile(
                      'Centro de Ayuda',
                      CupertinoIcons.question_circle,
                      () => _showAlert(context, 'Ayuda', 'Abriendo centro de ayuda...'),
                    ),
                    _buildSettingsTile(
                      'Contáctanos',
                      CupertinoIcons.mail,
                      () => _showContactOptions(context),
                    ),
                    _buildSettingsTile(
                      'Reportar Problema',
                      CupertinoIcons.exclamationmark_triangle,
                      () => _showAlert(context, 'Reporte', 'Formulario de reporte próximamente'),
                    ),
                    _buildSettingsTile(
                      'Califica la App',
                      CupertinoIcons.star,
                      () => _showRatingDialog(context),
                    ),
                  ],
                ),

                // Sección Legal
                _buildSettingsSection(
                  'LEGAL',
                  [
                    _buildSettingsTile(
                      'Política de Privacidad',
                      CupertinoIcons.lock_shield,
                      () => _showAlert(context, 'Privacidad', 'Abriendo política de privacidad...'),
                    ),
                    _buildSettingsTile(
                      'Términos de Servicio',
                      CupertinoIcons.doc_text,
                      () => _showAlert(context, 'Términos', 'Abriendo términos de servicio...'),
                    ),
                    _buildSettingsTile(
                      'Acerca de',
                      CupertinoIcons.info,
                      () => _showAboutDialog(context),
                    ),
                  ],
                ),

                // Botón de Cerrar Sesión
                Container(
                  margin: const EdgeInsets.all(16),
                  width: double.infinity,
                  child: CupertinoButton(
                    color: CupertinoColors.systemRed,
                    onPressed: () => _showSignOutDialog(context),
                    child: const Text('Cerrar Sesión'),
                  ),
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.systemGrey,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey6,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(String title, IconData icon, VoidCallback onTap) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: CupertinoColors.activeBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 16, color: CupertinoColors.label)),
            ),
            const Icon(CupertinoIcons.chevron_right, color: CupertinoColors.systemGrey),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, IconData icon, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: CupertinoColors.activeBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 16, color: CupertinoColors.label)),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: (newValue) {
              onChanged(newValue);
              HapticFeedback.lightImpact();
            },
          ),
        ],
      ),
    );
  }

  void _showProfileOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Opciones de Perfil'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Foto', 'Funcionalidad de cambio de foto próximamente');
            },
            child: const Text('Cambiar Foto'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Perfil', 'Editor de perfil próximamente');
            },
            child: const Text('Editar Información'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showPaymentMethods(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Métodos de Pago'),
        content: const Text(
          'Tarjetas guardadas:\n\n'
          '• Visa **** 4532\n'
          '• MasterCard **** 8901\n\n'
          '¿Quieres agregar una nueva tarjeta?'
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Tarjeta', 'Funcionalidad próximamente');
            },
            child: const Text('Agregar Tarjeta'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Seleccionar Idioma'),
        actions: _languages.map((language) => 
          CupertinoActionSheetAction(
            onPressed: () {
              setState(() => _language = language);
              Navigator.pop(context);
              HapticFeedback.selectionClick();
            },
            child: Text(language),
          ),
        ).toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showContactOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Contáctanos'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Email', 'Abriendo cliente de email...');
            },
            child: const Text('Enviar Email'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Teléfono', 'Llamando: +1-800-MEDICO');
            },
            child: const Text('Llamar Soporte'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Chat', 'Iniciando chat en vivo...');
            },
            child: const Text('Chat en Vivo'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  void _showRatingDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Califica nuestra App'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 12),
            Text('¿Qué te parece nuestra aplicación?'),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.star_fill, color: CupertinoColors.systemYellow),
                Icon(CupertinoIcons.star_fill, color: CupertinoColors.systemYellow),
                Icon(CupertinoIcons.star_fill, color: CupertinoColors.systemYellow),
                Icon(CupertinoIcons.star_fill, color: CupertinoColors.systemYellow),
                Icon(CupertinoIcons.star_fill, color: CupertinoColors.systemYellow),
              ],
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Gracias', '¡Gracias por tu calificación de 5 estrellas!');
            },
            child: const Text('Calificar'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Más tarde'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Doctor Appointment App'),
        content: const Text(
          'Versión 1.0.0\n\n'
          'Una aplicación completa de gestión médica desarrollada con Flutter, '
          'utilizando widgets Cupertino para una experiencia nativa en iOS.\n\n'
          'Características:\n'
          '• Agendamiento de citas\n'
          '• Expediente médico digital\n'
          '• Chat con asistente médico\n'
          '• Directorio de doctores\n'
          '• Configuraciones avanzadas\n\n'
          '© 2024 Medical Solutions Inc.'
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión? Perderás el acceso a tus datos hasta que vuelvas a iniciar sesión.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              _showAlert(context, 'Sesión Cerrada', 'Has cerrado sesión exitosamente');
            },
            isDestructiveAction: true,
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  void _showAlert(BuildContext context, String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class AppointmentHomePage extends StatefulWidget {
  const AppointmentHomePage({super.key});

  @override
  State<AppointmentHomePage> createState() => _AppointmentHomePageState();
}

class _AppointmentHomePageState extends State<AppointmentHomePage> {
  bool _notificationsEnabled = true;
  bool _emergencyMode = false;
  String _patientName = '';
  String _selectedDoctor = 'Dr. García';
  DateTime _selectedDate = DateTime.now();
  String _selectedTime = '10:00 AM';
  bool _isLoading = false;

  final List<String> _doctors = [
    'Dr. García - Cardiología',
    'Dr. López - Dermatología',
    'Dr. Martínez - Pediatría',
    'Dr. Rodríguez - Neurología',
    'Dr. Fernández - Oncología',
  ];

  final List<String> _timeSlots = [
    '8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM',
    '2:00 PM', '3:00 PM', '4:00 PM', '5:00 PM'
  ];

  void _showDatePicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => Container(
        height: 216,
        padding: const EdgeInsets.only(top: 6.0),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: CupertinoDatePicker(
            initialDateTime: _selectedDate,
            mode: CupertinoDatePickerMode.date,
            use24hFormat: false,
            onDateTimeChanged: (DateTime newDate) {
              setState(() => _selectedDate = newDate);
            },
          ),
        ),
      ),
    );
  }

  void _showTimePicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => Container(
        height: 216,
        padding: const EdgeInsets.only(top: 6.0),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: CupertinoPicker(
            magnification: 1.22,
            squeeze: 1.2,
            useMagnifier: true,
            itemExtent: 32,
            onSelectedItemChanged: (int selectedItem) {
              setState(() {
                _selectedTime = _timeSlots[selectedItem];
              });
            },
            children: _timeSlots.map((String time) => Text(time)).toList(),
          ),
        ),
      ),
    );
  }

  void _bookAppointment() async {
    if (_patientName.isEmpty) {
      _showAlert('Error', 'Por favor ingresa tu nombre');
      return;
    }

    setState(() => _isLoading = true);
    
    // Simular llamada a API
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() => _isLoading = false);
    
    HapticFeedback.mediumImpact();
    _showAlert('Éxito', 'Cita agendada para el ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year} a las $_selectedTime con $_selectedDoctor');
  }

  void _showAlert(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <CupertinoDialogAction>[
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentForm() {
    return CupertinoScrollbar(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Agendar Cita'),
            trailing: CupertinoSwitch(
              value: _emergencyMode,
              onChanged: (bool value) {
                setState(() => _emergencyMode = value);
                HapticFeedback.lightImpact();
              },
            ),
            middle: _emergencyMode 
              ? const Text('Modo Emergencia', style: TextStyle(color: CupertinoColors.systemRed))
              : null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre del paciente
                  const Text(
                    'Nombre del Paciente',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.label,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CupertinoTextField(
                    placeholder: 'Ingresa tu nombre completo',
                    onChanged: (value) => setState(() => _patientName = value),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemGrey6,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.all(12.0),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Selector de doctor
                  const Text(
                    'Seleccionar Doctor',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.label,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      showCupertinoModalPopup(
                        context: context,
                        builder: (BuildContext context) => Container(
                          height: 216,
                          padding: const EdgeInsets.only(top: 6.0),
                          color: CupertinoColors.systemBackground.resolveFrom(context),
                          child: SafeArea(
                            top: false,
                            child: CupertinoPicker(
                              magnification: 1.22,
                              squeeze: 1.2,
                              useMagnifier: true,
                              itemExtent: 32,
                              onSelectedItemChanged: (int selectedItem) {
                                setState(() {
                                  _selectedDoctor = _doctors[selectedItem];
                                });
                              },
                              children: _doctors.map((String doctor) => Text(doctor)).toList(),
                            ),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey6,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_selectedDoctor),
                          const Icon(CupertinoIcons.chevron_down),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Selección de fecha
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Fecha',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: CupertinoColors.label,
                              ),
                            ),
                            const SizedBox(height: 8),
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: _showDatePicker,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12.0),
                                decoration: BoxDecoration(
                                  color: CupertinoColors.systemGrey6,
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                                child: Text(
                                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                  style: const TextStyle(color: CupertinoColors.label),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Hora',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: CupertinoColors.label,
                              ),
                            ),
                            const SizedBox(height: 8),
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: _showTimePicker,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12.0),
                                decoration: BoxDecoration(
                                  color: CupertinoColors.systemGrey6,
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                                child: Text(
                                  _selectedTime,
                                  style: const TextStyle(color: CupertinoColors.label),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Botón de agendar
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton.filled(
                      onPressed: _isLoading ? null : _bookAppointment,
                      child: _isLoading
                        ? const CupertinoActivityIndicator(color: CupertinoColors.white)
                        : Text(_emergencyMode ? 'Agendar Cita de Emergencia' : 'Agendar Cita'),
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

  Widget _buildSettingsPage() {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Configuración'),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              CupertinoListSection.insetGrouped(
                header: const Text('PREFERENCIAS'),
                children: [
                  CupertinoListTile(
                    title: const Text('Notificaciones'),
                    trailing: CupertinoSwitch(
                      value: _notificationsEnabled,
                      onChanged: (bool value) {
                        setState(() => _notificationsEnabled = value);
                        HapticFeedback.lightImpact();
                      },
                    ),
                  ),
                  CupertinoListTile(
                    title: const Text('Perfil'),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      // Navegar a perfil
                    },
                  ),
                  CupertinoListTile(
                    title: const Text('Historial Médico'),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      // Navegar a historial
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              CupertinoListSection.insetGrouped(
                header: const Text('SOPORTE'),
                children: [
                  CupertinoListTile(
                    title: const Text('Contactar Soporte'),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _showAlert('Soporte', 'Contacta a soporte en: soporte@doctorapp.com');
                    },
                  ),
                  CupertinoListTile(
                    title: const Text('Acerca de'),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _showAlert('Acerca de', 'Doctor Appointment App v1.0.0\nDesarrollado con Flutter');
                    },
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
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.calendar),
            label: 'Citas',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.settings),
            label: 'Configuración',
          ),
        ],
      ),
      tabBuilder: (BuildContext context, int index) {
        switch (index) {
          case 0:
            return _buildAppointmentForm();
          case 1:
            return _buildSettingsPage();
          default:
            return _buildAppointmentForm();
        }
      },
    );
  }
}
