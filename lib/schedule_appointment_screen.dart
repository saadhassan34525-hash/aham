import 'package:flutter/material.dart';
import 'models/appointment.dart';
import 'services/appointment_service.dart';

class ScheduleAppointmentScreen extends StatefulWidget {
  const ScheduleAppointmentScreen({super.key});

  @override
  State<ScheduleAppointmentScreen> createState() => _ScheduleAppointmentScreenState();
}

class _ScheduleAppointmentScreenState extends State<ScheduleAppointmentScreen> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  String? selectedDoctor;
  final List<String> availableTimes = ['10:00 AM', '10:30 AM', '11:00 AM', '2:00 PM', '2:30 PM', '3:00 PM'];
  final List<String> availableDoctors = ['Dr. Saad', 'Dr. M', 'Dr. Adnan', 'Dr. Sarah'];
  final AppointmentService _appointmentService = AppointmentService();
  bool _isMongoConnected = false;

  @override
  void initState() {
    super.initState();
    _initializeMongoDB();
  }

  Future<void> _initializeMongoDB() async {
    final connected = await _appointmentService.initialize();
    setState(() {
      _isMongoConnected = connected;
    });
    
    if (connected) {
      print('MongoDB connected successfully');
    } else {
      print('Failed to connect to MongoDB');
    }
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Schedule Appointment',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        elevation: 2,
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // MongoDB Connection Status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isMongoConnected ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _isMongoConnected ? Colors.green : Colors.red,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isMongoConnected ? Icons.check_circle : Icons.error,
                    color: _isMongoConnected ? Colors.green : Colors.red,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isMongoConnected 
                        ? 'Connected to MongoDB Database' 
                        : 'Not connected to MongoDB',
                    style: TextStyle(
                      color: _isMongoConnected ? Colors.green.shade700 : Colors.red.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Select Doctor',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedDoctor,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Choose a doctor',
              ),
              items: availableDoctors.map((doctor) {
                return DropdownMenuItem(
                  value: doctor,
                  child: Text(doctor),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedDoctor = value;
                });
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Select Date',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Calendar Grid
            Table(
              border: TableBorder.all(color: Colors.grey.shade300),
              children: [
                const TableRow(
                  children: [
                    _CalendarDay('S'),
                    _CalendarDay('M'),
                    _CalendarDay('T'),
                    _CalendarDay('W'),
                    _CalendarDay('T'),
                    _CalendarDay('F'),
                    _CalendarDay('S'),
                  ],
                ),
                _buildCalendarRow([1, 2, 3, 4, 5, 6, 7]),
                _buildCalendarRow([8, 9, 10, 11, 12, 13, 14]),
                _buildCalendarRow([15, 16, 17, 18, 19, 20, 21]),
                _buildCalendarRow([22, 23, 24, 25, 26, 27, 28]),
                _buildCalendarRow([29, 30, null, null, null, null, null]),
              ],
            ),
            const SizedBox(height: 32),
            const Text(
              'Select a time',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Column(
              children: availableTimes.map((time) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        selectedTime = TimeOfDay(
                          hour: int.parse(time.split(':')[0]),
                          minute: int.parse(time.split(':')[1].split(' ')[0]),
                        );
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: selectedTime?.format(context) == time
                          ? Colors.blue
                          : Colors.grey.shade200,
                      foregroundColor: selectedTime?.format(context) == time
                          ? Colors.white
                          : Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      time,
                      style: const TextStyle(fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (selectedDoctor != null && selectedDate != null && selectedTime != null) {
                    // Show loading indicator
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (BuildContext context) {
                        return const AlertDialog(
                          content: Row(
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(width: 20),
                              Text("Booking appointment..."),
                            ],
                          ),
                        );
                      },
                    );

                    // Create appointment
                    final appointment = Appointment(
                      id: _generateId(),
                      doctorName: selectedDoctor!,
                      date: selectedDate!,
                      time: selectedTime!.format(context),
                    );
                    
                    // Add to service and store in MongoDB
                    final success = await _appointmentService.addAppointment(appointment);
                    
                    // Hide loading indicator
                    Navigator.pop(context);
                    
                    if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _isMongoConnected 
                                ? 'Appointment booked successfully and stored in MongoDB database!'
                                : 'Appointment booked successfully (stored locally only)',
                          ),
                          backgroundColor: _isMongoConnected ? Colors.green : Colors.orange,
                        ),
                    );
                    
                    // Navigate back
                    Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _isMongoConnected 
                                ? 'Failed to store appointment in database. Please try again.'
                                : 'Appointment stored locally only (database not available)',
                          ),
                          backgroundColor: _isMongoConnected ? Colors.red : Colors.orange,
                        ),
                      );
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select a doctor, date and time'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Book Appointment',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TableRow _buildCalendarRow(List<int?> days) {
    final currentYear = DateTime.now().year;
    final currentMonth = 10; // October
    
    return TableRow(
      children: days.map((day) {
        return GestureDetector(
          onTap: day != null
              ? () {
            setState(() {
              selectedDate = DateTime(currentYear, currentMonth, day);
            });
          }
              : null,
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: selectedDate?.day == day && selectedDate?.month == currentMonth
                  ? Colors.blue
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                day?.toString() ?? '',
                style: TextStyle(
                  color: selectedDate?.day == day && selectedDate?.month == currentMonth
                      ? Colors.white
                      : Colors.black,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  final String day;
  const _CalendarDay(this.day);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      alignment: Alignment.center,
      child: Text(
        day,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}