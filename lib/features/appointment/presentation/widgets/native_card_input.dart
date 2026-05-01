import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/card_input_formatters.dart';

class NativeCardInput extends StatefulWidget {
  final Function(String cardNumber, String expiry, String cvv, String name) onCardChanged;

  const NativeCardInput({super.key, required this.onCardChanged});

  @override
  State<NativeCardInput> createState() => _NativeCardInputState();
}

class _NativeCardInputState extends State<NativeCardInput> {
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _nameController = TextEditingController();

  String _cardNumber = 'XXXX XXXX XXXX XXXX';
  String _expiry = 'MM/YY';
  String _cvv = '***';
  String _name = 'CARD HOLDER';

  @override
  void initState() {
    super.initState();
    _cardNumberController.addListener(_updateCardInfo);
    _expiryController.addListener(_updateCardInfo);
    _cvvController.addListener(_updateCardInfo);
    _nameController.addListener(_updateCardInfo);
  }

  void _updateCardInfo() {
    setState(() {
      _cardNumber = _cardNumberController.text.isEmpty ? 'XXXX XXXX XXXX XXXX' : _cardNumberController.text;
      _expiry = _expiryController.text.isEmpty ? 'MM/YY' : _expiryController.text;
      _cvv = _cvvController.text.isEmpty ? '***' : _cvvController.text;
      _name = _nameController.text.isEmpty ? 'CARD HOLDER' : _nameController.text.toUpperCase();
    });
    widget.onCardChanged(
      _cardNumberController.text,
      _expiryController.text,
      _cvvController.text,
      _nameController.text,
    );
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Visual Credit Card (Premium Design)
        Container(
          width: double.infinity,
          height: 200,
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [Color(0xFF1A1A1A), Color(0xFF434343)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Chip
              Positioned(
                top: 40,
                left: 24,
                child: Container(
                  width: 45,
                  height: 35,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE0AA3E), Color(0xFFF7EF8A), Color(0xFFE0AA3E)],
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              // Card Number
              Positioned(
                top: 90,
                left: 24,
                child: Text(
                  _cardNumber,
                  style: GoogleFonts.shareTechMono(
                    color: AppColors.surface,
                    fontSize: 22,
                    letterSpacing: 2,
                  ),
                ),
              ),
              // Expiry
              Positioned(
                bottom: 60,
                left: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VALID THRU',
                      style: GoogleFonts.cairo(color: AppColors.surface54, fontSize: 8),
                    ),
                    Text(
                      _expiry,
                      style: GoogleFonts.shareTechMono(color: AppColors.surface, fontSize: 16),
                    ),
                  ],
                ),
              ),
              // CVV (Small indicator)
              Positioned(
                bottom: 60,
                right: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'CVV',
                      style: GoogleFonts.cairo(color: AppColors.surface54, fontSize: 8),
                    ),
                    Text(
                      _cvv,
                      style: GoogleFonts.shareTechMono(color: AppColors.surface, fontSize: 16),
                    ),
                  ],
                ),
              ),
              // Header/Type
              Positioned(
                top: 24,
                right: 24,
                child: Icon(Icons.credit_card, color: AppColors.surface54, size: 30),
              ),
              // Name
              Positioned(
                bottom: 24,
                left: 24,
                child: Text(
                  _name,
                  style: GoogleFonts.shareTechMono(
                    color: AppColors.surface,
                    fontSize: 14,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Input Fields (Native Experience)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderOf(context).withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel(context.tr('card_number')),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _cardNumberController,
                hint: '0000 0000 0000 0000',
                keyboard: TextInputType.number,
                formatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(16),
                  CardNumberFormatter(),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel(context.tr('expiry_date')),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _expiryController,
                          hint: 'MM/YY',
                          keyboard: TextInputType.number,
                          formatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                            ExpiryDateFormatter(),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('CVV'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _cvvController,
                          hint: '123',
                          keyboard: TextInputType.number,
                          obscure: true,
                          formatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildLabel(context.tr('card_holder')),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _nameController,
                hint: 'JOHN DOE',
                keyboard: TextInputType.name,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Checkbox(
                    value: true,
                    onChanged: (v) {},
                    activeColor: AppColors.primary,
                  ),
                  Text(
                    context.tr('save_card_securely'),
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.cairo(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimaryOf(context),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboard = TextInputType.text,
    List<TextInputFormatter>? formatters,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      inputFormatters: formatters,
      obscureText: obscure,
      style: GoogleFonts.shareTechMono(
        color: AppColors.textPrimaryOf(context),
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.shareTechMono(color: Colors.grey.withValues(alpha: 0.5)),
        filled: true,
        fillColor: AppColors.backgroundOf(context),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderOf(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderOf(context).withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}

