import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../providers/shopping_provider.dart';
import '../providers/lists_provider.dart';
import '../providers/category_provider.dart';
import '../models/category.dart';
import '../services/preferences_service.dart';
import '../services/database_service.dart';
import '../l10n/app_localizations.dart';
import 'item_suggestions.dart';

class FastAddItemSheet extends StatefulWidget {
  const FastAddItemSheet({super.key});

  @override
  State<FastAddItemSheet> createState() => _FastAddItemSheetState();
}

class _FastAddItemSheetState extends State<FastAddItemSheet> {
  final _nameController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  String _selectedCategoryId = Categories.INNE.id;
  bool _isAdding = false;
  bool _isListening = false;
  bool _speechAvailable = false;
  List<String> _suggestions = [];
  bool _isLoadingSuggestions = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onTextChanged);
    _loadLastUsedCategory();
    _loadInitialSuggestions();
    _initializeSpeech();
  }

  Future<void> _initializeSpeech() async {
    final available = await _speech.initialize(
      onError: (error) {
        debugPrint('Speech recognition error: $error');
        if (mounted) {
          setState(() {
            _isListening = false;
            _speechAvailable = false;
          });
        }
      },
      onStatus: (status) {
        if (mounted) {
          setState(() {
            _isListening = status == 'listening';
          });
        }
      },
    );
    if (mounted) {
      setState(() {
        _speechAvailable = available;
      });
    }
  }

  Future<void> _startListening() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Speech recognition not available'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          setState(() {
            _nameController.text = result.recognizedWords;
            _isListening = false;
          });
          HapticFeedback.mediumImpact();
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      localeId: 'pl_PL', // Polish locale for better recognition
      cancelOnError: true,
      partialResults: true,
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() {
      _isListening = false;
    });
  }

  void _onTextChanged() {
    setState(() {});
    
    // Debounce suggestion loading
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _loadSuggestions(_nameController.text);
    });
  }

  Future<void> _loadInitialSuggestions() async {
    await _loadSuggestions('');
  }

  Future<void> _loadSuggestions(String query) async {
    if (_isLoadingSuggestions) return;

    setState(() => _isLoadingSuggestions = true);

    try {
      final suggestions = await DatabaseService.instance.getItemNameSuggestions(
        query,
        limit: 5,
      );
      if (mounted) {
        setState(() {
          _suggestions = suggestions;
          _isLoadingSuggestions = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _suggestions = [];
          _isLoadingSuggestions = false;
        });
      }
    }
  }

  void _selectSuggestion(String suggestion) {
    _nameController.text = suggestion;
    _nameController.selection = TextSelection.fromPosition(
      TextPosition(offset: suggestion.length),
    );
    setState(() {
      _suggestions = [];
    });
  }

  Future<void> _loadLastUsedCategory() async {
    // Always default to INNE (Other) for quick adding
    // User can still change it if needed
    setState(() {
      _selectedCategoryId = Categories.INNE.id;
    });
  }

  Future<void> _addItem() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      // Show brief feedback
      HapticFeedback.lightImpact();
      return;
    }

    setState(() => _isAdding = true);

    try {
      // Save last used category
      await PreferencesService.instance.setLastUsedCategory(_selectedCategoryId);

      // Add item
      await context.read<ShoppingProvider>().addItem(
            name,
            1, // Default quantity
            _selectedCategoryId,
          );

      // Refresh list
      context.read<ListsProvider>().refreshCurrentList();

      // Clear input and close
      _nameController.clear();
      HapticFeedback.mediumImpact();

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding item: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _speech.stop();
    _nameController.removeListener(_onTextChanged);
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          // Title
          const Text(
            'Add Item',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Item name input
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.enterItemName,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              prefixIcon: _speechAvailable
                  ? IconButton(
                      icon: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        color: _isListening 
                            ? Colors.red 
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                      onPressed: _isListening ? _stopListening : _startListening,
                      tooltip: AppLocalizations.of(context)!.itemName,
                    )
                  : null,
              suffixIcon: _nameController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _nameController.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addItem(),
            enabled: !_isAdding && !_isListening,
          ),
          if (_isListening)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.mic,
                    color: Colors.red,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Listening...',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          
          // Suggestions
          if (_suggestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_nameController.text.trim().isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        AppLocalizations.of(context)!.suggestions,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ItemSuggestions(
                    suggestions: _suggestions,
                    query: _nameController.text.trim().isEmpty 
                        ? null 
                        : _nameController.text.trim(),
                    onSuggestionTap: _selectSuggestion,
                  ),
                ],
              ),
            ),
          
          const SizedBox(height: 16),

          // Category selector - horizontal scrollable chips
          Text(
            AppLocalizations.of(context)!.category,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Consumer<CategoryProvider>(
            builder: (context, categoryProvider, child) {
              if (categoryProvider.categories.isEmpty) {
                categoryProvider.loadCategories();
                return const SizedBox(height: 50);
              }
              
              return SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categoryProvider.categories.length,
                  itemBuilder: (context, index) {
                    final category = categoryProvider.categories[index];
                    final isSelected = category.id == _selectedCategoryId;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      category.getLocalizedName(context),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategoryId = category.id;
                        });
                        HapticFeedback.selectionClick();
                      }
                    },
                    selectedColor: Theme.of(context).colorScheme.primaryContainer,
                    checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Add button
          FilledButton.icon(
            onPressed: _isAdding ? null : _addItem,
            icon: _isAdding
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.add),
            label: Text(_isAdding ? AppLocalizations.of(context)!.adding : AppLocalizations.of(context)!.addItem),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
