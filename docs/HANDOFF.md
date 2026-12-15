# Devir notu: Sepadan (yeni oturum / yeni hesaplar için)

> Bu dosya, projeyi yeni bir Claude oturumunda ve yeni hesaplarda (GitHub + Supabase) devralmak için yazıldı.
> Önceki oturum: Kasım–Aralık 2026. Kullanıcı Türkçe konuşur; uygulamanın kendisi Endonezce + İngilizce'dir.

## Kullanıcı hakkında
- Proje sahibi teknik deneyimi olmayan biri. Telefondan (iPhone) çalışıyor, PC'si her zaman yanında değil.
- **Adım adım, basit Türkçe anlatım** istiyor; Supabase/GitHub ekranlarında nereye basacağını tek tek söyle, gerekirse doğrudan link ver.
- **Dürüst geri bildirim istiyor:** her söylediğine katılma, hatalarını ve eksiklerini açıkça söyle.
- Gizli anahtar (secret / service_role key, veritabanı şifresi) asla sohbete yazdırılmamalı; sadece **publishable key** ve **Project URL** istenir.

## Ürün kararları (değişmez kabul et, kullanıcı değiştirmedikçe)
1. **Sadece motosiklet** (Aralık 2026'da arabadan motosiklete geçildi). Her çeşit: matic, bebek, sport, naked, trail, klasik, listrik.
2. **Pazar: Endonezya.** Fiyatlar rupiah, "jt" (juta) formatında.
3. **Uygulama dilleri: sadece Bahasa Indonesia (varsayılan) ve English.** Türkçe kaldırıldı.
4. **Reklam yok, ücretli yorum yok.** Olumsuz yorumlar marka istedi diye silinmez.
5. Görünüm: Pinterest tarzı iki sütunlu akış.
6. Çekirdek fikir: sahibin **gerçekten ödediği fiyat** + **"parasına değdi mi?"** + **"tekrar alır mıydın?"** + artı/eksi + "iyi/sorun" etiketli fotoğraflar.
7. 👍/👎 oyları herkese açık ve **sahip puanından ayrı** tutulur.
8. Uygulama adı şimdilik **Sepadan** (marka/mağaza müsaitliği henüz kontrol edilmedi).

## Teknik yapı
- `app/`: Expo SDK 58 + React Native + TypeScript + Expo Router. Ekranlar `app/src/app/`.
  - `(tabs)/index.tsx` akış · `motor/[id].tsx` model sayfası · `review/new.tsx` yorum yaz/düzenle/sil · `sign-in.tsx` · `moderation.tsx` · `(tabs)/about.tsx`
  - Veri: `src/store/` (auth, catalog, reviews, votes), `src/lib/` (supabase istemcisi, istatistik, moderasyon, fotoğraf sıkıştırma), metinler `src/i18n/strings.ts`.
  - `app/.env`: `EXPO_PUBLIC_SUPABASE_URL` ve `EXPO_PUBLIC_SUPABASE_KEY` (publishable). **Yeni Supabase projesinde bu iki değer güncellenmeli.**
  - `EXPO_PUBLIC_SUPABASE_DISABLED=1` ile sunucusuz demo modu (örnek yorumlar, "Contoh" etiketli).
  - `EXPO_PUBLIC_PASSWORD_RESET=1`: şifre sıfırlama (kodla). **Kapalı**, çünkü Supabase e-posta şablonu ancak özel SMTP bağlanınca düzenlenebiliyor.
- `supabase/`:
  - `migrations/0001_init.sql`, `0002_storage_select_own.sql`, `0003_motorcycles_only.sql` + `seed.sql` (24 motosiklet, fiyatlar **yaklaşık/doğrulanmamış**).
  - **`setup_new_project.sql` = hepsinin birleşimi; yeni, boş bir projede SQL Editor'de tek seferde çalıştırılır.** (Yeni hesap için bunu kullan.)
  - Güvenlik: RLS ile kullanıcı sadece kendi satırını yazar; hesap başına model başına tek yorum ve tek oy; moderatör dışında kimse yorumu gizleyemez/doğrulayamaz (trigger); bildirimleri sadece moderatör okur; fotoğraflar `review-photos` bucket'ında kullanıcı klasörüne.
  - İlk moderatör: kullanıcı kayıt olduktan sonra SQL Editor'de
    `update profiles set is_moderator = true where id = (select id from auth.users where email = 'E-POSTA');`

## Biten özellikler
Akış + arama + kategori filtresi · model sayfası (puan, % değdi, % tekrar alırdım, ödenen fiyat vs sıfır fiyatı, konu puanları, en sık artı/eksi, fotoğraflar) · e-posta+şifre kayıt/giriş · yorum yaz/düzenle/sil (fotoğraflı, fotoğraflar 1600 px JPEG'e sıkıştırılır) · 👍/👎 · yorum bildirme + moderasyon ekranı · kalıcı dil seçimi.

## Yeni hesaplarda yapılacaklar (sırayla)
1. **GitHub (yeni hesap):** boş private repo `sepadan` → eski repodan import (aşağıya bak) → Claude GitHub App'i repoya kur → claude.ai'de GitHub bağlantısını yeni hesaba çevir → yeni oturumu bu repoyla aç.
2. **Supabase (yeni hesap):** proje `sepadan`, bölge Singapore → `supabase/setup_new_project.sql` çalıştır → Authentication > Email > **Confirm email KAPALI** (beta için; ücretsiz e-posta saatte birkaç mail atıyor) → URL + publishable key'i al.
3. **Kodda:** `app/.env` güncelle; oturum ortamının ağ izinlerine yeni `xxxx.supabase.co` host'unu ekle (eski: `eaxndglwjuspiitqpojt.supabase.co`, artık kullanılmayacak).
4. **Uçtan uca test** (gerçek veritabanında): kayıt → oy → fotoğraflı yorum → düzenle → sil (dosya da silinmeli) → aynı modele ikinci yorum engellenmeli → bildirim. Test hesaplarını sonra kullanıcıya sildir (Authentication > Users).
5. **iPhone testi:** kullanıcının PC'sinde `cd app && npm install && npx expo start`, iPhone'da Expo Go ile QR. (Kullanıcı Expo Go'yu kurdu.)
6. Expo projesi: kullanıcının eski hesabında "Sapada atlas 1.0" adlı bir Expo projesi var; yeni hesapta `sepadan` slug'lı yeni bir Expo projesi açılması daha temiz.

## Bekleyen işler / bilinen eksikler
- Gerçek iPhone'da hiç denenmedi (en öncelikli).
- Özel SMTP + alan adı yok → şifre sıfırlama kapalı, e-posta onayı kapalı.
- Hesap silme özelliği yok; silinen hesabın fotoğraf dosyaları otomatik silinmiyor.
- Fiyat kaynağı doğrulanmadı; model listesi kullanıcıyla gözden geçirilmeli (Genio, Stylo, Gear, Lexi, ZX-25R… eklenebilir).
- Google/Apple/telefon ile giriş yok. Kullanım şartları + gizlilik politikası yok (mağaza için zorunlu).
- Ücretsiz Supabase projesi 7 gün kullanılmazsa uykuya geçiyor (eskisinde oldu).
- Maliyet (yayın için): Apple Developer 99 $/yıl, Google Play 25 $ tek sefer, alan adı ~10–25 $/yıl, Supabase Pro ~25 $/ay önerilir.

## Test notları (geliştirici için)
- `cd app && npx tsc --noEmit` (önce `npx expo start --web` bir kez çalışmalı ki typed routes üretilsin).
- Veritabanı: yerel Postgres 16 + `auth`/`storage` şeması taklitleriyle migration ve RLS testleri yapıldı.
- Tarayıcı testi: Playwright, `proxy: { server: HTTPS_PROXY, bypass: 'localhost,127.0.0.1' }` ile (yoksa localhost proxy'ye gider).
- Supabase Storage, dosya silmek için SELECT izni de istiyor (0002 bunun için).
