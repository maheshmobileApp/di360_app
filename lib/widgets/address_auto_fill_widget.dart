import 'dart:async';
import 'package:di360_flutter/core/http_service.dart';
import 'package:dio/dio.dart';
import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/core/api_constants.dart';
import 'package:flutter/material.dart';

class AddressPrediction {
  final String description;
  final String placeId;
  final double? latitude;
  final double? longitude;

  AddressPrediction({
    required this.description,
    required this.placeId,
    this.latitude,
    this.longitude,
  });
}

class AddressAutoFillWidget extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final FutureOr<void> Function(AddressPrediction)? getPlaceDetailWithLatLng;
  final FutureOr<void> Function(AddressPrediction)? itemClick;
  final String? title;

  const AddressAutoFillWidget({
    super.key,
    required this.controller,
    this.focusNode,
    this.getPlaceDetailWithLatLng,
    this.itemClick,
    this.title,
  });

  @override
  State<AddressAutoFillWidget> createState() => _AddressAutoFillWidgetState();
}

class _AddressAutoFillWidgetState extends State<AddressAutoFillWidget> {
  final Dio _dio = Dio();

  Timer? _debounce;

  List<AddressPrediction> _predictions = [];

  bool _isLoading = false;
  bool _isSelecting = false;

  int _requestId = 0;

  HttpService http = HttpService();

  static String _autocompleteUrl =
      'https://places.googleapis.com/v1/places:autocomplete?key=${ApiConst.googleAPIKey}';

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final requestId = ++_requestId;
    final input = value.trim();

    setState(() {
      _predictions.clear();
      _isLoading = false;
    });

    if (input.length < 3) return;

    _debounce = Timer(const Duration(milliseconds: 600), () {
      _getPlaceSuggestions(input, requestId);
    });
  }

  Future<void> _getPlaceSuggestions(String input, int requestId) async {
    if (!mounted || requestId != _requestId) return;

    setState(() {
      _isLoading = true;
    });

    var headersPayload = {
      'Content-Type': ApiConst.contentType,
      'X-Android-Package': 'com.dentalinterface360.app',
      'X-Android-Cert':
          '620613F9036E934655DCE1422F190878DC2C06FC',
    };

    try {
      final response = await _dio.post(_autocompleteUrl,
          options: Options(headers: headersPayload), data: {"input": input});

      if (!mounted || requestId != _requestId) return;

      final suggestions = response.data['suggestions'] as List? ?? [];

      final List<AddressPrediction> results = [];

      for (final suggestion in suggestions) {
        final prediction = suggestion['placePrediction'];

        if (prediction == null) continue;

        final description = prediction['text']?['text'] ?? '';
        final placeId = prediction['placeId'] ?? '';

        if (description.isNotEmpty && placeId.isNotEmpty) {
          results.add(
            AddressPrediction(
              description: description,
              placeId: placeId,
            ),
          );
        }
      }

      setState(() {
        _predictions = results;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Places Autocomplete Error: $e');

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _predictions.clear();
        _isLoading = false;
      });
    }
  }

  Future<void> _selectPlace(AddressPrediction prediction) async {
    _debounce?.cancel();
    ++_requestId;

    setState(() {
      _isSelecting = true;
      _isLoading = false;
      _predictions.clear();
    });

    widget.controller.text = prediction.description;
    widget.controller.selection = TextSelection.fromPosition(
      TextPosition(offset: widget.controller.text.length),
    );

    FocusScope.of(context).unfocus();

    try {
      await widget.itemClick?.call(prediction);

      final response = await _dio.get(
        'https://places.googleapis.com/v1/places/'
        '${Uri.encodeComponent(prediction.placeId)}',
        options: Options(
          headers: {
            'X-Goog-Api-Key': ApiConst.googleAPIKey,
            'X-Goog-FieldMask': 'location,formattedAddress',
          },
        ),
      );

      if (!mounted) return;

      final location = response.data['location'];

      final selectedPlace = AddressPrediction(
        description:
            response.data['formattedAddress'] ?? prediction.description,
        placeId: prediction.placeId,
        latitude: (location?['latitude'] as num?)?.toDouble(),
        longitude: (location?['longitude'] as num?)?.toDouble(),
      );

      await widget.getPlaceDetailWithLatLng?.call(selectedPlace);
    } catch (e) {
      debugPrint('Place Details Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSelecting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _dio.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.title ?? 'Address',
              style: TextStyles.regular3(color: AppColors.black),
            ),
            const Text(
              ' *',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search Address',
            hintStyle: TextStyles.regular4(color: AppColors.dropDownHint),
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 12,
            ),
            suffixIcon: _isLoading || _isSelecting
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : widget.controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _debounce?.cancel();
                          ++_requestId;
                          widget.controller.clear();
                          setState(() {
                            _predictions.clear();
                            _isLoading = false;
                          });
                        },
                      )
                    : null,
          ),
        ),
        if (_predictions.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: _predictions.length,
              itemBuilder: (context, index) {
                final prediction = _predictions[index];

                return InkWell(
                  onTap: () => _selectPlace(prediction),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            prediction.description,
                            style: TextStyles.regular4(
                              color: AppColors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
