# Online Alışveriş Platformu Veri Tabanı

Bir e-ticaret platformunun müşteri, ürün, satıcı ve sipariş verilerini modelleyen SQL bitirme projesi. Veri tabanı tasarımını, örnek verileri, güncelleme işlemlerini ve raporlama sorgularını tek bir dosyada içerir: [`bitirme_projesi.sql`](bitirme_projesi.sql)

**Kullanılan teknoloji:** MySQL 8

## ER diyagramı

```mermaid
erDiagram
    Musteri ||--o{ Siparis : verir
    Siparis ||--o{ Siparis_Detay : icerir
    Urun ||--o{ Siparis_Detay : "yer alir"
    Kategori ||--o{ Urun : siniflandirir
    Satici ||--o{ Urun : satar

    Musteri {
        int id PK
        varchar ad
        varchar soyad
        varchar email UK
        varchar sehir
        date kayit_tarihi
    }
    Kategori {
        int id PK
        varchar ad
    }
    Satici {
        int id PK
        varchar ad
        varchar adres
    }
    Urun {
        int id PK
        varchar ad
        decimal fiyat
        int stok
        int kategori_id FK
        int satici_id FK
    }
    Siparis {
        int id PK
        int musteri_id FK
        date tarih
        decimal toplam_tutar
        varchar odeme_turu
    }
    Siparis_Detay {
        int id PK
        int siparis_id FK
        int urun_id FK
        int adet
        decimal fiyat
    }
```

## Dosyanın içeriği

| Bölüm | İçerik |
|---|---|
| 1. Veri tabanı tasarımı | 6 tablo, birincil ve yabancı anahtarlar |
| 2. Örnek veri ekleme | Müşteri, kategori, satıcı, ürün ve sipariş kayıtları |
| 3. Güncelleme ve silme | Stok güncelleme, transaction ile yeni sipariş, `UPDATE`, `DELETE`, `TRUNCATE` |
| 4. Raporlama | En çok sipariş veren müşteriler, en çok satan ürünler, satıcı cirosu, şehir / kategori / ay bazlı özetler, `HAVING` |
| 5. JOIN sorguları | Siparişin müşteri, ürün ve satıcı bilgisi; hiç satılmamış ürünler; hiç sipariş vermemiş müşteriler |
| 6. İleri seviye | En kazançlı 3 kategori, ortalamanın üstündeki siparişler, elektronik ürün alan müşteriler |

## Çalıştırma

> **Dikkat:** Dosya baştan çalıştırılabilsin diye, varsa `OnlineAlisveris` adlı veri tabanını silip yeniden oluşturur.

```bash
mysql -u root -p --default-character-set=utf8mb4 -t < bitirme_projesi.sql
```

MySQL Workbench'te dosyayı açıp tamamını çalıştırmak da yeterlidir.

## Örnek sonuç

Satıcılara göre ciro:

| Satıcı | Ciro (TL) |
|---|---|
| TeknoSatıcı | 40.000 |
| ModaMerkezi | 800 |

## Tasarım kararları

- **Sipariş ve sipariş detayı ayrı tablolarda.** Bir sipariş birden fazla ürün içerebildiği için ürünler `Siparis_Detay` tablosunda tutulur.
- **Satış anındaki fiyat ayrıca saklanır.** Ürünün fiyatı sonradan değişse bile eski siparişlerin tutarı bozulmaz.
- **Yeni sipariş transaction içinde işlenir.** Sipariş, detay ve stok birlikte kaydedilir.
- **`toplam_tutar` detaylardan da hesaplanabilir.** Tutarsızlık olmaması için dosyanın sonunda ikisini karşılaştıran bir kontrol sorgusu vardır.
- **`TRUNCATE` geçici bir tabloda gösterilir.** MySQL, yabancı anahtarla başvurulan tablolarda buna izin vermez.
