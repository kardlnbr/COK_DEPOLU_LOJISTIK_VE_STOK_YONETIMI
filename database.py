import pyodbc

BAGLANTI = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=StokYonetim;"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)


def baglan():
    return pyodbc.connect(BAGLANTI)


def oku(sorgu, parametre=()):
    with baglan() as con:
        cur = con.cursor()
        cur.execute(sorgu, parametre)
        kolonlar = [k[0] for k in cur.description]
        return [dict(zip(kolonlar, satir)) for satir in cur.fetchall()]


def yaz(sorgu, parametre=()):
    with baglan() as con:
        cur = con.cursor()
        cur.execute(sorgu, parametre)
        con.commit()


def hata_mesaji(e):
    metin = str(e.args[-1]) if e.args else str(e)
    return metin.split("]")[-1].split("(")[0].strip()
# Database connection helpers
