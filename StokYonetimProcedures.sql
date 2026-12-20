
USE StokYonetim;
GO
 
create or alter procedure sp_StokGirisi
@depoID int,
@urunID int,
@miktar int,
@tedarikciID int = null,
@aciklama varchar(250) = null
as
begin
set nocount on;
set xact_abort on;
 
if @miktar <= 0
    throw 50001, 'Miktar sifirdan buyuk olmali.', 1;
if not exists (select 1 from depolar where depoID = @depoID)
    throw 50002, 'Depo bulunamadi.', 1;
if not exists (select 1 from urunler where urunID = @urunID)
    throw 50003, 'Urun bulunamadi.', 1;
 
begin transaction;
 
if exists (select 1 from stoklar where depoID = @depoID and urunID = @urunID)
    update stoklar set miktar = miktar + @miktar
    where depoID = @depoID and urunID = @urunID;
else
    insert into stoklar (depoID, urunID, miktar)
    values (@depoID, @urunID, @miktar);
 
insert into stokHareketleri (depoID, urunID, hareketTipi, miktar, tedarikciID, aciklama)
values (@depoID, @urunID, 'Giris', @miktar, @tedarikciID, @aciklama);
 
commit transaction;
end
GO
 
create or alter procedure sp_SiparisOlustur
@musteriID int,
@siparisID int output
as
begin
set nocount on;
 
if not exists (select 1 from musteriler where musteriID = @musteriID)
    throw 50004, 'Musteri bulunamadi.', 1;
 
insert into siparisler (musteriID) values (@musteriID);
set @siparisID = scope_identity();
end
GO
 
create or alter procedure sp_SiparisKalemEkle
@siparisID int,
@urunID int,
@depoID int,
@miktar int,
@iskontoOrani decimal(5,2) = 0
as
begin
set nocount on;
set xact_abort on;
 
declare @mevcut int;
declare @fiyat decimal(10,2);
declare @kdv decimal(5,2);
 
if @miktar <= 0
    throw 50005, 'Miktar sifirdan buyuk olmali.', 1;
if not exists (select 1 from siparisler where siparisID = @siparisID)
    throw 50006, 'Siparis bulunamadi.', 1;
 
select @fiyat = satisFiyati, @kdv = kdvOrani
from urunler where urunID = @urunID;
if @fiyat is null
    throw 50007, 'Urun bulunamadi.', 1;
 
select @mevcut = miktar from stoklar where depoID = @depoID and urunID = @urunID;
if @mevcut is null or @mevcut < @miktar
    throw 50008, 'Depoda yeterli stok yok.', 1;
 
begin transaction;
 
insert into siparisDetay (siparisID, urunID, depoID, miktar, birimFiyat, kdvOrani, iskontoOrani)
values (@siparisID, @urunID, @depoID, @miktar, @fiyat, @kdv, @iskontoOrani);
 
update stoklar set miktar = miktar - @miktar
where depoID = @depoID and urunID = @urunID;
 
insert into stokHareketleri (depoID, urunID, hareketTipi, miktar, siparisID, aciklama)
values (@depoID, @urunID, 'Cikis', @miktar, @siparisID, 'Siparis satisi');
 
commit transaction;
end
GO
 
create or alter procedure sp_TransferTamamla
@transferID int
as
begin
set nocount on;
set xact_abort on;
 
declare @kaynak int;
declare @hedef int;
declare @durum varchar(20);
 
select @kaynak = kaynakDepoID, @hedef = hedefDepoID, @durum = durum
from transferEmirleri where transferID = @transferID;
 
if @durum is null
    throw 50009, 'Transfer bulunamadi.', 1;
if @durum not in ('Onaylandi', 'Yolda')
    throw 50010, 'Sadece Onaylandi veya Yolda durumundaki transfer tamamlanabilir.', 1;
 
if exists (
    select 1
    from transferDetay td
    left join stoklar s on s.depoID = @kaynak and s.urunID = td.urunID
    where td.transferID = @transferID
      and (s.miktar is null or s.miktar < td.miktar)
)
    throw 50011, 'Kaynak depoda yeterli stok yok.', 1;
 
begin transaction;
 
update s set s.miktar = s.miktar - td.miktar
from stoklar s
join transferDetay td on td.urunID = s.urunID
where s.depoID = @kaynak and td.transferID = @transferID;
 
insert into stoklar (depoID, urunID, miktar)
select @hedef, td.urunID, 0
from transferDetay td
where td.transferID = @transferID
  and not exists (select 1 from stoklar s where s.depoID = @hedef and s.urunID = td.urunID);
 
update s set s.miktar = s.miktar + td.miktar
from stoklar s
join transferDetay td on td.urunID = s.urunID
where s.depoID = @hedef and td.transferID = @transferID;
 
insert into stokHareketleri (depoID, urunID, hareketTipi, miktar, transferID, aciklama)
select @kaynak, urunID, 'TransferCikis', miktar, @transferID, 'Depolar arasi transfer'
from transferDetay where transferID = @transferID;
 
insert into stokHareketleri (depoID, urunID, hareketTipi, miktar, transferID, aciklama)
select @hedef, urunID, 'TransferGiris', miktar, @transferID, 'Depolar arasi transfer'
from transferDetay where transferID = @transferID;
 
update transferEmirleri set durum = 'Tamamlandi' where transferID = @transferID;
 
commit transaction;
end
GO
 
