import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/address.dart';
import '../../providers/shipping_provider.dart';
import '../../services/home_service.dart';

const Color _cyanAccent = Color(0xFF00BCD4);
const Color _cyanLight = Color(0xFFB2EBF2);

class AddressFormScreen extends StatefulWidget {
  final Address? address;
  const AddressFormScreen({super.key, this.address});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _lineController = TextEditingController();
  final _pinController = TextEditingController();

  final HomeService _homeService = HomeService();

  List<Map<String, dynamic>> _countries = [];
  List<Map<String, dynamic>> _states = [];
  List<Map<String, dynamic>> _cities = [];

  Map<String, dynamic>? _selectedCountry;
  Map<String, dynamic>? _selectedState;
  Map<String, dynamic>? _selectedCity;

  bool _isDefault = false;
  bool _isSaving = false;
  bool _isLocating = false;
  bool _isLoadingLocations = true;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    if (a != null) {
      _nameController.text = a.name;
      _phoneController.text = a.phone;
      _emailController.text = a.email;
      _lineController.text = a.addressLine;
      _pinController.text = a.pincode;
      _isDefault = a.isDefault;
      if (a.countryId != null) {
        _selectedCountry = {'id': a.countryId, 'name': ''};
      }
      if (a.stateId != null) {
        _selectedState = {'id': a.stateId, 'name': a.state};
      }
      if (a.cityId != null) {
        _selectedCity = {'id': a.cityId, 'name': a.city};
      }
    }
    _loadCountries();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _lineController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  String _id(dynamic v) => v?.toString() ?? '';

  Future<void> _loadCountries() async {
    try {
      final countries = await _homeService.getCountries();
      if (mounted) {
        setState(() => _countries = countries);
        if (_selectedCountry != null && _selectedCountry!['name'] == '') {
          final match = countries.where((c) => _id(c['id']) == _id(_selectedCountry!['id'])).toList();
          if (match.isNotEmpty) {
            _selectedCountry = match.first;
            await _loadStates(_id(_selectedCountry!['id']));
          }
        } else if (_selectedCountry == null) {
          final india = countries.where((c) {
            final name = (c['name']?.toString() ?? '').toLowerCase();
            return name == 'india' || name == 'भारत';
          }).toList();
          if (india.isNotEmpty) {
            _selectedCountry = india.first;
            await _loadStates(_id(india.first['id']));
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load countries: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    }
    if (mounted) setState(() => _isLoadingLocations = false);
  }

  Future<void> _loadStates(String countryId) async {
    if (countryId.isEmpty) return;
    setState(() => _states = []);
    try {
      final states = await _homeService.getStates(countryId);
      if (mounted) {
        setState(() => _states = states);
        if (_selectedState != null && _id(_selectedState!['id']).isNotEmpty) {
          final match = states.where((s) => _id(s['id']) == _id(_selectedState!['id'])).toList();
          if (match.isNotEmpty) {
            _selectedState = match.first;
            await _loadCities(_id(_selectedState!['id']));
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load states: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  Future<void> _loadCities(String stateId) async {
    if (stateId.isEmpty) return;
    setState(() => _cities = []);
    try {
      final cities = await _homeService.getCities(stateId);
      if (mounted) {
        setState(() => _cities = cities);
        if (_selectedCity != null && _id(_selectedCity!['id']).isNotEmpty) {
          final match = cities.where((c) => _id(c['id']) == _id(_selectedCity!['id'])).toList();
          if (match.isNotEmpty) _selectedCity = match.first;
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load cities: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permission denied'), behavior: SnackBarBehavior.floating),
            );
          }
          setState(() => _isLocating = false);
          return;
        }
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      ).timeout(const Duration(seconds: 15));
      if (mounted) {
        setState(() {
          _lineController.text = 'Near ${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location captured: ${pos.latitude.toStringAsFixed(3)}, ${pos.longitude.toStringAsFixed(3)}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on TimeoutException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location timed out. Emulator may have no GPS — use manual entry.'), behavior: SnackBarBehavior.floating),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not get location: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    }
    if (mounted) setState(() => _isLocating = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCountry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a country'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (_selectedState == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a state'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (_selectedCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a city'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    final shipping = context.read<ShippingProvider>();
    final address = Address(
      id: widget.address?.id ?? '',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      addressLine: _lineController.text.trim(),
      city: _selectedCity!['name']?.toString() ?? '',
      state: _selectedState!['name']?.toString() ?? '',
      pincode: _pinController.text.trim(),
      cityId: _id(_selectedCity!['id']),
      stateId: _id(_selectedState!['id']),
      countryId: _id(_selectedCountry!['id']),
      isDefault: _isDefault,
    );

    setState(() => _isSaving = true);
    final ok = widget.address != null
        ? await shipping.updateAddress(widget.address!.id, address.toJson())
        : await shipping.addAddress(address.toJson());
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(shipping.error ?? 'Failed to save address'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.address != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Address' : 'Add Address')),
      body: _isLoadingLocations && _countries.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => v == null || v.isEmpty ? 'Enter name' : null,
                      decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (v) => v == null || v.isEmpty ? 'Enter phone' : null,
                      decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone_outlined)),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter email';
                        if (!v.contains('@')) return 'Enter valid email';
                        return null;
                      },
                      decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _lineController,
                      validator: (v) => v == null || v.isEmpty ? 'Enter address' : null,
                      decoration: const InputDecoration(labelText: 'Address Line', prefixIcon: Icon(Icons.home_outlined)),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _isLocating ? null : _useCurrentLocation,
                        icon: _isLocating
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.my_location),
                        label: const Text('Use Current Location'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _SearchableLocationField(
                      label: 'Country',
                      icon: Icons.public,
                      selected: _selectedCountry,
                      items: _countries,
                      hint: 'Select country',
                      enabled: true,
                      onSelected: (result) {
                        setState(() {
                          _selectedCountry = result;
                          _selectedState = null;
                          _selectedCity = null;
                          _states = [];
                          _cities = [];
                        });
                        _loadStates(_id(result['id']));
                      },
                    ),
                    const SizedBox(height: 16),
                    _SearchableLocationField(
                      label: 'State',
                      icon: Icons.map_outlined,
                      selected: _selectedState,
                      items: _states,
                      hint: _states.isEmpty ? 'Select country first' : 'Select state',
                      enabled: _selectedCountry != null,
                      onSelected: (result) {
                        setState(() {
                          _selectedState = result;
                          _selectedCity = null;
                          _cities = [];
                        });
                        _loadCities(_id(result['id']));
                      },
                    ),
                    const SizedBox(height: 16),
                    _SearchableLocationField(
                      label: 'City',
                      icon: Icons.location_city_outlined,
                      selected: _selectedCity,
                      items: _cities,
                      hint: _cities.isEmpty ? 'Select state first' : 'Select city',
                      enabled: _selectedState != null,
                      onSelected: (result) {
                        setState(() => _selectedCity = result);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pinController,
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.isEmpty ? 'Enter pincode' : null,
                      decoration: const InputDecoration(labelText: 'Pincode', prefixIcon: Icon(Icons.pin_drop_outlined)),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Set as default address'),
                      value: _isDefault,
                      onChanged: (v) => setState(() => _isDefault = v),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _isSaving ? null : _save,
                        child: _isSaving
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                            : Text(isEdit ? 'Update Address' : 'Save Address', style: const TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

}

class _SearchableLocationField extends StatefulWidget {
  final String label;
  final IconData icon;
  final Map<String, dynamic>? selected;
  final List<Map<String, dynamic>> items;
  final String hint;
  final bool enabled;
  final ValueChanged<Map<String, dynamic>> onSelected;

  const _SearchableLocationField({
    required this.label,
    required this.icon,
    required this.selected,
    required this.items,
    required this.hint,
    required this.onSelected,
    this.enabled = true,
  });

  @override
  State<_SearchableLocationField> createState() => _SearchableLocationFieldState();
}

class _SearchableLocationFieldState extends State<_SearchableLocationField> {
  bool _isOpen = false;
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  final _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  final GlobalKey _fieldKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _toggle() {
    if (!widget.enabled) return;
    if (_isOpen) {
      _removeOverlay();
      setState(() => _isOpen = false);
      _focusNode.unfocus();
    } else {
      setState(() => _isOpen = true);
      _searchController.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) => _showOverlay());
      _focusNode.requestFocus();
    }
  }

  void _showOverlay() {
    _removeOverlay();
    final renderBox = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 4),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(14),
            color: Theme.of(ctx).colorScheme.surface,
            child: _SearchableDropdownList(
              items: widget.items,
              selected: widget.selected,
              searchController: _searchController,
              onSelected: (item) {
                _removeOverlay();
                setState(() => _isOpen = false);
                _focusNode.unfocus();
                widget.onSelected(item);
              },
              onClose: () {
                _removeOverlay();
                setState(() => _isOpen = false);
                _focusNode.unfocus();
              },
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayName = widget.selected != null ? (widget.selected!['name']?.toString() ?? '') : '';

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggle,
        child: InputDecorator(
          key: _fieldKey,
          isFocused: _isOpen,
          decoration: InputDecoration(
            labelText: widget.label,
            prefixIcon: Icon(widget.icon, color: _isOpen ? _cyanAccent : null),
            suffixIcon: Icon(
              _isOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down,
              color: _cyanAccent,
            ),
            filled: true,
            fillColor: widget.enabled ? null : colorScheme.surfaceContainerHighest,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _cyanAccent, width: 2),
            ),
          ),
          child: Text(
            displayName.isNotEmpty ? displayName : widget.hint,
            style: TextStyle(
              color: displayName.isNotEmpty ? theme.textTheme.bodyLarge?.color : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchableDropdownList extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final Map<String, dynamic>? selected;
  final TextEditingController searchController;
  final ValueChanged<Map<String, dynamic>> onSelected;
  final VoidCallback onClose;

  const _SearchableDropdownList({
    required this.items,
    required this.selected,
    required this.searchController,
    required this.onSelected,
    required this.onClose,
  });

  @override
  State<_SearchableDropdownList> createState() => _SearchableDropdownListState();
}

class _SearchableDropdownListState extends State<_SearchableDropdownList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _query.isEmpty
        ? widget.items
        : widget.items.where((item) {
            final name = (item['name']?.toString() ?? '').toLowerCase();
            return name.contains(_query.toLowerCase());
          }).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 4),
          child: TextField(
            controller: widget.searchController,
            autofocus: true,
            style: theme.textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Search...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        widget.searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.clear, size: 18),
                    )
                  : null,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              filled: true,
              fillColor: colorScheme.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _cyanAccent, width: 1.5),
              ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        const SizedBox(height: 4),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text('No results found', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: filtered.length,
              itemBuilder: (ctx, index) {
                final item = filtered[index];
                final name = item['name']?.toString() ?? '';
                final isSelected = widget.selected != null &&
                    item['id']?.toString() == widget.selected!['id']?.toString();
                return ListTile(
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -1),
                  leading: isSelected
                      ? const Icon(Icons.check_circle, color: _cyanAccent, size: 20)
                      : Icon(Icons.circle_outlined, color: colorScheme.onSurfaceVariant.withAlpha(120), size: 20),
                  title: Text(name, style: theme.textTheme.bodyMedium),
                  selected: isSelected,
                  selectedTileColor: _cyanLight.withAlpha(60),
                  onTap: () => widget.onSelected(item),
                );
              },
            ),
          ),
      ],
    );
  }
}
