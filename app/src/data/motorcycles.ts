import type { Motorcycle } from '@/types';

/**
 * Starter catalog: popular motorcycles in Indonesia (Honda and Yamaha sell roughly
 * 9 of every 10 new bikes, so they make up most of the list).
 *
 * Prices are APPROXIMATE new OTR Jakarta ranges for illustration only.
 * Before launch they must be replaced with a verified, dated source.
 *
 * Kept in sync with supabase/seed.sql (used when the app runs without a server).
 */
export const MOTORCYCLES: Motorcycle[] = [
  // Matic (scooters): the largest segment by far
  { id: 'honda-beat', brand: 'Honda', model: 'BeAT', category: 'matic', generation: '2020–sekarang', priceMinIDR: 18_500_000, priceMaxIDR: 19_600_000, tint: '#B23A48' },
  { id: 'honda-vario-125', brand: 'Honda', model: 'Vario 125', category: 'matic', generation: '2022–sekarang', priceMinIDR: 23_000_000, priceMaxIDR: 24_500_000, tint: '#3B4A6B' },
  { id: 'honda-vario-160', brand: 'Honda', model: 'Vario 160', category: 'matic', generation: '2022–sekarang', priceMinIDR: 27_000_000, priceMaxIDR: 30_500_000, tint: '#2F3B52' },
  { id: 'honda-scoopy', brand: 'Honda', model: 'Scoopy', category: 'matic', generation: '2020–sekarang', priceMinIDR: 22_500_000, priceMaxIDR: 23_500_000, tint: '#C27B5A' },
  { id: 'honda-pcx-160', brand: 'Honda', model: 'PCX 160', category: 'matic', generation: '2021–sekarang', priceMinIDR: 33_000_000, priceMaxIDR: 41_000_000, tint: '#4A4E57' },
  { id: 'honda-adv-160', brand: 'Honda', model: 'ADV 160', category: 'matic', generation: '2022–sekarang', priceMinIDR: 37_000_000, priceMaxIDR: 40_500_000, tint: '#56603F' },
  { id: 'yamaha-nmax', brand: 'Yamaha', model: 'NMAX', category: 'matic', generation: '2020–sekarang', priceMinIDR: 31_000_000, priceMaxIDR: 41_000_000, tint: '#24425E' },
  { id: 'yamaha-aerox', brand: 'Yamaha', model: 'Aerox', category: 'matic', generation: '2020–sekarang', priceMinIDR: 29_000_000, priceMaxIDR: 36_000_000, tint: '#1F5C73' },
  { id: 'yamaha-fazzio', brand: 'Yamaha', model: 'Fazzio Hybrid', category: 'matic', generation: '2022–sekarang', priceMinIDR: 22_000_000, priceMaxIDR: 23_000_000, tint: '#6E8F87' },
  { id: 'yamaha-mio-m3', brand: 'Yamaha', model: 'Mio M3', category: 'matic', generation: '2014–sekarang', priceMinIDR: 17_000_000, priceMaxIDR: 18_000_000, tint: '#7A5C8C' },
  { id: 'yamaha-xmax', brand: 'Yamaha', model: 'XMAX 250', category: 'matic', generation: '2017–sekarang', priceMinIDR: 66_000_000, priceMaxIDR: 70_000_000, tint: '#2E3440' },
  // Bebek (underbones)
  { id: 'honda-supra-x-125', brand: 'Honda', model: 'Supra X 125', category: 'bebek', generation: '2014–sekarang', priceMinIDR: 19_500_000, priceMaxIDR: 20_500_000, tint: '#7A4A3A' },
  { id: 'honda-revo', brand: 'Honda', model: 'Revo', category: 'bebek', generation: '2014–sekarang', priceMinIDR: 16_000_000, priceMaxIDR: 17_500_000, tint: '#5E5A4B' },
  // Sport (faired)
  { id: 'honda-cbr150r', brand: 'Honda', model: 'CBR150R', category: 'sport', generation: '2021–sekarang', priceMinIDR: 37_000_000, priceMaxIDR: 41_000_000, tint: '#A33333' },
  { id: 'yamaha-r15', brand: 'Yamaha', model: 'R15', category: 'sport', generation: '2022–sekarang', priceMinIDR: 39_000_000, priceMaxIDR: 50_000_000, tint: '#1E3F8A' },
  { id: 'suzuki-gsx-r150', brand: 'Suzuki', model: 'GSX-R150', category: 'sport', generation: '2017–sekarang', priceMinIDR: 33_000_000, priceMaxIDR: 34_000_000, tint: '#2B5C9A' },
  { id: 'kawasaki-ninja-250', brand: 'Kawasaki', model: 'Ninja 250', category: 'sport', generation: '2018–sekarang', priceMinIDR: 70_000_000, priceMaxIDR: 90_000_000, tint: '#3E7A3A' },
  // Naked (street)
  { id: 'yamaha-vixion', brand: 'Yamaha', model: 'Vixion', category: 'naked', generation: '2017–sekarang', priceMinIDR: 30_000_000, priceMaxIDR: 31_000_000, tint: '#3A3F4A' },
  { id: 'honda-cb150r', brand: 'Honda', model: 'CB150R Streetfire', category: 'naked', generation: '2021–sekarang', priceMinIDR: 31_000_000, priceMaxIDR: 32_000_000, tint: '#8C3B2E' },
  // Trail
  { id: 'honda-crf150l', brand: 'Honda', model: 'CRF150L', category: 'trail', generation: '2017–sekarang', priceMinIDR: 36_000_000, priceMaxIDR: 37_000_000, tint: '#9E4A2A' },
  { id: 'kawasaki-klx150', brand: 'Kawasaki', model: 'KLX150', category: 'trail', generation: '2018–sekarang', priceMinIDR: 32_000_000, priceMaxIDR: 36_000_000, tint: '#4E7A2E' },
  // Klasik (retro)
  { id: 'kawasaki-w175', brand: 'Kawasaki', model: 'W175', category: 'klasik', generation: '2017–sekarang', priceMinIDR: 33_000_000, priceMaxIDR: 37_000_000, tint: '#6B5A3E' },
  // Listrik (electric)
  { id: 'honda-em1', brand: 'Honda', model: 'EM1 e:', category: 'listrik', generation: '2023–sekarang', priceMinIDR: 40_000_000, priceMaxIDR: 41_000_000, tint: '#3E7A6A' },
  { id: 'alva-one', brand: 'Alva', model: 'One', category: 'listrik', generation: '2022–sekarang', priceMinIDR: 37_000_000, priceMaxIDR: 40_000_000, tint: '#4A6E73' },
];

export function getMotorcycle(id: string | undefined): Motorcycle | undefined {
  return MOTORCYCLES.find((m) => m.id === id);
}
