

USE StokYonetim;
GO
INSERT INTO depolar
(depoAdi, depoTipi, sehir, adres, telefon, sorumlu)
VALUES
('Kayseri Merkez Depo', 'Merkez', 'Kayseri', NULL, NULL, NULL),
('Istanbul Dagitim Deposu', 'Sube', 'Istanbul', NULL, NULL, NULL),
('Ankara Sube Deposu', 'Sube', 'Ankara', NULL, NULL, NULL);


INSERT INTO kategoriler (kategoriAdi, aciklama)
VALUES
('Elektronik', 'Elektronik urunler'),
('Bilgisayar', 'Bilgisayar sistemleri'),
('Ofis Ekipmanlari', 'Ofis ve is yeri ekipmanlari'),
('Cevre Birimleri', 'Bilgisayar cevre birimleri');

INSERT INTO kategoriler
(kategoriAdi, ustKategoriID, aciklama)
VALUES
('Dizustu Bilgisayar', 2, 'Laptop urunleri'),
('Monitor', 1, 'Bilgisayar monitorleri'),
('Mouse', 4, 'Bilgisayar fareleri'),
('Klavye', 4, 'Bilgisayar klavyeleri');


INSERT INTO tedarikciler
(firmaAdi, vergiNo, yetkili, telefon, email, adres)
VALUES
(
 'Penta Teknoloji Urunleri Dagitim Ticaret A.S.',
 '6180271330',
 NULL,
 '08502770277',
 NULL,
 'Organize Sanayi Bolgesi 4. Cadde No:1 Umraniye Istanbul'
),
(
 'Arena Bilgisayar Sanayi ve Ticaret A.S.',
 '0740006752',
 NULL,
 '02123646464',
 'ir@arena.com.tr',
 'Gursel Mah. Imrahor Cad. Premier Kampus Kagithane Istanbul'
);


-- 5. MUSTERILER
-- Anonimtest musterileri

INSERT INTO musteriler
(musteriTipi, adSoyadUnvan, telefon, email, adres)
VALUES
('Bireysel', 'Bireysel Musteri 001', NULL, NULL, 'Kayseri'),
('Bireysel', 'Bireysel Musteri 002', NULL, NULL, 'Ankara'),
('Bayi', 'ABC Teknoloji Bayi', NULL, NULL, 'Istanbul'),
('Bayi', 'Anadolu Bilgisayar Bayi', NULL, NULL, 'Kayseri'),
('Bireysel', 'Bireysel Musteri 003', NULL, NULL, 'Istanbul');


--  URUNLER
-- Marka, model ve barkodlar gercek urunlerden alindi.
-- Alis ve satis fiyatlari ornek proje fiyatlari.

INSERT INTO urunler
(kategoriID, urunAdi, barkod, birim, alisFiyati, satisFiyati, kdvOrani)
VALUES
(5, 'Lenovo IdeaPad 3 15IAU7', '198154103491', 'Adet', 24000, 28500, 20),
(7, 'Logitech M185 Wireless Mouse', '5099206027275', 'Adet', 450, 650, 20),
(6, 'AOC 24G2SP/BK Monitor', '4038986140539', 'Adet', 5500, 7000, 20),
(8, 'Logitech K120 Keyboard', '5099206020689', 'Adet', 350, 500, 20);


-- URUN TEDARIKCI ILISKILERI
-- Tedarik iliskilerini proje senaryosuna gore tanimladim.

INSERT INTO urunTedarikci (urunID, tedarikciID)
VALUES
(1, 1),
(1, 2),
(2, 1),
(3, 2),
(4, 1);


INSERT INTO siparisler
(musteriID, siparisTarihi, durum)
VALUES
(1, '2026-12-10', 'Teslim Edildi'),
(3, '2026-12-12', 'Sevk Edildi'),
(2, '2026-12-13', 'Beklemede'),
(4, '2026-12-14', 'Hazirlaniyor');

INSERT INTO siparisDetay
(siparisID, urunID, depoID, miktar, birimFiyat, kdvOrani, iskontoOrani)
VALUES
(1, 1, 1, 1, 28500, 20, 0),
(1, 2, 1, 2, 650, 20, 5),
(2, 3, 2, 1, 7000, 20, 0),
(2, 4, 2, 2, 500, 20, 10),
(3, 2, 1, 5, 650, 20, 0),
(4, 1, 3, 2, 28500, 20, 0);


INSERT INTO transferEmirleri
(kaynakDepoID, hedefDepoID, durum, talepTarihi, aciklama)
VALUES
(1, 3, 'Tamamlandi', '2026-12-13', 'Kayseri deposundan Ankara deposuna klavye transferi');


INSERT INTO transferDetay
(transferID, urunID, miktar)
VALUES
(1, 4, 3);

-- Transfer ve sevkiyatlar sonrasi kalan miktarlar

INSERT INTO stoklar
(depoID, urunID, miktar, kritikSeviye)
VALUES
(1, 1, 11, 3),
(1, 2, 48, 10),
(1, 3, 8, 2),
(1, 4, 27, 5),

(2, 1, 6, 3),
(2, 2, 25, 10),
(2, 3, 9, 2),
(2, 4, 13, 5),

(3, 1, 4, 3),
(3, 2, 20, 10),
(3, 3, 5, 2),
(3, 4, 13, 5);

-- Ilk stok girisleri
INSERT INTO stokHareketleri
(depoID, urunID, hareketTipi, miktar, hareketTarihi, tedarikciID, aciklama)
VALUES
(1, 1, 'Giris', 12, '2026-12-01', 1, 'Ilk stok girisi'),
(1, 2, 'Giris', 50, '2026-12-01', 1, 'Ilk stok girisi'),
(1, 3, 'Giris', 8, '2026-12-01', 2, 'Ilk stok girisi'),
(1, 4, 'Giris', 30, '2026-12-01', 1, 'Ilk stok girisi'),

(2, 1, 'Giris', 6, '2026-12-02', 1, 'Ilk stok girisi'),
(2, 2, 'Giris', 25, '2026-12-02', 1, 'Ilk stok girisi'),
(2, 3, 'Giris', 10, '2026-12-02', 2, 'Ilk stok girisi'),
(2, 4, 'Giris', 15, '2026-12-02', 1, 'Ilk stok girisi'),

(3, 1, 'Giris', 4, '2026-12-03', 1, 'Ilk stok girisi'),
(3, 2, 'Giris', 20, '2026-12-03', 1, 'Ilk stok girisi'),
(3, 3, 'Giris', 5, '2026-12-03', 2, 'Ilk stok girisi'),
(3, 4, 'Giris', 10, '2026-12-03', 1, 'Ilk stok girisi');


-- Teslim edilen ve sevk edilen siparislerin stok cikislari
INSERT INTO stokHareketleri
(depoID, urunID, hareketTipi, miktar, hareketTarihi, siparisID, aciklama)
VALUES
(1, 1, 'Cikis', 1, '2026-12-10', 1, 'Musteri siparisi'),
(1, 2, 'Cikis', 2, '2026-12-10', 1, 'Musteri siparisi'),
(2, 3, 'Cikis', 1, '2026-12-12', 2, 'Bayi siparisi'),
(2, 4, 'Cikis', 2, '2026-12-12', 2, 'Bayi siparisi');


-- Depolar arasi transfer hareketleri
INSERT INTO stokHareketleri
(depoID, urunID, hareketTipi, miktar, hareketTarihi, transferID, aciklama)
VALUES
(1, 4, 'TransferCikis', 3, '2026-12-13', 1, 'Ankara deposuna gonderildi'),
(3, 4, 'TransferGiris', 3, '2026-12-13', 1, 'Kayseri deposundan teslim alindi');



