TRUNCATE drzava, zanr, naslov, naslov_zanr, sezona, epizoda, osoba, uloga,
         plan_pretplate, korisnik, pretplata, narudzba, stavka_narudzbe,
         recenzija, djelatnik, premium_znacka
RESTART IDENTITY CASCADE;


INSERT INTO drzava (naziv) VALUES
('Hrvatska'), ('SAD'), ('Ujedinjeno Kraljevstvo'), ('Njemačka'), ('Francuska'),
('Italija'), ('Španjolska'), ('Južna Koreja'), ('Japan'), ('Kanada'),
('Australija'), ('Švedska'), ('Danska'), ('Srbija'), ('Slovenija'),
('Indija'), ('Meksiko'), ('Brazil');

INSERT INTO zanr (naziv) VALUES
('akcija'), ('drama'), ('komedija'), ('sci-fi'), ('horor'), ('dokumentarac'),
('triler'), ('animirani'), ('romantika'), ('fantastika'), ('kriminalistički'), ('avantura');

INSERT INTO plan_pretplate (naziv, cijena, max_ekrana, kvaliteta, opis) VALUES
('Student',        5.99, 1, 'HD',  'Za studente, jedan ekran u HD kvaliteti'),
('Basic',          7.99, 1, 'SD',  'Jedan ekran, SD kvaliteta, s reklamama'),
('Standard',      11.99, 2, 'HD',  'Dva ekrana, HD, bez reklama'),
('Standard Plus', 13.99, 3, 'HD',  'Tri ekrana, HD, preuzimanje sadržaja'),
('Premium',       15.99, 4, 'UHD', 'Četiri ekrana, UHD, bez reklama'),
('Premium Family',19.99, 6, 'UHD', 'Šest ekrana, UHD, dječji profili'),
('Premium Plus',  22.99, 6, 'UHD', 'UHD, prostorni zvuk, rani pristup'),
('Ultra 4K',      27.99, 8, 'UHD', 'Sve uključeno, osam ekrana');


INSERT INTO naslov (naziv, tip, godina_izlaska, drzava_id, dobna_oznaka, status, ima_najavu)
SELECT
    (ARRAY['Tamna','Zadnja','Izgubljena','Tiha','Crvena','Hladna','Skrivena','Vječna','Divlja','Ponoćna'])[1 + floor(random() * 10)::int]
    || ' ' ||
    (ARRAY['ulica','obala','tajna','zvijezda','rijeka','kuća','granica','oluja','istina','igra'])[1 + floor(random() * 10)::int]
    || ' ' || g,
    CASE WHEN g % 2 = 0 THEN 'serija' ELSE 'film' END::tip_naslova,
    2000 + g % 27,                     
    1 + g % 18,                       
    (ARRAY['U','12','15','18'])[1 + floor(random() * 4)::int]::dobna_oznaka,
    (ARRAY['dostupan','dostupan','dostupan','najavljen','skinut'])[1 + floor(random() * 5)::int]::status_naslova,
    random() < 0.6                    
FROM generate_series(1, 1000) AS g;

INSERT INTO naslov_zanr (naslov_id, zanr_id)
SELECT id, 1 + id % 12 FROM naslov
UNION
SELECT id, 1 + (id * 5) % 12 FROM naslov;

INSERT INTO naslov_zanr (naslov_id, zanr_id)
SELECT n.id, (SELECT id FROM zanr WHERE naziv = 'horor')
FROM naslov n
WHERE n.godina_izlaska = 2025
ORDER BY n.id
LIMIT 10
ON CONFLICT DO NOTHING;



INSERT INTO sezona (naslov_id, broj_sezone, godina_izlaska)
SELECT n.id, s, LEAST(n.godina_izlaska + s - 1, 2026)
FROM naslov n
CROSS JOIN LATERAL generate_series(1, 1 + (n.id / 2) % 4) AS s  
WHERE n.tip = 'serija';

INSERT INTO epizoda (sezona_id, naziv, redni_broj, trajanje_min)
SELECT s.id, 'Epizoda ' || e, e, 20 + floor(random() * 55)::int  
FROM sezona s
CROSS JOIN LATERAL generate_series(1, 6 + s.id % 5) AS e;         


INSERT INTO osoba (ime, prezime, drzava_id, datum_rodjenja, aktivna)
SELECT
    (ARRAY['Ivan','Marko','Luka','Ana','Petra','Ivana','Josip','Marija','Nikola','Lucija',
           'Tomislav','Maja','Ante','Katarina','Mateo','Sara','Filip','Ema','David','Lana'])[1 + floor(random() * 20)::int],
    (ARRAY['Horvat','Kovačević','Babić','Marić','Jurić','Novak','Knežević','Vuković','Marković','Petrović',
           'Matić','Tomić','Pavlović','Božić','Grgić','Perić','Radić','Šarić','Lovrić','Barišić'])[1 + floor(random() * 20)::int],
    1 + floor(random() * 18)::int,
    DATE '1940-01-01' + floor(random() * 24000)::int,   
    random() < 0.8
FROM generate_series(1, 1000);


INSERT INTO uloga (naslov_id, osoba_id, sezona_id, ime_lika, tip_uloge)
SELECT
    n.id,
    1 + floor(random() * 1000)::int,
    (SELECT s.id FROM sezona s WHERE s.naslov_id = n.id AND s.broj_sezone = 1),
    (ARRAY['Detektiv Marko','Doktorica Ana','Kapetan Luka','Profesor','Kraljica',
           'Agent X','Novinarka','Pilot','Odvjetnik','Voditelj emisije'])[1 + floor(random() * 10)::int],
    (ARRAY['glavna','sporedna','sporedna','gost'])[1 + floor(random() * 4)::int]::tip_uloge
FROM naslov n
CROSS JOIN generate_series(1, 3) AS r
ON CONFLICT DO NOTHING;


WITH x AS (
    SELECT
        g,
        (ARRAY['Ivan','Marko','Luka','Ana','Petra','Ivana','Josip','Marija','Nikola','Lucija',
               'Tomislav','Maja','Ante','Katarina','Mateo','Sara','Filip','Ema','David','Lana'])[1 + floor(random() * 20)::int] AS ime,
        (ARRAY['Horvat','Kovačević','Babić','Marić','Jurić','Novak','Knežević','Vuković','Marković','Petrović',
               'Matić','Tomić','Pavlović','Božić','Grgić','Perić','Radić','Šarić','Lovrić','Barišić'])[1 + floor(random() * 20)::int] AS prezime,
        DATE '1960-01-01' + floor(random() * 17000)::int AS datum_rodjenja,
        (ARRAY['Split','Split','Split','Zagreb','Rijeka','Osijek','Zadar','Pula','Dubrovnik','Šibenik'])[1 + floor(random() * 10)::int] AS grad,
        (ARRAY['gmail.com','gmail.com','yahoo.com','hotmail.com','outlook.com'])[1 + floor(random() * 5)::int] AS domena,
        CASE WHEN random() < 0.8 THEN 1 ELSE 1 + floor(random() * 18)::int END AS drzava_id
    FROM generate_series(1, 1000) AS g
)
INSERT INTO korisnik (ime, prezime, datum_rodjenja, grad, email, drzava_id)
SELECT
    ime, prezime, datum_rodjenja, grad,
    translate(lower(ime || '.' || prezime), 'čćžšđ', 'cczsd') || g || '@' || domena,
    drzava_id
FROM x;


INSERT INTO pretplata (korisnik_id, plan_id, datum_pocetka, datum_zavrsetka, status, ukupan_iznos)
SELECT
    k.id,
    p.id,
    CURRENT_DATE - 100 + (n - 1) * 30,
    CURRENT_DATE - 100 + n * 30,
    CASE
        WHEN CURRENT_DATE - 100 + n * 30 <= CURRENT_DATE THEN 'istekla'
        WHEN random() < 0.1 THEN 'otkazana'
        ELSE 'aktivna'
    END::status_pretplate,
    p.cijena
FROM korisnik k
CROSS JOIN generate_series(1, 4) AS n
JOIN plan_pretplate p ON p.id = 1 + (k.id + n) % 8;



INSERT INTO narudzba (korisnik_id, vrijeme_kupnje, ukupan_iznos)
SELECT 1 + floor(random() * 1000)::int,
       NOW() - random() * INTERVAL '365 days',
       0                                 
FROM generate_series(1, 1000);

INSERT INTO stavka_narudzbe (narudzba_id, naslov_id, nacin, cijena, kolicina)
SELECT
    n.id,
    1 + floor(random() * 1000)::int,
    CASE WHEN (n.id + s) % 2 = 0 THEN 'kupnja' ELSE 'najam' END::nacin_kupnje,
    CASE WHEN (n.id + s) % 2 = 0 THEN 9.99 ELSE 3.99 END,
    1
FROM narudzba n
CROSS JOIN generate_series(1, 2) AS s;

UPDATE narudzba
SET ukupan_iznos = (
    SELECT SUM(st.cijena * st.kolicina)
    FROM stavka_narudzbe st
    WHERE st.narudzba_id = narudzba.id
);



INSERT INTO recenzija (korisnik_id, naslov_id, ocjena, komentar, datum)
SELECT
    k.id,
    1 + (k.id * 7 + s * 13) % 1000,
    1 + floor(random() * 10)::int,
    (ARRAY['Odlično!','Može proći.','Preporučujem.','Dosadno.','Vrhunska gluma.',
           'Predugo traje.','Gledao bih opet.','Prosječno.'])[1 + floor(random() * 8)::int],
    CURRENT_DATE - floor(random() * 365)::int
FROM korisnik k
CROSS JOIN generate_series(1, 2) AS s;


WITH x AS (
    SELECT
        g,
        (ARRAY['Ivan','Marko','Luka','Ana','Petra','Ivana','Josip','Marija','Nikola','Lucija',
               'Tomislav','Maja','Ante','Katarina','Mateo','Sara','Filip','Ema','David','Lana'])[1 + floor(random() * 20)::int] AS ime,
        (ARRAY['Horvat','Kovačević','Babić','Marić','Jurić','Novak','Knežević','Vuković','Marković','Petrović',
               'Matić','Tomić','Pavlović','Božić','Grgić','Perić','Radić','Šarić','Lovrić','Barišić'])[1 + floor(random() * 20)::int] AS prezime
    FROM generate_series(1, 1000) AS g
)
INSERT INTO djelatnik (ime, prezime, datum_rodjenja, uloga, kontakt, ima_nda)
SELECT
    ime, prezime,
    DATE '1960-01-01' + floor(random() * 16000)::int,   
    (ARRAY['urednik','moderator','podrska','administrator'])[1 + g % 4]::uloga_djelatnika,
    translate(lower(ime || '.' || prezime), 'čćžšđ', 'cczsd') || g || '@streamingdb.hr',
    random() < 0.6
FROM x;


INSERT INTO premium_znacka (korisnik_id, datum_aktivacije, status)
SELECT
    g,
    CURRENT_DATE - floor(random() * 700)::int,
    CASE WHEN random() < 0.7 THEN 'aktivan' ELSE 'istekao' END::status_znacke
FROM generate_series(1, 1000) AS g;



SELECT 'drzava' AS tablica, COUNT(*) AS broj FROM drzava
UNION ALL SELECT 'zanr',            COUNT(*) FROM zanr
UNION ALL SELECT 'plan_pretplate',  COUNT(*) FROM plan_pretplate
UNION ALL SELECT 'naslov',          COUNT(*) FROM naslov
UNION ALL SELECT 'naslov_zanr',     COUNT(*) FROM naslov_zanr
UNION ALL SELECT 'sezona',          COUNT(*) FROM sezona
UNION ALL SELECT 'epizoda',         COUNT(*) FROM epizoda
UNION ALL SELECT 'osoba',           COUNT(*) FROM osoba
UNION ALL SELECT 'uloga',           COUNT(*) FROM uloga
UNION ALL SELECT 'korisnik',        COUNT(*) FROM korisnik
UNION ALL SELECT 'pretplata',       COUNT(*) FROM pretplata
UNION ALL SELECT 'narudzba',        COUNT(*) FROM narudzba
UNION ALL SELECT 'stavka_narudzbe', COUNT(*) FROM stavka_narudzbe
UNION ALL SELECT 'recenzija',       COUNT(*) FROM recenzija
UNION ALL SELECT 'djelatnik',       COUNT(*) FROM djelatnik
UNION ALL SELECT 'premium_znacka',  COUNT(*) FROM premium_znacka;