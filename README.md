# Internship-4-StreamingDB

Baza podataka za streaming platformu, napravljena u PostgreSQL-u kao zadatak za DUMP internship.

U bazi su naslovi (filmovi i serije), sezone i epizode, glumci i njihove uloge, korisnici, pretplate, narudžbe, recenzije, djelatnici i premium značke.

## Datoteke

- `01_schema.sql` - tablice i ograničenja
- `02_seed.sql` - testni podaci
- `03_queries.sql` - upiti iz zadatka

## Pokretanje

Potreban je PostgreSQL 15 ili noviji.

### Preko pgAdmina

1. Spoji se na server i napravi novu bazu: desni klik na Databases -> Create -> Database, ime npr. `streaming_db`
2. Označi novu bazu i otvori Tools -> Query Tool (u naslovu kartice mora pisati ime te baze)
3. Otvori `01_schema.sql` i pokreni ga s F5, tako se kreiraju tablice
4. Otvori `02_seed.sql` i pokreni ga s F5, tako se baza puni podacima. Na kraju se ispiše broj redaka po tablici
5. Otvori `03_queries.sql`, označi jedan upit i pokreni ga s F5. Kad se pokrene cijela datoteka, pgAdmin prikaže samo rezultat zadnjeg upita, zato ih je bolje pokretati jedan po jedan

### Preko terminala (psql)

    psql -U postgres -c "CREATE DATABASE streaming_db;"
    psql -U postgres -d streaming_db -f 01_schema.sql
    psql -U postgres -d streaming_db -f 02_seed.sql
    psql -U postgres -d streaming_db -f 03_queries.sql

### Napomene

- Datoteke treba pokretati tim redom: prvo schema, pa seed, pa upiti
- Schema na početku briše i ponovno stvara `public` shemu, pa je pokreni na praznoj bazi
- Seed se može pokretati više puta, jer prvo isprazni sve tablice
- Ako ponovno pokreneš schemu, obrišu se i podaci, pa treba ponovno pokrenuti i seed
