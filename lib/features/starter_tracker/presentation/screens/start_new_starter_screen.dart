import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/painters/jar_illustration_painter.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../cubit/starter_cubit.dart';

class StartNewStarterScreen extends StatefulWidget {
  const StartNewStarterScreen({super.key});

  @override
  State<StartNewStarterScreen> createState() => _StartNewStarterScreenState();
}

class _StartNewStarterScreenState extends State<StartNewStarterScreen> {
  DateTime _startDate = DateUtils.dateOnly(DateTime.now());
  final _plannedDaysController = TextEditingController(text: '7');

  @override
  void dispose() {
    _plannedDaysController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  void _start() {
    final plannedDays = int.tryParse(_plannedDaysController.text) ?? 7;
    context.read<StarterCubit>().startNewStarter(
          startDate: _startDate,
          plannedDays: plannedDays.clamp(1, 60),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Hero(
                tag: 'starter-jar',
                child: JarIllustration(size: 120),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Belum ada starter aktif',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Mulai starter baru untuk mulai melacak progress harian, dari hari pertama sampai siap dipanggang.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Tanggal mulai'),
                        subtitle: Text(DateFormat('EEEE, d MMMM y', 'id_ID').format(_startDate)),
                        trailing: const Icon(AppIcons.calendar),
                        onTap: _pickDate,
                      ),
                      TextField(
                        controller: _plannedDaysController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Rencana jumlah hari',
                          helperText: 'Standarnya 7 hari (lihat Resep), bisa diperpanjang nanti',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: _start,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.lg),
                  child: Text('Mulai Starter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
