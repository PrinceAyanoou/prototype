import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class StudentAbsencesScreen extends StatefulWidget {
  final String studentId;
  final String studentName;

  const StudentAbsencesScreen({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  @override
  State<StudentAbsencesScreen> createState() => _StudentAbsencesScreenState();
}

class _StudentAbsencesScreenState extends State<StudentAbsencesScreen> {
  late Future<List<dynamic>> _absencesFuture;

  @override
  void initState() {
    super.initState();
    _loadAbsences();
  }

  void _loadAbsences() {
    _absencesFuture = ApiService.get('/absences/student/${widget.studentId}')
        .then((response) => response['data'] ?? response);
  }

  void _refresh() {
    setState(_loadAbsences);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absences de ${widget.studentName}'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _absencesFuture,
        builder: (context, snapshot) {
          final stateKey = ValueKey('${snapshot.connectionState}-${snapshot.hasError}-${snapshot.data?.length ?? 0}');
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Builder(
              key: stateKey,
              builder: (context) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Erreur: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          final absences = snapshot.data ?? [];

          if (absences.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_available, size: 64, color: Colors.green[300]),
                  const SizedBox(height: 16),
                  const Text(
                    'Aucune absence enregistrée',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Élève assidu',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          // Group absences by month
          final groupedAbsences = <String, List<dynamic>>{};
          for (var absence in absences) {
            final date = DateTime.tryParse(absence['date'] ?? '');
            if (date != null) {
              final monthKey = '${_getMonthName(date.month)} ${date.year}';
              if (!groupedAbsences.containsKey(monthKey)) {
                groupedAbsences[monthKey] = [];
              }
              groupedAbsences[monthKey]!.add(absence);
            }
          }

          final sortedMonths = groupedAbsences.keys.toList();

          return Column(
            children: [
              // Summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event_busy, color: Colors.red[700], size: 28),
                    const SizedBox(width: 12),
                    Text(
                      '${absences.length} absence${absences.length > 1 ? 's' : ''} enregistrée${absences.length > 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[700],
                      ),
                    ),
                  ],
                ),
              ),

              // Absences list
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedMonths.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final monthKey = sortedMonths[index];
                    final monthAbsences = groupedAbsences[monthKey] ?? [];

                    return TweenAnimationBuilder<double>(
                      duration: Duration(milliseconds: 220 + (index * 35).clamp(0, 220)),
                      tween: Tween(begin: 0, end: 1),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, (1 - value) * 10),
                            child: child,
                          ),
                        );
                      },
                      child: Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.1),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    monthKey,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${monthAbsences.length} jour${monthAbsences.length > 1 ? 's' : ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ...monthAbsences.map((absence) {
                              final date =
                                  DateTime.tryParse(absence['date'] ?? '');
                              final reportedBy = absence['reportedBy'];
                              final reason = absence['reason'];
                              final isJustified = absence['justified'] == true;

                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isJustified
                                      ? Colors.orange.withValues(alpha: 0.2)
                                      : Colors.red.withValues(alpha: 0.2),
                                  child: Icon(
                                    isJustified
                                        ? Icons.event_note
                                        : Icons.event_busy,
                                    color: isJustified ? Colors.orange : Colors.red,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  date != null
                                      ? '${_getDayName(date.weekday)} ${date.day} ${_getMonthName(date.month)} ${date.year}'
                                      : 'Date inconnue',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (reason != null && reason.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          reason,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ),
                                    if (reportedBy != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          'Signalé par: ${reportedBy['firstName']} ${reportedBy['lastName']}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                trailing: isJustified
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          'Justifiée',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.orange,
                                          ),
                                        ),
                                      )
                                    : null,
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
              },
            ),
          );
        },
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre'
    ];
    return months[month - 1];
  }

  String _getDayName(int weekday) {
    const days = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche'
    ];
    return days[weekday - 1];
  }
}
