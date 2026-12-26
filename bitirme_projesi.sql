-- ========================================
-- 1. VERİ TABANI TASARIMI
-- ========================================

DROP DATABASE IF EXISTS OnlineAlisveris;
CREATE DATABASE OnlineAlisveris CHARACTER SET utf8mb4;
USE OnlineAlisveris;

-- Müşteri tablosu
CREATE TABLE Musteri (
    id INT PRIMARY KEY AUTO_INCREMENT,
    ad VARCHAR(50),
    soyad VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    sehir VARCHAR(50),
    kayit_tarihi DATE
);

-- Kategori tablosu
CREATE TABLE Kategori (
    id INT PRIMARY KEY AUTO_INCREMENT,
    ad VARCHAR(50)
);

-- Satıcı tablosu
CREATE TABLE Satici (
    id INT PRIMARY KEY AUTO_INCREMENT,
    ad VARCHAR(100),
    adres VARCHAR(200)
);

-- Ürün tablosu
CREATE TABLE Urun (
    id INT PRIMARY KEY AUTO_INCREMENT,
    ad VARCHAR(100),
    fiyat DECIMAL(10,2),
    stok INT,
    kategori_id INT,
    satici_id INT,
    FOREIGN KEY (kategori_id) REFERENCES Kategori(id),
    FOREIGN KEY (satici_id) REFERENCES Satici(id)
);

-- Sipariş tablosu
CREATE TABLE Siparis (
    id INT PRIMARY KEY AUTO_INCREMENT,
    musteri_id INT,
    tarih DATE,
    toplam_tutar DECIMAL(10,2),
    odeme_turu VARCHAR(20),
    FOREIGN KEY (musteri_id) REFERENCES Musteri(id)
);

-- Sipariş Detay tablosu
CREATE TABLE Siparis_Detay (
    id INT PRIMARY KEY AUTO_INCREMENT,
    siparis_id INT,
    urun_id INT,
    adet INT,
    fiyat DECIMAL(10,2),
    FOREIGN KEY (siparis_id) REFERENCES Siparis(id),
    FOREIGN KEY (urun_id) REFERENCES Urun(id)
);

-- ========================================
-- 2. ÖRNEK VERİ EKLEME
-- ========================================

-- Müşteriler
INSERT INTO Musteri (ad, soyad, email, sehir, kayit_tarihi) VALUES
('Ahmet', 'Yılmaz', 'ahmet@example.com', 'İstanbul', '2023-01-10'),
('Ayşe', 'Demir', 'ayse@example.com', 'Ankara', '2023-03-05'),
('Mehmet', 'Kara', 'mehmet@example.com', 'İzmir', '2023-02-15'),
('Zeynep', 'Aydın', 'zeynep@example.com', 'Ankara', '2023-06-01'); -- henüz siparişi yok

-- Kategoriler
INSERT INTO Kategori (ad) VALUES ('Elektronik'), ('Giyim'), ('Ev & Yaşam');

-- Satıcılar
INSERT INTO Satici (ad, adres) VALUES
('TeknoSatıcı', 'İstanbul'),
('ModaMerkezi', 'Ankara');

-- Ürünler
INSERT INTO Urun (ad, fiyat, stok, kategori_id, satici_id) VALUES
('Telefon', 15000, 50, 1, 1),
('Laptop', 25000, 30, 1, 1),
('T-Shirt', 200, 100, 2, 2),
('Koltuk', 5000, 10, 3, 2);

-- Siparişler
INSERT INTO Siparis (musteri_id, tarih, toplam_tutar, odeme_turu) VALUES
(1, '2023-04-10', 15200, 'Kredi Kartı'),
(2, '2023-05-01', 25000, 'Kapıda Ödeme'),
(3, '2023-05-15', 200, 'Havale');

-- Sipariş Detay
INSERT INTO Siparis_Detay (siparis_id, urun_id, adet, fiyat) VALUES
(1, 1, 1, 15000),
(1, 3, 1, 200),
(2, 2, 1, 25000),
(3, 3, 1, 200);

-- ========================================
-- 3. VERİ GÜNCELLEME VE SİLME
-- ========================================

-- Stok güncelleme: satılan adetleri stoktan düş
UPDATE Urun u
JOIN (
    SELECT urun_id, SUM(adet) AS satilan
    FROM Siparis_Detay
    GROUP BY urun_id
) sd ON u.id = sd.urun_id
SET u.stok = u.stok - sd.satilan
WHERE u.id > 0;

-- Yeni sipariş: sipariş, detay ve stok birlikte işlenir.
-- Adımlardan biri hata verirse ROLLBACK ile hepsi geri alınabilir.
START TRANSACTION;

INSERT INTO Siparis (musteri_id, tarih, toplam_tutar, odeme_turu)
VALUES (1, '2023-06-10', 400, 'Kredi Kartı');

INSERT INTO Siparis_Detay (siparis_id, urun_id, adet, fiyat)
VALUES (LAST_INSERT_ID(), 3, 2, 200);

UPDATE Urun
SET stok = stok - 2
WHERE id = 3 AND stok >= 2;

COMMIT;

-- Müşteri bilgisi güncelleme
UPDATE Musteri
SET sehir = 'Bursa'
WHERE email = 'mehmet@example.com';

-- DELETE: yanlış eklenen bir kategoriyi silme
INSERT INTO Kategori (ad) VALUES ('Deneme Kategorisi');
DELETE FROM Kategori WHERE id = LAST_INSERT_ID();

-- TRUNCATE: geçici bir tablonun tamamını boşaltma
-- (Yabancı anahtarla başvurulan tablolarda TRUNCATE çalışmaz.)
CREATE TABLE Gecici_Stok AS SELECT id, ad, stok FROM Urun;
TRUNCATE TABLE Gecici_Stok;
DROP TABLE Gecici_Stok;

-- ========================================
-- 4. RAPORLAMA SORGULARI
-- ========================================

-- En çok sipariş veren 5 müşteri
SELECT m.ad, m.soyad, COUNT(s.id) AS siparis_sayisi
FROM Musteri m
JOIN Siparis s ON m.id = s.musteri_id
GROUP BY m.id
ORDER BY siparis_sayisi DESC
LIMIT 5;

-- En çok satılan ürünler
SELECT u.ad, SUM(sd.adet) AS toplam_satis
FROM Urun u
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY u.id
ORDER BY toplam_satis DESC;

-- En yüksek cirosu olan satıcılar
SELECT s.ad, SUM(sd.adet * sd.fiyat) AS ciro
FROM Satici s
JOIN Urun u ON s.id = u.satici_id
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY s.id
ORDER BY ciro DESC;

-- Şehirlere göre müşteri sayısı
SELECT sehir, COUNT(*) AS musteri_sayisi
FROM Musteri
GROUP BY sehir;

-- Kategori bazlı toplam satışlar
SELECT k.ad, SUM(sd.adet * sd.fiyat) AS toplam_satis
FROM Kategori k
JOIN Urun u ON k.id = u.kategori_id
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY k.id;

-- Aylara göre sipariş sayısı
SELECT YEAR(tarih) AS yil, MONTH(tarih) AS ay, COUNT(*) AS siparis_sayisi
FROM Siparis
GROUP BY YEAR(tarih), MONTH(tarih)
ORDER BY yil, ay;

-- Birden fazla sipariş veren müşteriler (HAVING)
SELECT m.ad, m.soyad, COUNT(s.id) AS siparis_sayisi, SUM(s.toplam_tutar) AS toplam_harcama
FROM Musteri m
JOIN Siparis s ON m.id = s.musteri_id
GROUP BY m.id
HAVING COUNT(s.id) > 1;

-- ========================================
-- 5. JOIN SORGULARI
-- ========================================

-- Siparişlerde müşteri, ürün ve satıcı bilgisi
SELECT s.id AS siparis_no, s.tarih,
       CONCAT(m.ad, ' ', m.soyad) AS musteri,
       u.ad AS urun, sd.adet, sd.fiyat,
       sa.ad AS satici
FROM Siparis s
JOIN Musteri m ON s.musteri_id = m.id
JOIN Siparis_Detay sd ON s.id = sd.siparis_id
JOIN Urun u ON sd.urun_id = u.id
JOIN Satici sa ON u.satici_id = sa.id
ORDER BY s.id, sd.id;

-- Hiç satılmamış ürünler
SELECT u.ad, u.stok
FROM Urun u
LEFT JOIN Siparis_Detay sd ON u.id = sd.urun_id
WHERE sd.id IS NULL;

-- Hiç sipariş vermemiş müşteriler
SELECT m.ad, m.soyad, m.email
FROM Musteri m
LEFT JOIN Siparis s ON m.id = s.musteri_id
WHERE s.id IS NULL;

-- ========================================
-- 6. İLERİ SEVİYE SORGULAR
-- ========================================

-- En çok kazanç sağlayan ilk 3 kategori
SELECT k.ad, SUM(sd.adet * sd.fiyat) AS toplam_kazanc
FROM Kategori k
JOIN Urun u ON k.id = u.kategori_id
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY k.id
ORDER BY toplam_kazanc DESC
LIMIT 3;

-- Ortalama sipariş tutarını geçen siparişler
SELECT id, tarih, toplam_tutar
FROM Siparis
WHERE toplam_tutar > (SELECT AVG(toplam_tutar) FROM Siparis);

-- En az bir kez elektronik ürün satın alan müşteriler
SELECT DISTINCT m.ad, m.soyad
FROM Musteri m
JOIN Siparis s ON m.id = s.musteri_id
JOIN Siparis_Detay sd ON s.id = sd.siparis_id
JOIN Urun u ON sd.urun_id = u.id
JOIN Kategori k ON u.kategori_id = k.id
WHERE k.ad = 'Elektronik';

-- Kontrol: siparişin toplam tutarı detaylarıyla uyuşmuyorsa listeler (sonuç boş olmalı)
SELECT s.id, s.toplam_tutar, SUM(sd.adet * sd.fiyat) AS detay_toplami
FROM Siparis s
JOIN Siparis_Detay sd ON s.id = sd.siparis_id
GROUP BY s.id
HAVING s.toplam_tutar <> SUM(sd.adet * sd.fiyat);
