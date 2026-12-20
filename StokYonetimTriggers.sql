USE StokYonetim;
GO

create or alter trigger trg_StokHareketiDegistirilemez
on stokHareketleri
after update, delete
as
begin
set nocount on;
rollback transaction;
throw 50020, 'Stok hareketleri degistirilemez veya silinemez.', 1;
end
GO

create or alter trigger trg_DepoSilmeKorumasi
on depolar
instead of delete
as
begin
set nocount on;
update depolar set aktif = 0
where depoID in (select depoID from deleted);
end
GO

create or alter trigger trg_SiparisIptalStokIade
on siparisler
after update
as
begin
set nocount on;

if not exists (
    select 1
    from inserted i
    join deleted d on d.siparisID = i.siparisID
    where i.durum = 'Iptal' and d.durum <> 'Iptal'
)
    return;

update s set s.miktar = s.miktar + x.toplam
from stoklar s
join (
    select sd.depoID, sd.urunID, sum(sd.miktar) as toplam
    from siparisDetay sd
    join inserted i on i.siparisID = sd.siparisID
    join deleted d on d.siparisID = i.siparisID
    where i.durum = 'Iptal' and d.durum <> 'Iptal'
    group by sd.depoID, sd.urunID
) x on x.depoID = s.depoID and x.urunID = s.urunID;

insert into stokHareketleri (depoID, urunID, hareketTipi, miktar, siparisID, aciklama)
select sd.depoID, sd.urunID, 'Giris', sd.miktar, sd.siparisID, 'Siparis iptali'
from siparisDetay sd
join inserted i on i.siparisID = sd.siparisID
join deleted d on d.siparisID = i.siparisID
where i.durum = 'Iptal' and d.durum <> 'Iptal';
end
GO

create or alter trigger trg_KritikStokUyari
on stoklar
after update
as
begin
set nocount on;

if exists (
    select 1
    from inserted i
    join deleted d on d.stokID = i.stokID
    where i.miktar <= i.kritikSeviye and d.miktar > d.kritikSeviye
)
    print 'UYARI: Bir urunun stogu kritik seviyeye dustu.';
end
GO
