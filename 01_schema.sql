DROP SCHEMA public CASCADE;
CREATE SCHEMA public;

CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TYPE tip_naslova      AS ENUM ('serija', 'film');
CREATE TYPE dobna_oznaka     AS ENUM ('U', '12', '15', '18');
CREATE TYPE status_naslova   AS ENUM ('najavljen', 'dostupan', 'skinut');
CREATE TYPE tip_uloge        AS ENUM ('glavna', 'sporedna', 'gost', 'voditelj');
CREATE TYPE kvaliteta        AS ENUM ('SD', 'HD', 'UHD');
CREATE TYPE status_pretplate AS ENUM ('aktivna', 'otkazana', 'istekla');
CREATE TYPE nacin_kupnje     AS ENUM ('najam', 'kupnja');
CREATE TYPE uloga_djelatnika AS ENUM ('urednik', 'moderator', 'podrska', 'administrator');
CREATE TYPE status_znacke    AS ENUM ('aktivan', 'istekao');

CREATE TABLE drzava (
    id    SERIAL PRIMARY KEY,
    naziv VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE zanr (
    id    SERIAL PRIMARY KEY,
    naziv VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE naslov (
    id             SERIAL PRIMARY KEY,
    naziv          VARCHAR(200)   NOT NULL,
    tip            tip_naslova    NOT NULL,
    godina_izlaska INT            NOT NULL CHECK (godina_izlaska BETWEEN 1888 AND 2100),
    drzava_id      INT            NOT NULL REFERENCES drzava(id),
    dobna_oznaka   dobna_oznaka   NOT NULL,
    status         status_naslova NOT NULL DEFAULT 'najavljen',
    ima_najavu     BOOLEAN        NOT NULL DEFAULT FALSE,
    UNIQUE (id, tip) 
);

CREATE TABLE naslov_zanr (
    naslov_id INT REFERENCES naslov(id) ON DELETE CASCADE,
    zanr_id   INT REFERENCES zanr(id),
    PRIMARY KEY (naslov_id, zanr_id)
);

CREATE TABLE sezona (
    id             SERIAL PRIMARY KEY,
    naslov_id      INT         NOT NULL,
    tip_naslova    tip_naslova NOT NULL DEFAULT 'serija' CHECK (tip_naslova = 'serija'),
    broj_sezone    INT         NOT NULL CHECK (broj_sezone > 0),
    godina_izlaska INT         NOT NULL,
    FOREIGN KEY (naslov_id, tip_naslova) REFERENCES naslov(id, tip) ON DELETE CASCADE,
    UNIQUE (naslov_id, broj_sezone)
);

CREATE TABLE epizoda (
    id           SERIAL PRIMARY KEY,
    sezona_id    INT          NOT NULL REFERENCES sezona(id) ON DELETE CASCADE,
    naziv        VARCHAR(200) NOT NULL,
    redni_broj   INT          NOT NULL CHECK (redni_broj > 0),
    trajanje_min INT          NOT NULL CHECK (trajanje_min > 0),
    UNIQUE (sezona_id, redni_broj)  
);


CREATE TABLE osoba (
    id             SERIAL PRIMARY KEY,
    ime            VARCHAR(50) NOT NULL,
    prezime        VARCHAR(50) NOT NULL,
    drzava_id      INT         NOT NULL REFERENCES drzava(id),
    datum_rodjenja DATE        NOT NULL CHECK (datum_rodjenja <= CURRENT_DATE),
    aktivna        BOOLEAN     NOT NULL DEFAULT TRUE
);

CREATE TABLE uloga (
    id        SERIAL PRIMARY KEY,
    naslov_id INT          NOT NULL REFERENCES naslov(id) ON DELETE CASCADE,
    osoba_id  INT          NOT NULL REFERENCES osoba(id),
    sezona_id INT          REFERENCES sezona(id),  
    ime_lika  VARCHAR(100) NOT NULL,
    tip_uloge tip_uloge    NOT NULL,
    UNIQUE NULLS NOT DISTINCT (naslov_id, osoba_id, sezona_id, ime_lika, tip_uloge)
);

CREATE TABLE plan_pretplate (
    id         SERIAL PRIMARY KEY,
    naziv      VARCHAR(50)  NOT NULL UNIQUE,
    cijena     NUMERIC(8,2) NOT NULL CHECK (cijena >= 0),
    max_ekrana INT          NOT NULL CHECK (max_ekrana > 0),
    kvaliteta  kvaliteta    NOT NULL,
    opis       TEXT
);

CREATE TABLE korisnik (
    id                 SERIAL PRIMARY KEY,
    ime                VARCHAR(50)  NOT NULL,
    prezime            VARCHAR(50)  NOT NULL,
    datum_rodjenja     DATE         NOT NULL,
    grad               VARCHAR(100) NOT NULL,
    email              VARCHAR(255) NOT NULL UNIQUE CHECK (email LIKE '%_@_%._%'),
    drzava_id          INT          NOT NULL REFERENCES drzava(id),
    datum_registracije DATE         NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT korisnik_min_16 CHECK (datum_rodjenja <= datum_registracije - INTERVAL '16 years')
);

CREATE TABLE pretplata (
    id              SERIAL PRIMARY KEY,
    korisnik_id     INT              NOT NULL REFERENCES korisnik(id),
    plan_id         INT              NOT NULL REFERENCES plan_pretplate(id),
    datum_pocetka   DATE             NOT NULL,
    datum_zavrsetka DATE             NOT NULL,
    status          status_pretplate NOT NULL,
    ukupan_iznos    NUMERIC(10,2)    NOT NULL CHECK (ukupan_iznos >= 0),
    CHECK (datum_zavrsetka > datum_pocetka),
    CONSTRAINT bez_preklapanja EXCLUDE USING gist (
        korisnik_id WITH =,
        daterange(datum_pocetka, datum_zavrsetka, '[)') WITH &&
    )
);

CREATE TABLE narudzba (
    id             SERIAL PRIMARY KEY,
    korisnik_id    INT           NOT NULL REFERENCES korisnik(id),
    vrijeme_kupnje TIMESTAMP     NOT NULL DEFAULT NOW(),
    ukupan_iznos   NUMERIC(10,2) NOT NULL CHECK (ukupan_iznos >= 0)
);

CREATE TABLE stavka_narudzbe (
    id          SERIAL PRIMARY KEY,
    narudzba_id INT          NOT NULL REFERENCES narudzba(id) ON DELETE CASCADE,
    naslov_id   INT          NOT NULL REFERENCES naslov(id),
    nacin       nacin_kupnje NOT NULL,
    cijena      NUMERIC(8,2) NOT NULL CHECK (cijena >= 0),
    kolicina    INT          NOT NULL DEFAULT 1 CHECK (kolicina > 0)
);


CREATE TABLE recenzija (
    id          SERIAL PRIMARY KEY,
    korisnik_id INT      NOT NULL REFERENCES korisnik(id),
    naslov_id   INT      NOT NULL REFERENCES naslov(id) ON DELETE CASCADE,
    ocjena      SMALLINT NOT NULL CHECK (ocjena BETWEEN 1 AND 10),
    komentar    TEXT,
    datum       DATE     NOT NULL DEFAULT CURRENT_DATE,
    UNIQUE (korisnik_id, naslov_id) 
);


CREATE TABLE djelatnik (
    id               SERIAL PRIMARY KEY,
    ime              VARCHAR(50)      NOT NULL,
    prezime          VARCHAR(50)      NOT NULL,
    datum_rodjenja   DATE             NOT NULL,
    uloga            uloga_djelatnika NOT NULL,
    kontakt          VARCHAR(255)     NOT NULL,
    ima_nda          BOOLEAN          NOT NULL DEFAULT FALSE,
    datum_zaposlenja DATE             NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT moderator_min_18 CHECK (
        uloga <> 'moderator'
        OR datum_rodjenja <= datum_zaposlenja - INTERVAL '18 years'
    )
);


CREATE TABLE premium_znacka (
    id               SERIAL PRIMARY KEY,
    oznaka           UUID          NOT NULL UNIQUE DEFAULT gen_random_uuid(),
    korisnik_id      INT           NOT NULL REFERENCES korisnik(id),
    datum_aktivacije DATE          NOT NULL,
    status           status_znacke NOT NULL DEFAULT 'aktivan'
);

