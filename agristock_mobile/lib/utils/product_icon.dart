// Mirrors agristock-admin's core/utils/product-icon.ts — same mapping logic,
// same original icon set, just the Dart side of it.
String productIconAsset(String name, String unit) {
  final n = name.toLowerCase();
  if (n.contains('liquid')) return 'assets/images/products/egg-liquid.png';
  if (n.contains('powder')) return 'assets/images/products/egg-powder.png';
  if (unit == 'crate') return 'assets/images/products/egg-crate.png';
  if (unit == 'tray') return 'assets/images/products/egg-tray.png';
  return 'assets/images/products/egg-generic.png';
}
