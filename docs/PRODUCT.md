# Ürün notları ve yol haritası

## Tek cümlelik tanım
Endonezya'da motosiklet almak isteyen birine, o motosikletin gerçek sahiplerinin **ödediği fiyatı** ve **"parasına değdi mi?"** cevabını tek sayfada gösteren, reklamsız bir platform.

## Neden motosiklet ve neden Endonezya
> Aralık 2026 kararı: uygulama arabadan motosiklete geçti. Odak her çeşit motosiklet.

- Endonezya dünyanın en büyük motosiklet pazarlarından biri: yılda ~6 milyon yeni satış (arabanın ~6 katı), yollarda 120 milyonun üzerinde motosiklet. Yorum yazabilecek kitle çok daha büyük, bu da boş platform sorununu hafifletir.
- Motosiklet çoğu aile için en büyük ikinci harcama ve günlük geçim aracı (ojol, kurye). Yanlış alımın bedeli ağır.
- Honda ve Yamaha yeni satışların ~%90'ını yapıyor: 25–30 modelle pazarın büyük kısmı kapsanır.
- Risk: motosiklet arabadan ucuz olduğu için alım öncesi araştırma daha kısa olabilir. Bu yüzden içerik kısa ve hızlı okunur olmalı ("değdi mi?" yüzdesi, en sık şikayetler).
- Bugünkü kaynakların sorunları var. YouTube'daki incelemeler kısa süreli test sürüşlerine dayanıyor ve çoğu sponsorlu. OLX ilan sitesi; sahiplerin uzun süreli deneyimini göstermiyor ve reklamla dolu.

## Değişmez ilkeler
1. **Reklam yok, ücretli yorum yok.** Markalardan para alınırsa güven biter.
2. **Olumsuz yorumlar markanın talebiyle silinmez.** Sadece hakaret ve kişisel bilgi içerenler kaldırılır.
3. **Gerçek ödenen fiyat esastır.** Broşür fiyatı yalnızca karşılaştırma için gösterilir.
4. **Örnek veya uydurma yorum yayında asla gerçekmiş gibi gösterilmez.**

## Dürüst risk listesi
| Risk | Neden önemli | Plan |
|---|---|---|
| **Boş platform (cold start)** | Yorum olmazsa kullanıcı gelmez, kullanıcı gelmezse yorum olmaz. En büyük risk bu. | İlk 200–300 yorumu elle topla: kendi çevren, motosiklet Facebook grupları, Kaskus, model kulüpleri (ör. NMAX, Vario, BeAT kulüpleri), ojol sürücü toplulukları, bengkel'ler. |
| **Sahte yorum** | Bayiler kendi motosikletlerini övüp rakipleri kötüleyebilir. | "Doğrulanmış alıcı" rozeti (STNK veya fatura fotoğrafı, kişisel bilgiler gizlenmiş), hesap başına model başına tek yorum, şüpheli davranış tespiti. |
| **Hukuki risk** | Endonezya'da ITE yasası kapsamında markalar olumsuz yorumlar için şikayet açabiliyor. | Kullanım şartları, "kişisel deneyim" çerçevesi, moderasyon kuralları. **Yayından önce yerel bir avukata danışılmalı.** |
| **Kişisel veri** | Endonezya'nın kişisel veri koruma yasası (UU PDP) yürürlükte. STNK fotoğrafları hassas veri. | Doğrulama fotoğrafı saklanmaz; onaydan sonra silinir. |
| **Gelir modeli** | Reklam olmayacaksa nereden para gelecek? | Ancak trafik oluştuktan sonra düşünülür. Seçenekler: kullanıcıya premium rapor (ör. "bu fiyat iyi mi?" analizi), ikinci el alıcısına ekspertiz/sigorta yönlendirmesi (açıkça etiketlenmiş). Markaya veri satmak yorum yazanların güvenini sarsabilir. |

## Yol haritası

**Aşama 0: prototip** ✅

**Aşama 1: gerçek kullanıcılarla ilk sürüm (kapalı beta)**
- [x] Sunucu: Supabase (veritabanı, güvenlik kuralları, fotoğraf depolama)
- [x] E-posta + şifre ile kayıt/giriş
- [x] Yorum yazma, düzenleme, silme (fotoğraflar dahil); hesap başına model başına tek yorum
- [x] Beğen/beğenme oyları (hesap başına tek oy)
- [ ] **Gerçek iPhone'da test** (Expo Go)
- [ ] Kendi e-posta servisi (SMTP) + alan adı → sonra "şifremi unuttum"u aç (kodu hazır, kapalı)
- [ ] E-posta onayını yeniden aç (şu an beta için kapalı)
- [x] Yorum bildirme butonu + moderasyon ekranı (moderatör: bildirilen yorumu gizle / bildirimi yok say)
- [ ] Hesap silme özelliği; silinen hesabın fotoğraf dosyalarının da otomatik silinmesi
- [x] Dil seçiminin kalıcı olması
- [x] Fotoğraf sıkıştırma (en uzun kenar 1600 px, JPEG)
- [ ] Gerçek, tarihli fiyat kaynağı
- [ ] Google / Apple / telefon numarası ile giriş
- [ ] Kullanım şartları ve gizlilik politikası (mağaza için zorunlu)
- [ ] Ayrı model kayıtları: varyant (G/V/Q, HV), yıl, vites tipi

**Aşama 2: güven ve keşif**
- Doğrulanmış alıcı rozeti.
- Benzer şikayetlerin gruplanması (ör. "pintu ringan" ve "pintunya tipis" aynı sorun sayılsın). Yapay zekayla özet: "Sahiplerin %40'ı kapılardan şikayet ediyor".
- Model karşılaştırma (ör. NMAX ve PCX yan yana).
- Kullanım süresine göre görünüm: 6. aydaki ve 3. yıldaki memnuniyet farkı.
- Mağaza yayını (EAS Build ile App Store ve Google Play).

**Aşama 3: genişleme**
- Başka ülkeler (Malezya, Filipinler, Tayland). Aynı modelin farklı pazarlardaki adlarını eşleştirmek gerekecek (ör. Honda BeAT / Dio / Vision gibi bölgesel isimler).
- Para birimi ve yıl farkını hesaba katan ülke karşılaştırması.
- Yedek parça ve servis maliyeti bilgisi (model başına ortalama servis ücreti).

## Ölçülecek şeyler (yatırımcıya gösterilecekler)
- Haftalık yeni yorum sayısı ve fotoğraflı yorumların oranı.
- Model sayfasını açanların ne kadarının sayfada 30 saniyeden fazla kaldığı.
- Yorum yazanların ne kadarının 30 gün sonra hâlâ aktif olduğu.
- En az 10 yorumu olan model sayısı (kapsama).
