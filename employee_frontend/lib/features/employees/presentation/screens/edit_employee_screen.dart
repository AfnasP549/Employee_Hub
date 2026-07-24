import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:employee_frontend/features/employees/domain/entities/employee.dart';
import 'package:employee_frontend/features/employees/domain/entities/update_employee.dart';
import 'package:employee_frontend/features/employees/presentation/providers/employee_provider.dart';

class EditEmployeeScreen extends ConsumerWidget {
  final String employeeId;

  const EditEmployeeScreen({super.key, required this.employeeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employee = ref.watch(employeeDetailProvider(employeeId));
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Employee')),
      body: employee.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Failed to load employee.')),
        data: (employee) => _EditEmployeeForm(employee: employee),
      ),
    );
  }
}

class _EditEmployeeForm extends ConsumerStatefulWidget {
  final EmployeeEntity employee;

  const _EditEmployeeForm({required this.employee});

  @override
  ConsumerState<_EditEmployeeForm> createState() => _EditEmployeeFormState();
}

class _EditEmployeeFormState extends ConsumerState<_EditEmployeeForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _designation;
  late final TextEditingController _department;
  late String _status;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _designation = TextEditingController(text: widget.employee.designation);
    _department = TextEditingController(text: widget.employee.department);
    _status = widget.employee.status;
  }

  @override
  void dispose() {
    _designation.dispose();
    _department.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(employeeListProvider.notifier).updateEmployee(
            widget.employee.id,
            UpdateEmployee(
              designation: _designation.text.trim(),
              department: _department.text.trim(),
              status: _status,
            ),
          );
      ref.invalidate(employeeDetailProvider(widget.employee.id));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Employee updated successfully.')),
      );
      context.pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update employee. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(widget.employee.fullName,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  _field('Designation', _designation),
                  _field('Department', _department),
                  DropdownButtonFormField<String>(
                    value: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                      DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                    ],
                    onChanged: (value) => setState(() => _status = value!),
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(_isSaving ? 'Saving...' : 'Save changes'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(labelText: label),
          validator: (value) =>
              value == null || value.trim().isEmpty ? '$label is required' : null,
        ),
      );
}
