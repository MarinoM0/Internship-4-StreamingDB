-- 1. Svi naslovi zanra "horor" koji su izasli 2025. godine
SELECT n.naziv, n.tip, n.godina_izlaska
FROM naslov n
JOIN naslov_zanr nz ON nz.naslov_id = n.id
JOIN zanr z         ON z.id = nz.zanr_id
WHERE z.naziv = 'horor'
  AND n.godina_izlaska = 2025;

-- 2. Sve uloge (osoba, naslov, ime lika) za naslove tipa "film"
SELECT o.ime, o.prezime, n.naziv AS naslov, u.ime_lika, u.tip_uloge
FROM uloga u
JOIN osoba o  ON o.id = u.osoba_id
JOIN naslov n ON n.id = u.naslov_id
WHERE n.tip = 'film';

-- 3. Svi naslovi koji su izasli tijekom 2025. godine
SELECT naziv, tip, godina_izlaska
FROM naslov
WHERE godina_izlaska = 2025;

-- 4. Svi naslovi s dobnom oznakom "18"
SELECT naziv, tip, dobna_oznaka
FROM naslov
WHERE dobna_oznaka = '18';

-- 5. Sve epizode koje traju vise od 60 minuta
SELECT n.naziv AS serija, s.broj_sezone, e.redni_broj, e.naziv AS epizoda, e.trajanje_min
FROM epizoda e
JOIN sezona s ON s.id = e.sezona_id
JOIN naslov n ON n.id = s.naslov_id
WHERE e.trajanje_min > 60;

-- 6. Svi naslovi koji imaju najavu (trailer)
SELECT naziv, tip, godina_izlaska
FROM naslov
WHERE ima_najavu = TRUE;

-- 7. Sve osobe rodene prije 1985. godine
SELECT ime, prezime, datum_rodjenja
FROM osoba
WHERE datum_rodjenja < '1985-01-01';

-- 8. Sve osobe koje su trenutno aktivne
SELECT ime, prezime, aktivna
FROM osoba
WHERE aktivna = TRUE;

-- 9. Svi korisnici koji zive u Splitu
SELECT ime, prezime, grad, email
FROM korisnik
WHERE grad = 'Split';

-- 10. Svi korisnici ciji email zavrsava s "@gmail.com"
SELECT ime, prezime, email
FROM korisnik
WHERE email LIKE '%@gmail.com';

-- 11. Svi korisnici mladi od 25 godina
SELECT ime, prezime, datum_rodjenja,
       EXTRACT(YEAR FROM age(datum_rodjenja)) AS godine
FROM korisnik
WHERE datum_rodjenja > CURRENT_DATE - INTERVAL '25 years';

-- 12. Svi planovi pretplate skuplji od 12 EUR
SELECT naziv, cijena, max_ekrana, kvaliteta
FROM plan_pretplate
WHERE cijena > 12;

-- 13. Sve pretplate tipa "Premium"
SELECT k.ime, k.prezime, pp.naziv AS plan, p.datum_pocetka, p.datum_zavrsetka, p.status
FROM pretplata p
JOIN korisnik k        ON k.id = p.korisnik_id
JOIN plan_pretplate pp ON pp.id = p.plan_id
WHERE pp.naziv = 'Premium';

-- 14. Sve pretplate koje su trenutno aktivne
SELECT k.ime, k.prezime, pp.naziv AS plan, p.datum_pocetka, p.datum_zavrsetka
FROM pretplata p
JOIN korisnik k        ON k.id = p.korisnik_id
JOIN plan_pretplate pp ON pp.id = p.plan_id
WHERE p.status = 'aktivna'
  AND CURRENT_DATE >= p.datum_pocetka
  AND CURRENT_DATE <  p.datum_zavrsetka;

-- 15. Svi djelatnici koji imaju NDA obuku
SELECT ime, prezime, uloga, kontakt
FROM djelatnik
WHERE ima_nda = TRUE;

-- 16. Svi naslovi iz odredene zemlje (Hrvatska), poredano po nazivu
SELECT n.naziv, n.tip, n.godina_izlaska, d.naziv AS drzava
FROM naslov n
JOIN drzava d ON d.id = n.drzava_id
WHERE d.naziv = 'Hrvatska'
ORDER BY n.naziv;

-- 17. Naziv naslova i broj epizoda za svaki naslov
SELECT n.naziv, COUNT(e.id) AS broj_epizoda
FROM naslov n
LEFT JOIN sezona s  ON s.naslov_id = n.id
LEFT JOIN epizoda e ON e.sezona_id = s.id
WHERE n.tip = 'serija'
GROUP BY n.id, n.naziv
ORDER BY broj_epizoda DESC;