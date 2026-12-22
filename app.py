import pyodbc
from flask import Flask, render_template, request, redirect, flash
from database import baglan, oku, yaz, hata_mesaji

app = Flask(__name__)
app.secret_key = "stok-yonetim-gelistirme"


def secimler():
    return dict(
        depolar=oku("select depoID, depoAdi from depolar where aktif = 1 order by depoAdi"),
        urunler=oku("select urunID, urunAdi from urunler order by urunAdi"),
        tedarikciler=oku("select tedarikciID, firmaAdi from tedarikciler order by firmaAdi"),
        musteriler=oku("select musteriID, adSoyadUnvan from musteriler order by adSoyadUnvan"),
    )


@app.route("/")
def index():
    ozet = oku("""
        select (select count(*) from depolar where aktif = 1) as depo,
               (select count(*) from urunler) as urun,
               (select count(*) from vw_KritikStoklar) as kritik,
               (select count(*) from siparisler where durum <> 'Iptal') as siparis
    """)[0]
    kritikler = oku("select * from vw_KritikStoklar order by depoAdi, urunAdi")
    return render_template("index.html", ozet=ozet, kritikler=kritikler)


@app.route("/stoklar")
def stoklar():
    liste = oku("select * from vw_DepoStokDurumu order by depoAdi, urunAdi")
    return render_template("stoklar.html", liste=liste)


@app.route("/stok_giris", methods=["GET", "POST"])
def stok_giris():
    if request.method == "POST":
        f = request.form
        try:
            yaz("exec sp_StokGirisi ?, ?, ?, ?, ?", (
                int(f["depoID"]), int(f["urunID"]), int(f["miktar"]),
                int(f["tedarikciID"]) if f["tedarikciID"] else None,
                f["aciklama"] or None))
            flash("Stok girişi kaydedildi.", "ok")
        except (pyodbc.Error, ValueError) as e:
            flash("Stok girişi kaydedilemedi: " + hata_mesaji(e), "hata")
        return redirect("/stok_giris")
    return render_template("stok_giris.html", **secimler())


@app.route("/siparisler", methods=["GET", "POST"])
def siparisler():
    if request.method == "POST":
        f = request.form
        try:
            with baglan() as con:
                cur = con.cursor()
                cur.execute("SET NOCOUNT ON; DECLARE @id INT; EXEC sp_SiparisOlustur ?, @id OUTPUT; SELECT @id;",
                            (int(f["musteriID"]),))
                siparis_id = cur.fetchone()[0]
                cur.execute("EXEC sp_SiparisKalemEkle ?, ?, ?, ?, ?", (
                    siparis_id, int(f["urunID"]), int(f["depoID"]),
                    int(f["miktar"]), float(f["iskonto"] or 0)))
                con.commit()
            flash("Sipariş oluşturuldu, stok düşüldü.", "ok")
        except (pyodbc.Error, ValueError) as e:
            flash("Sipariş oluşturulamadı: " + hata_mesaji(e), "hata")
        return redirect("/siparisler")
    liste = oku("select * from vw_SiparisOzeti order by siparisID desc")
    return render_template("siparisler.html", liste=liste, **secimler())


@app.post("/siparis_iptal/<int:siparis_id>")
def siparis_iptal(siparis_id):
    yaz("update siparisler set durum = 'Iptal' where siparisID = ?", (siparis_id,))
    flash("Sipariş iptal edildi, ürünler depoya geri eklendi.", "ok")
    return redirect("/siparisler")


@app.route("/transferler", methods=["GET", "POST"])
def transferler():
    if request.method == "POST":
        f = request.form
        try:
            yaz("""SET NOCOUNT ON;
                   INSERT INTO transferEmirleri (kaynakDepoID, hedefDepoID, durum) VALUES (?, ?, 'Beklemede');
                   DECLARE @id INT = SCOPE_IDENTITY();
                   INSERT INTO transferDetay (transferID, urunID, miktar) VALUES (@id, ?, ?);""",
                (int(f["kaynakDepoID"]), int(f["hedefDepoID"]), int(f["urunID"]), int(f["miktar"])))
            flash("Transfer emri oluşturuldu.", "ok")
        except (pyodbc.Error, ValueError) as e:
            flash("Transfer oluşturulamadı: " + hata_mesaji(e), "hata")
        return redirect("/transferler")
    liste = oku("""
        select t.transferID, k.depoAdi as kaynak, h.depoAdi as hedef, t.durum, t.talepTarihi,
               (select string_agg(u.urunAdi + ' x' + cast(td.miktar as varchar(10)), ', ')
                from transferDetay td join urunler u on u.urunID = td.urunID
                where td.transferID = t.transferID) as urunler
        from transferEmirleri t
        join depolar k on k.depoID = t.kaynakDepoID
        join depolar h on h.depoID = t.hedefDepoID
        order by t.transferID desc
    """)
    return render_template("transferler.html", liste=liste, **secimler())


@app.post("/transfer_onayla/<int:transfer_id>")
def transfer_onayla(transfer_id):
    yaz("update transferEmirleri set durum = 'Onaylandi' where transferID = ? and durum = 'Beklemede'", (transfer_id,))
    flash("Transfer onaylandı.", "ok")
    return redirect("/transferler")


@app.post("/transfer_tamamla/<int:transfer_id>")
def transfer_tamamla(transfer_id):
    try:
        yaz("exec sp_TransferTamamla ?", (transfer_id,))
        flash("Transfer tamamlandı, stoklar güncellendi.", "ok")
    except pyodbc.Error as e:
        flash("Transfer tamamlanamadı: " + hata_mesaji(e), "hata")
    return redirect("/transferler")


if __name__ == "__main__":
    app.run(debug=True)
# Flask application entry point
