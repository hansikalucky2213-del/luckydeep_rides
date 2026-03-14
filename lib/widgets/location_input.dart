import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Location Input - Input field for pickup/drop location
class LocationInput extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final IconData icon;
  final Color iconColor;
  final bool isPickup;
  final FocusNode? focusNode;
  final bool readOnly;
  final bool autofocus;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final VoidCallback? onMapTap;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;

  const LocationInput({
    super.key,
    this.controller,
    required this.hint,
    required this.icon,
    required this.iconColor,
    this.isPickup = true,
    this.focusNode,
    this.readOnly = false,
    this.autofocus = false,
    this.onTap,
    this.onClear,
    this.onMapTap,
    this.onChanged,
    this.onSubmitted,
  });

  /// Pickup location input factory
  factory LocationInput.pickup({
    TextEditingController? controller,
    String hint = 'Enter pickup location',
    FocusNode? focusNode,
    bool readOnly = false,
    bool autofocus = false,
    VoidCallback? onTap,
    VoidCallback? onClear,
    VoidCallback? onMapTap,
    void Function(String)? onChanged,
    void Function(String)? onSubmitted,
  }) {
    return LocationInput(
      controller: controller,
      hint: hint,
      icon: Icons.radio_button_checked,
      iconColor: AppColors.success,
      isPickup: true,
      focusNode: focusNode,
      readOnly: readOnly,
      autofocus: autofocus,
      onTap: onTap,
      onClear: onClear,
      onMapTap: onMapTap,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }

  /// Drop location input factory
  factory LocationInput.drop({
    TextEditingController? controller,
    String hint = 'Enter drop location',
    FocusNode? focusNode,
    bool readOnly = false,
    bool autofocus = false,
    VoidCallback? onTap,
    VoidCallback? onClear,
    VoidCallback? onMapTap,
    void Function(String)? onChanged,
    void Function(String)? onSubmitted,
  }) {
    return LocationInput(
      controller: controller,
      hint: hint,
      icon: Icons.location_on,
      iconColor: AppColors.error,
      isPickup: false,
      focusNode: focusNode,
      readOnly: readOnly,
      autofocus: autofocus,
      onTap: onTap,
      onClear: onClear,
      onMapTap: onMapTap,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasText = controller?.text.isNotEmpty ?? false;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5F1FF)),
      ),
      child: Row(
        children: [
          // Location icon
          Container(
            padding: const EdgeInsets.all(12),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),

          // Text field
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              readOnly: readOnly,
              autofocus: autofocus,
              onTap: onTap,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[400],
                  fontWeight: FontWeight.normal,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          // Clear/Map button
          if (hasText && onClear != null)
            IconButton(
              icon: Icon(Icons.clear, color: Colors.grey[500], size: 20),
              onPressed: onClear,
              padding: const EdgeInsets.all(8),
            )
          else if (onMapTap != null)
            IconButton(
              icon: Icon(Icons.map_outlined, color: Colors.grey[500], size: 20),
              onPressed: onMapTap,
              padding: const EdgeInsets.all(8),
            ),
        ],
      ),
    );
  }
}

/// Location Input Card - Combined pickup and drop inputs
class LocationInputCard extends StatelessWidget {
  final TextEditingController? pickupController;
  final TextEditingController? dropController;
  final FocusNode? pickupFocusNode;
  final FocusNode? dropFocusNode;
  final VoidCallback? onPickupTap;
  final VoidCallback? onDropTap;
  final VoidCallback? onPickupMapTap;
  final VoidCallback? onDropMapTap;
  final VoidCallback? onSwap;
  final void Function(String)? onPickupChanged;
  final void Function(String)? onDropChanged;
  final bool pickupReadOnly;
  final bool dropReadOnly;

  const LocationInputCard({
    super.key,
    this.pickupController,
    this.dropController,
    this.pickupFocusNode,
    this.dropFocusNode,
    this.onPickupTap,
    this.onDropTap,
    this.onPickupMapTap,
    this.onDropMapTap,
    this.onSwap,
    this.onPickupChanged,
    this.onDropChanged,
    this.pickupReadOnly = false,
    this.dropReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Location dots and line
          Padding(
            padding: const EdgeInsets.only(top: 16, right: 12),
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 2,
                  height: 36,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),

          // Inputs
          Expanded(
            child: Column(
              children: [
                LocationInput.pickup(
                  controller: pickupController,
                  focusNode: pickupFocusNode,
                  readOnly: pickupReadOnly,
                  onTap: onPickupTap,
                  onMapTap: onPickupMapTap,
                  onChanged: onPickupChanged,
                  onClear: pickupController != null ? () => pickupController!.clear() : null,
                ),
                const SizedBox(height: 12),
                LocationInput.drop(
                  controller: dropController,
                  focusNode: dropFocusNode,
                  readOnly: dropReadOnly,
                  onTap: onDropTap,
                  onMapTap: onDropMapTap,
                  onChanged: onDropChanged,
                  onClear: dropController != null ? () => dropController!.clear() : null,
                ),
              ],
            ),
          ),

          // Swap button
          if (onSwap != null)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 28),
              child: IconButton(
                icon: Icon(Icons.swap_vert, color: Colors.grey[600]),
                onPressed: onSwap,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.grey[100],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Place Suggestion Tile - For autocomplete results
class PlaceSuggestionTile extends StatelessWidget {
  final String mainText;
  final String? secondaryText;
  final String? distance;
  final IconData? icon;
  final bool isSaved;
  final VoidCallback? onTap;
  final VoidCallback? onSave;

  const PlaceSuggestionTile({
    super.key,
    required this.mainText,
    this.secondaryText,
    this.distance,
    this.icon,
    this.isSaved = false,
    this.onTap,
    this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F9FF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon ?? Icons.location_on_outlined,
          color: Colors.grey[600],
          size: 20,
        ),
      ),
      title: Text(
        mainText,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1A1A1A),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: secondaryText != null
          ? Text(
              secondaryText!,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[500],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (distance != null)
            Text(
              distance!,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
                fontWeight: FontWeight.w500,
              ),
            ),
          if (onSave != null)
            IconButton(
              icon: Icon(
                isSaved ? Icons.favorite : Icons.favorite_border,
                color: isSaved ? Colors.red : Colors.grey[400],
                size: 20,
              ),
              onPressed: onSave,
            ),
        ],
      ),
    );
  }
}

/// Saved Place Tile - For saved locations list
class SavedPlaceTile extends StatelessWidget {
  final String title;
  final String address;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const SavedPlaceTile({
    super.key,
    required this.title,
    required this.address,
    this.icon = Icons.location_on,
    this.iconColor,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: (iconColor ?? AppColors.accent).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: iconColor ?? AppColors.accent,
          size: 22,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1A1A1A),
        ),
      ),
      subtitle: Text(
        address,
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey[500],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: onDelete != null
          ? IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.grey[400], size: 20),
              onPressed: onDelete,
            )
          : const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }
}

