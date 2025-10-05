-- ========================================
-- 1. VERİ TABANI TASARIMI
-- ========================================

CREATE DATABASE OnlineAlisveris;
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
('Mehmet', 'Kara', 'mehmet@example.com', 'İzmir', '2023-02-15');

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
-- 3. RAPORLAMA SORGULARI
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
SELECT MONTH(tarih) AS ay, COUNT(*) AS siparis_sayisi
FROM Siparis
GROUP BY MONTH(tarih);
