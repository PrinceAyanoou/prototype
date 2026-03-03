import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'dart:async';

class AllStudentsScreen extends StatefulWidget {
  const AllStudentsScreen({super.key});

  @override
  State<AllStudentsScreen> createState() => _AllStudentsScreenState();
}

class _AllStudentsScreenState extends State<AllStudentsScreen> {
  List<dynamic> _students = [];
  List<dynamic> _filteredStudents = [];
  bool _isLoading = true;
  bool _isSearching = false;

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadAllStudents();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      final searchTerm = _searchController.text.trim();
      if (searchTerm.isEmpty) {
        setState(() {
          _filteredStudents = _students;
        });
      } else {
        _performSearch(searchTerm);
      }
    });
  }

  Future<void> _loadAllStudents() async {
    setState(() => _isLoading = true);

    try {
      final response = await ApiService.get('/students');
      final students = response['data'] ?? response;

      setState(() {
        _students = students is List ? students : [];
        _filteredStudents = _students;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _performSearch(String searchTerm) async {
    setState(() => _isSearching = true);

    try {
      final response = await ApiService.get('/students/search?q=$searchTerm');
      final results = response['data'] ?? response;

      setState(() {
        _filteredStudents = results is List ? results : [];
        _isSearching = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _filteredStudents = _students.where((student) {
            final fullName =
                '${student['firstName']} ${student['lastName']}'.toLowerCase();
            final npi = (student['npi'] ?? '').toLowerCase();
            final email = (student['email'] ?? '').toLowerCase();
            final search = searchTerm.toLowerCase();
            return fullName.contains(search) ||
                npi.contains(search) ||
                email.contains(search);
          }).toList();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tous les élèves'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadAllStudents,
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher par nom, NPI ou email...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),

          // Students count
          if (!_isLoading)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.people, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    '${_filteredStudents.length} élève${_filteredStudents.length > 1 ? 's' : ''}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

          // Students list
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredStudents.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _searchController.text.isEmpty
                                    ? Icons.school_outlined
                                    : Icons.search_off,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchController.text.isEmpty
                                    ? 'Aucun élève inscrit'
                                    : 'Aucun résultat trouvé',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadAllStudents,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredStudents.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final student = _filteredStudents[index];
                              return _buildStudentCard(student, index);
                            },
                          ),
                        ),
            ),
          ),

          if (_isSearching)
            Container(
              padding: const EdgeInsets.all(8),
              child: const LinearProgressIndicator(),
            ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student, int index) {
    final classroom = student['classroom'] ?? {};
    final classInfo = classroom['class'] ?? {};

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 220 + (index * 25).clamp(0, 200)),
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
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            _showStudentDetails(student);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue.withValues(alpha: 0.2),
                  radius: 28,
                  child: Text(
                    '${student['firstName']?[0] ?? ''}${student['lastName']?[0] ?? ''}',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${student['firstName']} ${student['lastName']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (student['npi'] != null)
                        Text(
                          'NPI: ${student['npi']}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.class_, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${classInfo['name'] ?? 'N/A'} - ${classroom['option'] ?? classroom['variante'] ?? 'N/A'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showStudentDetails(Map<String, dynamic> student) {
    final classroom = student['classroom'] ?? {};
    final classInfo = classroom['class'] ?? {};
    final parent = student['parent'] ?? {};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Center(
                    child: CircleAvatar(
                      backgroundColor: Colors.blue.withValues(alpha: 0.2),
                      radius: 40,
                      child: Text(
                        '${student['firstName']?[0] ?? ''}${student['lastName']?[0] ?? ''}',
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Center(
                    child: Text(
                      '${student['firstName']} ${student['lastName']}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Student info
                  _buildDetailSection('Informations élève', [
                    _buildDetailRow('NPI', student['npi'] ?? 'N/A'),
                    _buildDetailRow('Genre', student['gender'] ?? 'N/A'),
                    if (student['dateOfBirth'] != null)
                      _buildDetailRow(
                          'Date de naissance', student['dateOfBirth']),
                    _buildDetailRow(
                        'Lieu de naissance', student['placeOfBirth'] ?? 'N/A'),
                    _buildDetailRow('Résidence', student['residence'] ?? 'N/A'),
                  ]),

                  const SizedBox(height: 24),

                  // Classroom info
                  _buildDetailSection('Classe', [
                    _buildDetailRow('Classe', classInfo['name'] ?? 'N/A'),
                    _buildDetailRow('Salle',
                        '${classroom['option'] ?? classroom['variante'] ?? 'N/A'}'),
                  ]),

                  const SizedBox(height: 24),

                  // Parent info
                  _buildDetailSection('Parent/Tuteur', [
                    _buildDetailRow(
                        'Nom',
                        '${parent['firstName'] ?? ''} ${parent['lastName'] ?? ''}'
                            .trim()),
                    _buildDetailRow('Email', parent['email'] ?? 'N/A'),
                  ]),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
