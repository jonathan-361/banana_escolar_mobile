import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/errors/app_failure.dart';
import '../../../shared/presentation/widgets/states.dart';
import '../../users/presentation/user_providers.dart';
import '../domain/entities/report.dart';
import 'report_providers.dart';
import 'report_ui_x.dart';

class NewReportPage extends ConsumerStatefulWidget {
  const NewReportPage({super.key});

  @override
  ConsumerState<NewReportPage> createState() => _NewReportPageState();
}

class _NewReportPageState extends ConsumerState<NewReportPage> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _ubicacionController = TextEditingController();
  int? _categoriaId;
  int? _tecnicoId;
  Priority _prioridad = Priority.media;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _descripcionController.dispose();
    _ubicacionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_categoriaId == null) {
      setState(() => _error = 'Selecciona una categoría.');
      return;
    }
    if (_tecnicoId == null) {
      setState(() => _error = 'Selecciona un técnico disponible.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final report = await ref.read(reportActionsProvider.notifier).create(
            categoriaId: _categoriaId!,
            tecnicoId: _tecnicoId!,
            descripcion: _descripcionController.text.trim(),
            ubicacion: _ubicacionController.text.trim(),
            prioridad: _prioridad,
          );

      if (!mounted) return;
      _formKey.currentState?.reset();
      setState(() {
        _descripcionController.clear();
        _ubicacionController.clear();
        _categoriaId = null;
        _tecnicoId = null;
        _prioridad = Priority.media;
      });
      await _showSuccess(report);
    } catch (error) {
      if (mounted) setState(() => _error = describeFailure(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showSuccess(Report report) async {
    final openDetail = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF2B8A3E), size: 40),
        title: const Text('Reporte registrado'),
        content: Text(
          'Tu incidencia quedó registrada con el folio ${report.folio}. '
          'El equipo administrativo podrá asignarla a un técnico.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cerrar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ver detalle'),
          ),
        ],
      ),
    );

    if (openDetail == true && mounted) {
      ref.invalidate(reportsProvider);
      context.goNamed(
        AppRouteNames.reportDetail,
        pathParameters: {'id': '${report.id}'},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final technicians = ref.watch(techniciansProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Nueva incidencia',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
          ),
          const SizedBox(height: 4),
          const Text(
            'Describe la falla con el mayor detalle posible.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  categories.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (error, _) => Text(
                      describeFailure(error),
                      style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12),
                    ),
                    data: (items) => InputDecorator(
                      decoration: const InputDecoration(labelText: 'Categoría'),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          value: _categoriaId,
                          hint: const Text('Selecciona una categoría'),
                          items: items
                              .map(
                                (category) => DropdownMenuItem<int>(
                                  value: category.id,
                                  child: Text(category.nombre),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(() => _categoriaId = value),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descripcionController,
                    maxLines: 5,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'Descripción de la falla',
                      alignLabelWithHint: true,
                      hintText: '¿Qué ocurre?, ¿desde cuándo?, ¿hay algún riesgo?',
                    ),
                    validator: (value) {
                      if ((value?.trim().length ?? 0) < 10) {
                        return 'Describe la falla con al menos 10 caracteres.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _ubicacionController,
                    decoration: const InputDecoration(
                      labelText: 'Ubicación',
                      hintText: 'Edificio, piso, aula o área',
                      prefixIcon: Icon(Icons.place_outlined),
                    ),
                    validator: (value) {
                      if ((value?.trim().length ?? 0) < 3) {
                        return 'Indica una ubicación válida.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  technicians.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (error, _) => Text(
                      describeFailure(error),
                      style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12),
                    ),
                    data: (items) {
                      final availableCount = items.where((t) => t.disponible).length;
                      return InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Técnico asignado',
                          helperText: availableCount == 0
                              ? 'No hay técnicos disponibles en este momento.'
                              : '$availableCount técnico(s) disponible(s)',
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            isExpanded: true,
                            value: items.any((t) => t.id == _tecnicoId && t.disponible)
                                ? _tecnicoId
                                : null,
                            hint: const Text('Selecciona un técnico disponible'),
                            items: items
                                .map(
                                  (tech) => DropdownMenuItem<int>(
                                    value: tech.id,
                                    enabled: tech.disponible,
                                    child: Text(
                                      tech.disponible
                                          ? '${tech.nombre} · Disponible (${tech.reportesAbiertos} activos)'
                                          : '${tech.nombre} · Ocupado',
                                      style: TextStyle(
                                        color: tech.disponible
                                            ? null
                                            : const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() => _tecnicoId = value),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  InputDecorator(
                    decoration: const InputDecoration(labelText: 'Prioridad'),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Priority>(
                        isExpanded: true,
                        value: _prioridad,
                        items: Priority.values
                            .map(
                              (priority) => DropdownMenuItem<Priority>(
                                value: priority,
                                child: Text(priority.label),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _prioridad = value);
                        },
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 13),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _loading ? null : _submit,
                    icon: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          )
                        : const Icon(Icons.add_circle_outline),
                    label: Text(_loading ? 'Registrando…' : 'Registrar reporte'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Theme.of(context).colorScheme.primaryContainer),
            ),
            child: Text(
              'El folio y la fecha se generan automáticamente en el servidor. '
              'Podrás adjuntar una fotografía desde el detalle del reporte en la web.',
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
