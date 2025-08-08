// lib/widgets/custom_text_field.dart
import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool isPassword;
  final bool readOnly; // <-- Tambahkan ini
  final VoidCallback? onTap; // <-- Tambahkan ini
  final String? helperText; // <-- Tambahkan parameter ini

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.isPassword = false,
    this.readOnly = false, // <-- Tambahkan ini
    this.onTap, // <-- Tambahkan ini
    this.helperText, // <-- Tambahkan parameter ini
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10.0),
      child: TextFormField(
        controller: widget.controller,
        obscureText: widget.isPassword ? _obscureText : false,
        readOnly: widget.readOnly, // <-- Gunakan di sini
        onTap: widget.onTap, // <-- Gunakan di sini
        decoration: InputDecoration(
          prefixIcon: Icon(widget.icon, color: Colors.grey),
          hintText: widget.hintText,
          helperText: widget.helperText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
          suffixIcon: widget.isPassword
              ? IconButton(
                  icon: Icon(
                    _obscureText ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                )
              : null,
        ),
      ),
    );
  }
}