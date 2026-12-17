USE StokYonetim;
GO

create or alter view vw_DepoStokDurumu as
select d.depoID, d.depoAdi, u.urunID, u.urunAdi, s.miktar, s.kritikSeviye,
case when s.miktar <= s.kritikSeviye then 'Kritik' else 'Normal' end as durum
from stoklar s
join depolar d on d.depoID = s.depoID
join urunler u on u.urunID = s.urunID;
GO

create or alter view vw_KritikStoklar as
select depoAdi, urunAdi, miktar, kritikSeviye
from vw_DepoStokDurumu
where durum = 'Kritik';
GO

create or alter view vw_SiparisOzeti as
select s.siparisID, m.adSoyadUnvan as musteri, s.siparisTarihi, s.durum,
isnull(sum(sd.miktar * sd.birimFiyat * (1 - sd.iskontoOrani / 100.0) * (1 + sd.kdvOrani / 100.0)), 0) as toplamTutar
from siparisler s
join musteriler m on m.musteriID = s.musteriID
left join siparisDetay sd on sd.siparisID = s.siparisID
group by s.siparisID, m.adSoyadUnvan, s.siparisTarihi, s.durum;
GO