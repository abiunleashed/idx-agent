-- Starter motorcycle catalog (same as app/src/data/motorcycles.ts).
-- Prices are APPROXIMATE and must be replaced with a verified, dated source before launch.
insert into public.motorcycles (id, brand, model, category, generation, price_min_idr, price_max_idr, price_source, tint) values
  ('honda-beat', 'Honda', 'BeAT', 'matic', '2020–sekarang', 18500000, 19600000, 'approximate, unverified', '#B23A48'),
  ('honda-vario-125', 'Honda', 'Vario 125', 'matic', '2022–sekarang', 23000000, 24500000, 'approximate, unverified', '#3B4A6B'),
  ('honda-vario-160', 'Honda', 'Vario 160', 'matic', '2022–sekarang', 27000000, 30500000, 'approximate, unverified', '#2F3B52'),
  ('honda-scoopy', 'Honda', 'Scoopy', 'matic', '2020–sekarang', 22500000, 23500000, 'approximate, unverified', '#C27B5A'),
  ('honda-pcx-160', 'Honda', 'PCX 160', 'matic', '2021–sekarang', 33000000, 41000000, 'approximate, unverified', '#4A4E57'),
  ('honda-adv-160', 'Honda', 'ADV 160', 'matic', '2022–sekarang', 37000000, 40500000, 'approximate, unverified', '#56603F'),
  ('yamaha-nmax', 'Yamaha', 'NMAX', 'matic', '2020–sekarang', 31000000, 41000000, 'approximate, unverified', '#24425E'),
  ('yamaha-aerox', 'Yamaha', 'Aerox', 'matic', '2020–sekarang', 29000000, 36000000, 'approximate, unverified', '#1F5C73'),
  ('yamaha-fazzio', 'Yamaha', 'Fazzio Hybrid', 'matic', '2022–sekarang', 22000000, 23000000, 'approximate, unverified', '#6E8F87'),
  ('yamaha-mio-m3', 'Yamaha', 'Mio M3', 'matic', '2014–sekarang', 17000000, 18000000, 'approximate, unverified', '#7A5C8C'),
  ('yamaha-xmax', 'Yamaha', 'XMAX 250', 'matic', '2017–sekarang', 66000000, 70000000, 'approximate, unverified', '#2E3440'),
  ('honda-supra-x-125', 'Honda', 'Supra X 125', 'bebek', '2014–sekarang', 19500000, 20500000, 'approximate, unverified', '#7A4A3A'),
  ('honda-revo', 'Honda', 'Revo', 'bebek', '2014–sekarang', 16000000, 17500000, 'approximate, unverified', '#5E5A4B'),
  ('honda-cbr150r', 'Honda', 'CBR150R', 'sport', '2021–sekarang', 37000000, 41000000, 'approximate, unverified', '#A33333'),
  ('yamaha-r15', 'Yamaha', 'R15', 'sport', '2022–sekarang', 39000000, 50000000, 'approximate, unverified', '#1E3F8A'),
  ('suzuki-gsx-r150', 'Suzuki', 'GSX-R150', 'sport', '2017–sekarang', 33000000, 34000000, 'approximate, unverified', '#2B5C9A'),
  ('kawasaki-ninja-250', 'Kawasaki', 'Ninja 250', 'sport', '2018–sekarang', 70000000, 90000000, 'approximate, unverified', '#3E7A3A'),
  ('yamaha-vixion', 'Yamaha', 'Vixion', 'naked', '2017–sekarang', 30000000, 31000000, 'approximate, unverified', '#3A3F4A'),
  ('honda-cb150r', 'Honda', 'CB150R Streetfire', 'naked', '2021–sekarang', 31000000, 32000000, 'approximate, unverified', '#8C3B2E'),
  ('honda-crf150l', 'Honda', 'CRF150L', 'trail', '2017–sekarang', 36000000, 37000000, 'approximate, unverified', '#9E4A2A'),
  ('kawasaki-klx150', 'Kawasaki', 'KLX150', 'trail', '2018–sekarang', 32000000, 36000000, 'approximate, unverified', '#4E7A2E'),
  ('kawasaki-w175', 'Kawasaki', 'W175', 'klasik', '2017–sekarang', 33000000, 37000000, 'approximate, unverified', '#6B5A3E'),
  ('honda-em1', 'Honda', 'EM1 e:', 'listrik', '2023–sekarang', 40000000, 41000000, 'approximate, unverified', '#3E7A6A'),
  ('alva-one', 'Alva', 'One', 'listrik', '2022–sekarang', 37000000, 40000000, 'approximate, unverified', '#4A6E73')
on conflict (id) do nothing;
