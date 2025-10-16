import '../models/appointment.dart';
import 'data_sync_service.dart';

class AppointmentService {
  static final AppointmentService _instance = AppointmentService._internal();
  factory AppointmentService() => _instance;
  AppointmentService._internal();

  final List<Appointment> _appointments = [];

  // Initialize service (no-op for local version)
  Future<bool> initialize() async {
    print('Appointment service initialized (local mode)');
    return true;
  }

  // Create appointment and store locally
  Future<bool> addAppointment(Appointment appointment) async {
    try {
      // Add to local storage
      _appointments.add(appointment);
      // enqueue for backend sync
      DataSyncService().enqueue('appointments', appointment.toJson(), action: 'create');
      print('Appointment stored successfully locally');
      return true;
    } catch (e) {
      print('Error storing appointment locally: $e');
      return false;
    }
  }

  // Get all appointments from local storage
  Future<List<Appointment>> getAppointments() async {
    try {
      return List.from(_appointments);
    } catch (e) {
      print('Error fetching appointments locally: $e');
      return [];
    }
  }

  // Update appointment in local storage
  Future<bool> updateAppointment(Appointment appointment) async {
    try {
      final index = _appointments.indexWhere((a) => a.id == appointment.id);
      if (index != -1) {
        _appointments[index] = appointment;
        DataSyncService().enqueue('appointments', appointment.toJson(), action: 'update');
        print('Appointment updated locally');
        return true;
      } else {
        print('Appointment not found for update');
        return false;
      }
    } catch (e) {
      print('Error updating appointment locally: $e');
      return false;
    }
  }

  // Delete appointment from local storage
  Future<bool> deleteAppointment(String appointmentId) async {
    try {
      final initialLength = _appointments.length;
      _appointments.removeWhere((a) => a.id == appointmentId);
      if (_appointments.length < initialLength) {
        DataSyncService().enqueue('appointments', {'id': appointmentId}, action: 'delete');
        print('Appointment deleted locally');
        return true;
      } else {
        print('Appointment not found for deletion');
        return false;
      }
    } catch (e) {
      print('Error deleting appointment locally: $e');
      return false;
    }
  }

  // Get appointments by doctor
  Future<List<Appointment>> getAppointmentsByDoctor(String doctorName) async {
    try {
      return _appointments.where((a) => a.doctorName == doctorName).toList();
    } catch (e) {
      print('Error fetching doctor appointments locally: $e');
      return [];
    }
  }

  // Get appointments by date range
  Future<List<Appointment>> getAppointmentsByDateRange(DateTime startDate, DateTime endDate) async {
    try {
      return _appointments.where((a) => 
        a.date.isAfter(startDate.subtract(const Duration(days: 1))) && 
        a.date.isBefore(endDate.add(const Duration(days: 1)))
      ).toList();
    } catch (e) {
      print('Error fetching date range appointments locally: $e');
      return [];
    }
  }

  // Get appointment statistics
  Future<Map<String, dynamic>> getAppointmentStats() async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      
      return {
        'total': _appointments.length,
        'today': _appointments.where((a) => 
          a.date.isAfter(today.subtract(const Duration(seconds: 1))) && 
          a.date.isBefore(tomorrow)
        ).length,
        'scheduled': _appointments.where((a) => a.status == 'Scheduled').length,
        'completed': _appointments.where((a) => a.status == 'Completed').length,
      };
    } catch (e) {
      print('Error getting appointment stats locally: $e');
      return {
        'total': 0,
        'today': 0,
        'scheduled': 0,
        'completed': 0,
      };
    }
  }

  // Clear all appointments (for testing/reset)
  Future<bool> clearAllAppointments() async {
    try {
      _appointments.clear();
      print('All appointments cleared locally');
      return true;
    } catch (e) {
      print('Error clearing appointments locally: $e');
      return false;
    }
  }

  // Get local appointments (for offline functionality)
  List<Appointment> getLocalAppointments() {
    return List.from(_appointments);
  }

  // Get upcoming appointments (future appointments)
  List<Appointment> get upcomingAppointments {
    final now = DateTime.now();
    return _appointments
        .where((appointment) => appointment.date.isAfter(now))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  // Get all appointments (for compatibility)
  List<Appointment> get appointments => List.from(_appointments);

  // Remove appointment (alias for deleteAppointment)
  Future<bool> removeAppointment(String appointmentId) async {
    return await deleteAppointment(appointmentId);
  }

  // Check connection status (always true for local mode)
  bool get isConnected => true;

  // Close service (no-op for local version)
  Future<void> close() async {
    print('Appointment service closed (local mode)');
  }
} 