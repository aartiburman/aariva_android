import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/address.dart';
import '../../providers/shipping_provider.dart';
import '../../services/home_service.dart';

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
                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: _selectedCountry,
                      decoration: const InputDecoration(labelText: 'Country', prefixIcon: Icon(Icons.public)),
                      hint: const Text('Select country'),
                      items: _countries
                          .map((c) => DropdownMenuItem(value: c, child: Text(c['name']?.toString() ?? _id(c['id']))))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCountry = value;
                          _selectedState = null;
                          _selectedCity = null;
                          _states = [];
                          _cities = [];
                        });
                        _loadStates(_id(value!['id']));
                      },
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: _selectedState,
                      decoration: const InputDecoration(labelText: 'State', prefixIcon: Icon(Icons.map_outlined)),
                      hint: const Text('Select state'),
                      items: _states
                          .map((s) => DropdownMenuItem(value: s, child: Text(s['name']?.toString() ?? _id(s['id']))))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedState = value;
                          _selectedCity = null;
                          _cities = [];
                        });
                        _loadCities(_id(value!['id']));
                      },
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: _selectedCity,
                      decoration: const InputDecoration(labelText: 'City', prefixIcon: Icon(Icons.location_city_outlined)),
                      hint: const Text('Select city'),
                      items: _cities
                          .map((c) => DropdownMenuItem(value: c, child: Text(c['name']?.toString() ?? _id(c['id']))))
                          .toList(),
                      onChanged: (value) => setState(() => _selectedCity = value),
                      validator: (v) => v == null ? 'Required' : null,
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
