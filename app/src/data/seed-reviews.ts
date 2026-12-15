import type { Review } from '@/types';

/**
 * SAMPLE reviews, shown only in demo mode (no server configured). Every one is flagged
 * `isDemo` and shown with a "Contoh / Örnek" badge. Publishing invented owner reviews
 * as real would destroy the trust the app depends on, so they never go to the database.
 */
export const SEED_REVIEWS: Review[] = [
  {
    id: 'demo-1', motorcycleId: 'honda-beat', authorName: 'Pengguna contoh', modelYear: 2023, variant: 'CBS',
    pricePaidIDR: 18_900_000, condition: 'new', city: 'Jakarta', monthsOwned: 20, overall: 4,
    aspects: { buildQuality: 3, comfort: 3, fuel: 5, afterSales: 5 }, worthIt: 'yes', wouldBuyAgain: true,
    pros: ['Sangat irit', 'Bengkel AHASS ada di mana-mana'], cons: ['Rangka terasa tipis', 'Bagasi kecil'],
    body: 'Untuk harian dan ojol sangat cocok. Bensin 1 liter bisa hampir 55 km. Tapi bodi terasa ringkih dan bergetar di kecepatan tinggi.',
    photos: [], createdAt: '2026-10-12', isDemo: true,
  },
  {
    id: 'demo-2', motorcycleId: 'yamaha-nmax', authorName: 'Pengguna contoh', modelYear: 2024, variant: 'Turbo Tech',
    pricePaidIDR: 38_500_000, condition: 'new', city: 'Bandung', monthsOwned: 9, overall: 4,
    aspects: { buildQuality: 4, comfort: 5, fuel: 4, afterSales: 4 }, worthIt: 'yes', wouldBuyAgain: true,
    pros: ['Nyaman untuk boncengan', 'Fitur lengkap'], cons: ['Berat saat parkir'],
    body: 'Untuk perjalanan jauh sangat nyaman. Harganya lumayan, tapi fiturnya sepadan.',
    photos: [], createdAt: '2026-11-03', isDemo: true,
  },
  {
    id: 'demo-3', motorcycleId: 'honda-vario-160', authorName: 'Pengguna contoh', modelYear: 2023, variant: 'ABS',
    pricePaidIDR: 30_200_000, condition: 'new', city: 'Surabaya', monthsOwned: 14, overall: 3,
    aspects: { buildQuality: 3, comfort: 3, fuel: 4, afterSales: 4 }, worthIt: 'unsure', wouldBuyAgain: false,
    pros: ['Tarikan kuat'], cons: ['Ada karat di rangka bagian bawah', 'Jok keras'],
    body: 'Mesin bagus, tapi setelah setahun muncul karat di rangka bagian bawah. Jok juga keras untuk perjalanan jauh.',
    photos: [], createdAt: '2026-09-21', isDemo: true,
  },
  {
    id: 'demo-4', motorcycleId: 'yamaha-r15', authorName: 'Pengguna contoh', modelYear: 2022, variant: 'V4 Connected',
    pricePaidIDR: 42_000_000, condition: 'used', city: 'Yogyakarta', monthsOwned: 18, overall: 5,
    aspects: { buildQuality: 5, comfort: 2, fuel: 4, afterSales: 3 }, worthIt: 'yes', wouldBuyAgain: true,
    pros: ['Handling sangat stabil', 'Desain keren'], cons: ['Posisi duduk pegal untuk jarak jauh'],
    body: 'Motor sport terbaik di kelasnya menurut saya. Tapi tidak cocok untuk harian jarak jauh.',
    photos: [], createdAt: '2026-08-15', isDemo: true,
  },
  {
    id: 'demo-5', motorcycleId: 'alva-one', authorName: 'Pengguna contoh', modelYear: 2023,
    pricePaidIDR: 38_000_000, condition: 'new', city: 'Jakarta', monthsOwned: 12, overall: 3,
    aspects: { buildQuality: 4, comfort: 4, fuel: 5, afterSales: 2 }, worthIt: 'no', wouldBuyAgain: false,
    pros: ['Biaya listrik sangat murah', 'Senyap'], cons: ['Harga jual kembali jatuh', 'Bengkel resmi sedikit'],
    body: 'Biaya harian sangat murah, tapi layanan purna jual dan harga jual kembali masih jadi masalah.',
    photos: [], createdAt: '2026-10-28', isDemo: true,
  },
];
