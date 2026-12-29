// Maps a payment method string (chosen on the mobile app's checkout screen)
// to a small accent class for display — a colored dot + the plain name,
// never a reproduction of any provider's actual logo artwork.
export function paymentChipClass(method: string): string {
  const m = method.toLowerCase();
  if (m.includes('mtn')) return 'pay-chip pay-mtn';
  if (m.includes('airtel')) return 'pay-chip pay-airtel';
  if (m.includes('card')) return 'pay-chip pay-card';
  return 'pay-chip pay-cash';
}
