import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/lists_provider.dart';
import '../providers/shopping_provider.dart';
import '../services/notification_service.dart';
import '../l10n/app_localizations.dart';
import 'list_details_screen.dart';

class CreateListScreen extends StatefulWidget {
  const CreateListScreen({super.key});

  @override
  State<CreateListScreen> createState() => _CreateListScreenState();
}

class _CreateListScreenState extends State<CreateListScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isCreating = false;
  bool _enableSchedule = false;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _createList() async {
    if (_formKey.currentState!.validate()) {
      // Validate schedule if enabled
      if (_enableSchedule) {
        if (_selectedDate == null || _selectedTime == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.pleaseSelectBothDateAndTime),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }
      }

      setState(() => _isCreating = true);

      try {
        final listsProvider = context.read<ListsProvider>();
        final shoppingProvider = context.read<ShoppingProvider>();

        // Calculate scheduled date/time if enabled
        DateTime? scheduledDate;
        if (_enableSchedule && _selectedDate != null && _selectedTime != null) {
          scheduledDate = DateTime(
            _selectedDate!.year,
            _selectedDate!.month,
            _selectedDate!.day,
            _selectedTime!.hour,
            _selectedTime!.minute,
          );
        }

        // Create the list
        await listsProvider.createList(
          _nameController.text.trim(),
          scheduledDate: scheduledDate,
        );

        // Get the newly created list
        final newList = listsProvider.currentList;
        if (newList != null) {
          // Schedule notification if enabled
          if (scheduledDate != null && scheduledDate.isAfter(DateTime.now())) {
            await NotificationService.instance.scheduleShoppingListNotification(
              listId: newList.id!,
              listName: newList.name,
              scheduledDate: scheduledDate,
              message: 'Don\'t forget: ${newList.name}',
            );
          }

          // Set it as current and navigate to details
          shoppingProvider.setCurrentListId(newList.id);

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ListDetailsScreen(listId: newList.id!),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${AppLocalizations.of(context)!.errorCreatingList}: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isCreating = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.createShoppingList),
        centerTitle: true,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Icon(
                Icons.shopping_cart_outlined,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 32),
              Text(
                AppLocalizations.of(context)!.createShoppingList,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.createYourFirstList,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.listName,
                  hintText: AppLocalizations.of(context)!.enterListName,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.edit_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppLocalizations.of(context)!.enterListName;
                  }
                  if (value.trim().length < 2) {
                    return AppLocalizations.of(context)!.enterListName;
                  }
                  return null;
                },
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                onFieldSubmitted: (_) => _createList(),
              ),
              const SizedBox(height: 24),
              
              // Schedule option
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)!.scheduleForLater,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Switch(
                            value: _enableSchedule,
                            onChanged: (value) {
                              setState(() {
                                _enableSchedule = value;
                                if (!value) {
                                  _selectedDate = null;
                                  _selectedTime = null;
                                }
                              });
                            },
                          ),
                        ],
                      ),
                      if (_enableSchedule) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _selectDate,
                                icon: const Icon(Icons.calendar_today, size: 18),
                                label: Text(
                                  _selectedDate != null
                                      ? DateFormat('MMM dd, yyyy').format(_selectedDate!)
                                      : AppLocalizations.of(context)!.selectDate,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _selectTime,
                                icon: const Icon(Icons.access_time, size: 18),
                                label: Text(
                                  _selectedTime != null
                                      ? _selectedTime!.format(context)
                                      : AppLocalizations.of(context)!.selectTime,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_selectedDate != null && _selectedTime != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.notifications_active,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Notification scheduled for ${DateFormat('MMM dd, yyyy').format(_selectedDate!)} at ${_selectedTime!.format(context)}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _isCreating ? null : _createList,
                icon: _isCreating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.add),
                label: Text(_isCreating ? AppLocalizations.of(context)!.creating : AppLocalizations.of(context)!.createList),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
