CREATE TABLE Asiakkaat (
    asiakasID INTEGER CHECK (asiakasID > 0) PRIMARY KEY,  /* Koska oltava positiivista */
    postiNro TEXT CHECK (postiNro LIKE '%%%%%'),  /* koska Suomessa postinumerot muotoa ----- esim. 00440 */
    asiakasNimi TEXT NOT NULL,  /* tekstimuoto, koska nimi */
    email TEXT CHECK (email LIKE '%@%'), /* Tässä tuo chekki, koska sähköpostiosoitteessa aina @-merkki */
    osoite TEXT NOT NULL, /* osoite voi olla melkein mitä vaan niin ei chekkejä ja teksti muotoa */
    asiakasPuhNro INTEGER); /* Tässä voi nyt syöttää ilman plussaa 358... jne, ja myös esim. 044... eli suuntanumeroalku ilman plussaa */


CREATE TABLE Tilaukset (
    tilausNro INTEGER CHECK (tilausNro > 0) PRIMARY KEY, /* Koska oltava positiivista */
    lupa TEXT CHECK (lupa IN('1', '0')), /* Eli 1, mikäli on lupa ja 0, mikäli ei ole lupaa (ja tämä koskee kaikkia tuotteita tilauksessa) ja tästä chekki */
    tila TEXT DEFAULT '0', /* Eli nyt on oletusarvona 0, koska se tarkoittaa, että tilausta ei ole vielä toimitettu */
    asiakasID INTEGER REFERENCES Asiakkaat(asiakasID), 
    myymäläID INTEGER REFERENCES Myymälät(myymäläID),
    kerääjäID INTEGER REFERENCES Kerääjät(kerääjäID),
    keräysväliID INTEGER REFERENCES Keräysaikavälit(keräysväliID)); /* Näissä kaikissa katsotaan siis, että nämä löytyy jo muualta ennen kuin voidaan luoda uutta riviä */

CREATE TABLE sisältää (
    tuoteNro INTEGER, /* ei tarvitse chekkejä kun pitää olla luotu jo muualle... */
    tilausNro INTEGER, /* ... */
    määrä INTEGER CHECK (määrä >= 0 OR määrä IS NULL), /* Näin, koska chekataan, että joko määrä tai grammat on syötetty ja sen pitää olla positiivista */
    grammat INTEGER CHECK (grammat >= 0 OR grammat IS NULL), /* Tämä, koska teimme harkitun päätöksen, että ei kukaan tilaa vaikka lohta esim. 365.5 grammaa vaan 365 grammaa. */
    kerätty TEXT DEFAULT ’0’, /* Tässä oletusarvona 0 eli, että tuotetta ei ole kerätty. Sitten kun on kerätty niin updatetaan se ykköseksi*/
    PRIMARY KEY (tuoteNro, tilausNro), 
    FOREIGN KEY (tuoteNro) REFERENCES Tuotteet(tuoteNro),
    FOREIGN KEY (tilausNro) REFERENCES Tilaukset(tilausNro)); /* Katsotaan, että nämä kaikki on jo luotu muualle */
    

CREATE TABLE korvaa (
    korvaavaNro INTEGER CHECK (korvaavaNro > 0), /* Koska on oltava positiivista... */
    korvattavaNro INTEGER CHECK (korvattavaNro > 0), /* Koska on oltava positiivista */
    PRIMARY KEY (korvaavaNro, korvattavaNro));

CREATE TABLE KorvausInfo (
    tapahtumaID INTEGER PRIMARY KEY CHECK (tapahtumaID > 0), /* Koska on oltava positiivista */
    korvaavatuoteNro INTEGER, /* ei tarvitse chekkejä näihin, koska se kyseinen on jo oltava luotuna... */
    korvattavatuoteNro INTEGER, /* ... */
    tilausNro INTEGER REFERENCES Tilaukset(tilausNro),
    FOREIGN KEY (korvaavatuoteNro, korvattavatuoteNro) REFERENCES korvaa(korvaavaNro,korvattavaNro)); /* Tämä näin, koska nuo kaksi toimivat parina, eli korvaa taulussa toinen korvaa toisen */

CREATE TABLE Tuotteet (
    tuoteNro INTEGER CHECK (tuoteNro > 0), /* Koska oltava positiivista */
    tuoteNimi TEXT, /* Koska se voi olla mitä vain */
    koko TEXT CHECK ( koko LIKE '%%%x%%%'), /* tämä on siis esim. '003x012' ja kyseessä millimetrit, voi kirjoittaa myös isomman/ tai pienemmän */
    säilytys TEXT CHECK (säilytys IN('jääkaappi' , 'pakaste', 'huone')), /* voi olla vain tietty eli 'jääkaappi', 'pakaste' tai 'huone' */
    ravintoID INTEGER,
    tyyppiID INTEGER,
    PRIMARY KEY (tuoteNro),    
    FOREIGN KEY (ravintoID) REFERENCES Ravintosisällöt(ravintoID)
    FOREIGN KEY (tyyppiID) REFERENCES ErikoisruokavalioTyyppi(tyyppiID));    

CREATE TABLE Ravintosisällöt (
    ravintoID INTEGER CHECK (ravintoID > 0) PRIMARY KEY, /* Oltava positiivista */
    energia INTEGER CHECK (energia >= 0 AND energia <= 100),
    rasva INTEGER CHECK (rasva >= 0 AND rasva <= 100),
    proteiini INTEGER CHECK (proteiini >= 0 AND proteiini <= 100),
    hiilihydraatti INTEGER CHECK (hiilihydraatti >= 0 AND hiilihydraatti <= 100));   /* Katsotaan, että positiivinen ja pienempää kuin 100, koska ravintosisältö on per 100g... */
    

CREATE TABLE koostuu (
    tuoteNro INTEGER, /* ei tarvitse chekkiä, kun viitataan jo, että oltava muissa */
    raakaaineID INTEGER, /* ... */
    prosenttiOsuus INTEGER CHECK (prosenttiOsuus >= 0 OR prosenttiOsuus <= 100),
    PRIMARY KEY (tuoteNro, raakaaineID),
    FOREIGN KEY (tuoteNro) REFERENCES Tuotteet(tuoteNro),
    FOREIGN KEY (raakaaineID) REFERENCES Raakaaineet(raakaaineID));
    
CREATE TABLE ErikoisruokavalioTyyppi(
    tyyppiID TEXT CHECK (tyyppiID IN ('L', 'V', 'G', 'Ei')),    /*EI tarkoittaa, että ei ole erikoisruokavaliotyyppiä*/
    PRIMARY KEY (tyyppiID)
);

CREATE TABLE Raakaaineet (    /* Luotiin tämä luokka, koska muuten ei pystyisi katsomaan eheysehtoa, että onko tämä raaka-aine olemassa jo ja voidaanko sitä käyttää */
    raakaaineID INTEGER CHECK (raakaaineID > 0) PRIMARY KEY); /* Koska oltava positiivista */

    
CREATE TABLE Hinnat (
    tuoteNro INTEGER, /* Ei tarvitse chekkiä, koska pitää olla luotuna jo muualla */
    alkamisAika TEXT CHECK(alkamisAika LIKE '%-%-%'), /* Eli aika on muotoa esim. 12-05-2023 */  
    lopetusAika TEXT CHECK(lopetusAika LIKE '%-%-%' ), /*sama*/
    hinta REAL CHECK (hinta >= 0.0),
    PRIMARY KEY (tuoteNro, alkamisAika, lopetusAika)
    FOREIGN KEY (tuoteNro) REFERENCES Tuotteet(tuoteNro));
    

    
CREATE TABLE valikoima (
    tuoteNro INTEGER, /* Ei tarvitse chekkiä, koska on jo oltava luotu muualla */
    myymäläID INTEGER,
    PRIMARY KEY (tuoteNro, myymäläID),
    FOREIGN KEY (tuoteNro) REFERENCES Tuotteet(tuoteNro),
    FOREIGN KEY (myymäläID) REFERENCES Myymälät(myymäläID));
    
CREATE TABLE Myymälät (
    myymäläID INTEGER CHECK (myymäläID > 0) PRIMARY KEY); /* Koska oltava suurempaa kuin nolla */
    

CREATE TABLE Kerääjät ( 
    kerääjäID INTEGER CHECK(kerääjäID > 0), 
    kerääjäNimi TEXT NOT NULL, /*kyllä jokaisella varmaan nimi on*/ 
    kerääjäPuhelinNro INTEGER, 
    tilausLkm INTEGER CHECK(tilausLkm > 0), /*jos kerää vähemmän kuin nolla tai nolla tilausta tunnissa niin ei ole järkeä*/ 
    myymäläID INTEGER, 
    PRIMARY KEY (kerääjäID), 
    FOREIGN KEY (myymäläID) REFERENCES Myymälät(myymäläID)); 
 
CREATE TABLE Pakkaukset ( 
    pakkausID INTEGER CHECK(pakkausID > 0), 
    säilytyslämpötila TEXT CHECK (säilytyslämpötila IN('jääkaappi' , 'pakaste', 'huone')), /*voidaan säilyttää kolmessa eri tyypissä*/ 
    tuoteLkm INTEGER CHECK(tuotelkm >= 0), /*voi olla myös nolla tuotetta*/ 
    toimitusID INTEGER, 
    PRIMARY KEY (pakkausID), 
    FOREIGN KEY (toimitusID) REFERENCES Toimitusreitit(toimitusID)); 
 
CREATE TABLE kasaa (  
    kerääjäID INTEGER,  
    pakkausID INTEGER,  
    PRIMARY KEY (kerääjäID, pakkausID),  
    FOREIGN KEY (kerääjäID) REFERENCES Kerääjät(kerääjäID),  
    FOREIGN KEY (pakkausID) REFERENCES Pakkaukset(pakkausID));  
     
CREATE TABLE Keräysaikavälit (  
    keräysväliID INTEGER CHECK(keräysväliID > 0),  
    päivämäärä TEXT CHECK(date(päivämäärä) IS NOT NULL), /*checkataan pvmäärä on annettu oikein eli muodossa YYYY-MM-DD*/ 
    alkamisAika TEXT CHECK(strftime('%H:%M', alkamisAika) IS NOT NULL), /*chekataan aika on oikeassa muodossa HH:MM ja että annetaan aika*/ 
    kesto INTEGER CHECK(kesto >= 0), /*annetaan minuutteina*/ 
    myymäläID INTEGER,  
    PRIMARY KEY (keräysväliID), 
    FOREIGN KEY (myymäläID) REFERENCES Myymälät(myymäläID));  
 
CREATE TABLE töissä (  
    kerääjäID INTEGER,  
    keräysväliID INTEGER,  
    PRIMARY KEY (kerääjäID, keräysväliID),  
    FOREIGN KEY (kerääjäID) REFERENCES Kerääjät(kerääjäID),  
    FOREIGN KEY (keräysväliID) REFERENCES Keräysaikavälit(keräysväliID));  
 
CREATE TABLE Toimitusreitit (  
    toimitusID INTEGER CHECK(toimitusID > 0),  
    maxTilausLkm INTEGER CHECK(maxTilausLkm > 0),  
    kuljetusväliID INTEGER,  
    myymäläID INTEGER,  
    PRIMARY KEY (toimitusID), 
    FOREIGN KEY (kuljetusväliID) REFERENCES Kuljetusaikavälit(kuljetusväliID), 
    FOREIGN KEY (myymäläID) REFERENCES Myymälät(myymäläID));
    
 
 
CREATE TABLE Postialueet(  
    postiNro TEXT CHECK (postiNro LIKE '_____') NOT NULL, /*ei ole sama postinro kuin asiakkaan tämä on kaupan toimitusalueiden ja  
    koska Suomessa postinumerot muotoa ----- esim. 00440*/ 
    postialue TEXT NOT NULL,  
    toimitusID INTEGER,  
    PRIMARY KEY (postiNro), 
    FOREIGN KEY (toimitusID) REFERENCES Toimitusreitit(toimitusID)); 
    
CREATE TABLE Aikataulutiedot (  
    toimitusID INTEGER, /* Koska on löydyttävä muualta ei tarvitse chekkiä */
    aloitusAika TEXT CHECK(strftime('%H:%M', aloitusAika) IS NOT NULL), /*H on 0-24 välillä ja M on 0-59 välillä */  
    lopetusAika TEXT CHECK(strftime('%H:%M', lopetusAika) IS NOT NULL), /*sama*/  
    viikonPv TEXT NOT NULL CHECK(viikonPv IN('maanantai','tiistai','keskiviikko','torstai','perjantai','launtai','sunnuntai')),  
    PRIMARY KEY (toimitusID, aloitusAika, lopetusAika, viikonPv), 
    FOREIGN KEY (toimitusID) REFERENCES Toimitusreitit(toimitusID));  
     
CREATE TABLE Kuljetusaikavälit(  
    kuljetusväliID INTEGER CHECK(kuljetusväliID > 0),  
    päivämäärä TEXT CHECK(date(päivämäärä) IS NOT NULL), /*1900-03-31*/  
    alkamisAika TEXT CHECK(strftime('%H:%M', alkamisAika) IS NOT NULL), /*17:00*/  
    kesto INTEGER CHECK(kesto >= 0), /*annetaan minuutteina ja jolloin aika ei kestä alle 0.*/  
    PRIMARY KEY (kuljetusväliID));  
 
CREATE TABLE kapasiteetti(  
    tilausNro INTEGER,  /* ei tarvitse chekkiä, koska ne pitää löytyä muualta */
    kuljetusväliID INTEGER,  /* ... */ 
    PRIMARY KEY (tilausNro, kuljetusväliID), 
    FOREIGN KEY (kuljetusväliID) REFERENCES Kuljetusaikavälit(kuljetusväliID), 
    FOREIGN KEY (tilausNro) REFERENCES Tilaukset(tilausNro) 
);











/* Kannattavat hakemistot */















CREATE INDEX kerääjä ON Kerääjät(kerääjäID); /* Tämän hakemiston avulla löydetään huomattavasti nopeammin tietyn kerääjän
 tieto jos on vaikka 10 vuoden ajalta eri kerääjien tietoja tallennettuna */
CREATE INDEX asiakas ON Asiakkaat(asiakasID); /* Tämän hakemiston aulla saadaan nopeasti asiakkaan tiedot, koska
 niitä on vain yksi. */
CREATE INDEX myymälänKerääjät ON Kerääjät(myymäläID); /* Tämän avulla saadaan nopeasti tietyn myymälän kerääjät haettua
 (olettaen, että myymälässä on keskimäärin kerääjiä noin kolme ja he ovat pitkäaikaisia) */
CREATE INDEX tiettyTilaus ON Tilaukset(tilausNro); /* Tämän avulla saadaan mahdollisesti jopa miljoonista tilauksista se yksi tietty nopeasti */
CREATE INDEX toimitustieto ON Toimitusreitit(toimitusID); /* Tämän avulla löydetään helposti tietty toimitusreitin tiedot */
CREATE INDEX kerääjätTöissä ON töissä(keräysväliID); /* Tämän avulla saadaan nopeasti selville, ketkä kerääjät ovat olleet töissä tietyllä keräysaikavälillä */
CREATE INDEX tuote ON Tuotteet(tuoteNro); /* Saadaan nopeasti tietty tuote napatua */
CREATE INDEX ravintosisältö ON Ravintosisällöt(ravintoID); /* Saadaan nopeasti tietty ravintosisältö otettua. Knnattava, koska näitä
 on käytännössä yhtä paljon kuin tuotteita ainakin melkein */ 
CREATE INDEX löytyyTilauksesta ON sisältää(tilausNro, tuoteNro); /* Voidaan nopeuttaa etsintää liittyen tietyn tilauksen tiettyyn tuotteeseen. On
Järkevä, koska tiettyjä tilausNumero ja Tuotenumero pareja on vain 1 */
CREATE INDEX tuotteenHinnat ON Hinnat(tuoteNro); /* Tämän avulla saadaan nopeasti tieto tuotteen kaikista hinnoista, mitä sillä on ajalla ollut.
 Olettaen, että hinta ei ole vaihtunut yli kymmentä kertaa... Silloin ei enää olisi kannattava. */
CREATE INDEX korvaustuotteet ON Korvausinfo(korvattavatuoteNro); /* Saadaan nopeasti selville tietyn tuotteen mahdolliset korvaajat hyödyntämällä hakemistoa. */
CREATE INDEX tiettykeraysvali ON Keräysaikavälit(keräysväliID); /* Saadaan nopeasti tietty keräysväli */










/* Kannattavat näkymät */













CREATE VIEW AsiakkaanTilaukset AS
SELECT Tilaukset.tilausNro, Asiakkaat.asiakasNimi
FROM Tilaukset JOIN Asiakkaat ON Tilaukset.asiakasID = Asiakkaat.asiakasID;

CREATE VIEW AsiakkaanTilauksetJaTuotteet AS 
SELECT Tilaukset.tilausNro, Asiakkaat.asiakasNimi, Tuotteet.tuoteNimi
FROM Tilaukset JOIN Asiakkaat ON Tilaukset.asiakasID = Asiakkaat.asiakasID
JOIN sisältää ON Tilaukset.tilausNro = sisältää.tilausNro JOIN Tuotteet ON sisältää.tuoteNro = Tuotteet.tuoteNro;














/* Tietokantaan rivien lisääminen */



















INSERT INTO Asiakkaat (asiakasID, postiNro, asiakasNimi, email, osoite, asiakasPuhNro)   /* Luodaan Kolme esimerkki asiakasta */
VALUES (1, '00100', 'Matti Mokkonen', 'matti@testi.com', 'Kruunuhaankatu 1', 044012344), 
(2, '00200', 'Maija Porkkana', 'maija@testi.com', 'Testikatu 2', 987654321), 
(3, '00300', 'Teppo Härmälä', 'teppo@testi.com', 'Koekuja 3', 456123789); 

INSERT INTO Asiakkaat (asiakasID, postiNro, asiakasNimi, email, osoite, asiakasPuhNro)  /* Kokeillaan ajaa virheellinen sijoitus asiakasID negatiivista */
 VALUES (-1, '00100', 'Jyrki Meikäläinen', 'jyrki@testi.com', 'Esimerkkikatu 1', 04578900);
 




INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID) /* Tulee virhe, koska puuttuu foreign key:t */
VALUES  (1, '1', '0', 1, 1, 1, 1), 
(2, '1', '0', 2, 2, 2, 2), 
(3, '1', '0', 3, 3, 3, 3);


/* Luodaan Foreign key:t */


INSERT INTO Myymälät (myymäläID) 
VALUES  (1), (2), (3); 

INSERT INTO Keräysaikavälit (keräysväliID, päivämäärä, alkamisAika, kesto, myymäläID)
VALUES  (1, '2024-05-07', '08:00', 120, 1), 
        (2, '2024-05-07', '10:00', 120, 2), 
        (3, '2024-05-07', '12:00', 120, 3); 
 
INSERT INTO Kerääjät (kerääjäID, kerääjäNimi, kerääjäPuhelinNro, tilausLkm, myymäläID)
VALUES  (1, 'Kerääjä 1', 111222333, 5, 1), 
(2, 'Kerääjä 2', 444555666, 10, 2), 
(3, 'Kerääjä 3', 777888999, 15, 3); 

INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID)
VALUES  (1, '1', '0', 1, 1, 1, 1), 
(2, '1', '0', 2, 2, 2, 2), 
(3, '1', '0', 3, 3, 3, 3); 

INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID) /* Nyt tässä kokeillaan laittaa 2 lupa paikalle, kun siinä saisi olla vain 0 tai 1 */
VALUES  (1, '2', '0', 1, 1, 1, 1); 


INSERT INTO ErikoisruokavalioTyyppi (tyyppiID)
VALUES ('L'), ('V'), ('G'), ('Ei');

INSERT INTO Ravintosisällöt (ravintoID, energia, rasva, proteiini, hiilihydraatti)  /* Luodaan rivejä ravintosisältöihin tuotteille */
VALUES  (1, 30, 10, 20, 30), 
        (2, 25, 20, 30, 40),
        (3, 2, 30, 40, 50);

INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID) /* Luodaan tuotteita */
VALUES  (1, 'Tuote 1', '100x100', 'jääkaappi', 1, 'Ei'), 
        (2, 'Tuote 2', '200x200', 'pakaste', 2, 'L'), 
        (3, 'Tuote 3', '300x300', 'huone', 3, 'V'); 
        
INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID) /* Luodaan väärä säilytys */
VALUES  (5, 'Tuote 1', '1100', 'jääkaappi', 1, 'G');


INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID) /* Luodaan väärä säilytys */
VALUES  (5, 'Tuote 1', '1x100', 'jää', 1, 'G');

INSERT INTO korvaa (korvaavaNro, korvattavaNro) /* asetetaan tuotteelle 2 tuote 1 korvaavaksi */
VALUES (1,2);

INSERT INTO KorvausInfo (tapahtumaID, korvaavatuoteNro, korvattavatuoteNro, tilausNro) /* asetetaan tuotteelle 2 tuote 1 korvaavaksi tuotteeksi tuohon tiettyyn tilaukseen */
VALUES (1, 1, 2, 1);

INSERT INTO KorvausInfo (tapahtumaID, korvaavatuoteNro, korvattavatuoteNro, tilausNro) /* kokeillaan luoda KorvausInfo tuotteista, joita ei ole kirjattu korvaa korvattaviksi */
VALUES (2, 3, 4, 1);

INSERT INTO sisältää (tuoteNro, tilausNro, määrä, kerätty) /* Luodaan sisältää kohtaan ilman grammoja ja määrällä ja toimiii */
VALUES (1, 1, 13, 1);

/* luodaan tähän väliin lisää tuotteisiin ja tilauksiin rivejä */

INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID)  
VALUES  (6, 'Tuote 1', '1x100', 'jääkaappi', 1, 'Ei');

INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID) 
VALUES  (6, '1', '0', 2, 1, 1, 1); 

SELECT tila
FROM Tilaukset
WHERE tilausNro = 6;

INSERT INTO Töissä (kerääjäID, keräysväliID) /* Luodaan töissä rivejä ja toimii */ 
VALUES (1, 1), (2, 2), (3, 3); 

INSERT INTO sisältää (tuoteNro, tilausNro, grammat, kerätty) /* Luodaan sisältää kohtaan ilman määrää ja grammoilla ja toimii */
VALUES (6, 6, 35, 0);


INSERT INTO Ravintosisällöt (ravintoID, energia, rasva, proteiini, hiilihydraatti)  /* Luodaan yli 100 menevä rasva */
VALUES  (4, 300, 10, 20, 30);  

INSERT INTO Raakaaineet (raakaaineID)  /* luodaan raaka-aineita */
VALUES  (1), (2), (3); 

/* Kokeillaan toimiiko koostuu */

INSERT INTO koostuu (tuoteNro, raakaaineID, prosenttiOsuus) /* toimii. */
VALUES (1, 1, 25);

/* Luodaan lisää tuotteita */
INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID)
VALUES  (7, 'Tuote 7', '100x100', 'jääkaappi', 1, 'Ei'), 
        (8, 'Tuote 8', '200x200', 'pakaste', 2, 'V'), 
        (9, 'Tuote 9', '300x300', 'huone', 3, 'L'); 

INSERT INTO Hinnat (tuoteNro, alkamisAika, lopetusAika, hinta) /* luodaan tuotteille hintoja */
VALUES  (7, '12-05-1986', '12-06-1986', 10.50), 
        (8, '01-01-2001', '02-02-2002', 15.75), 
        (9, '03-03-2003', '04-04-2004', 20.00); 
        
INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID)
VALUES  (11, 'Tuote 10', '100x100', 'jääkaappi', 1, 'L'); 

INSERT INTO Hinnat (tuoteNro, alkamisAika, lopetusAika, hinta) /* luodaan tuotteelle väärä aika */
VALUES  (11, '08:00', '12:00', 1050.2);

INSERT INTO Valikoima (tuoteNro, myymäläID) /* luodaan Valikoimalle rivejä, toimii */
VALUES (7, 1), (8, 2), (9, 3); 

INSERT INTO Valikoima (tuoteNro, myymäläID) /* yritetään luoda rivi, jonka myymälää ei ole vielä luotu */
VALUES (1, 8); 

INSERT INTO Kuljetusaikavälit (kuljetusväliID, päivämäärä, alkamisAika, kesto) /* Luodaan kuljetus... rivejä */
VALUES  (1, '2024-05-07', '08:00', 240), 
        (2, '2024-05-07', '10:00', 240), 
        (3, '2024-05-07', '12:00', 240); 


INSERT INTO Toimitusreitit (toimitusID, maxTilausLkm, kuljetusväliID, myymäläID) /* Luodaan toimitusreitti rivejä */
VALUES  (1, 20, 1, 1), 
        (2, 30, 2, 2), 
        (3, 40, 3, 3); 


INSERT INTO Pakkaukset (pakkausID, säilytyslämpötila, tuoteLkm, toimitusID) /* Luodaan Pakkaukset rivejä */
VALUES  (1, 'jääkaappi', 5, 1),
        (2, 'pakaste', 10, 2), 
        (3, 'huone', 15, 3);
         

INSERT INTO Postialueet (postiNro, postialue, toimitusID) /* Luodaan postialueille rivejä */
VALUES  ('00100', 'Helsinki', 1), 
        ('00200', 'Espoo', 2), 
        ('00300', 'Vantaa', 3); 
        
        
INSERT INTO Postialueet (postiNro, postialue, toimitusID) /* Luodaan postialueille rivejä */
VALUES  ('001', 'Helsinki', 4);


INSERT INTO Aikataulutiedot (toimitusID, aloitusAika, lopetusAika, viikonPv) /* Luodaan aikataulutiedoille rivejä */
VALUES  (1, '08:00', '16:00', 'maanantai'), 
        (2, '10:00', '18:00', 'tiistai'), 
        (3, '12:00', '20:00', 'keskiviikko'); 
        
INSERT INTO Aikataulutiedot (toimitusID, aloitusAika, lopetusAika, viikonPv) /* Luodaan aikataulutiedoille rivejä */
VALUES  (4, '08:00', '16:00', 'helluntaii'); 

INSERT INTO Kapasiteetti (tilausNro, kuljetusväliID) /* Luodaan Kapasiteettiin rivejä */
VALUES  (1, 1), 
        (2, 2), 
        (3, 3); 
        













/* Todennäköisia kyselyitä */

















/* 1.Kysely */

INSERT INTO Asiakkaat (asiakasID, postinro, asiakasnimi, email, osoite, asiakasPuhNro)
VALUES  (1, '00100', 'Matti Mokkonen', 'matti@testi.com', 'Kruunuhaankatu 1', 844012344),
        (2, '00200', 'Maija Porkkana', 'maija@testi.com', 'Testikatu 2', 987654321),
        (3, '00300', 'Teppo Härmälä', 'teppo@testi.com', 'Koekuja 3', 456123789);

/* Luodaan Kolme esimerkki asiakasta */
INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID)
VALUES (1, '1', '0', 1, 1, 1, 1),
       (2, '1', '0', 2, 2, 2, 2), /* Luodaan tilauksia asiakkaille*/
       (3, '1', '0', 3, 3, 3, 3),
       (6, '1', '0', 2, 1, 1, 1);

INSERT INTO Myymälät (myymäläID)
VALUES (1), (2), (3);

INSERT INTO Tuotteet (tuoteNro, tuotenimi, koko, säilytys, ravintoID) /* Luodaan tuotteita */
VALUES  (1, 'Tuote 1', '100x100', 'jääkaappi', 1),
        (2, 'Tuote 2', '200x200', 'pakaste', 2),
        (3, 'Tuote 3', '300x300', 'huone', 3);

INSERT INTO Hinnat (tuotenro, alkamisaika, lopetusAika, hinta) /* Luodaan tuotteille hintoja */ 
VALUES  (1, '12-05-1986', '12-06-1986', 10.50),
        (2, '01-01-2001', '02-02-2002', 15.75),
        (3, '03-03-2003', '04-04-2004', 20.00);

SELECT hinta
FROM Hinnat
WHERE tuotenro = 1;

UPDATE Hinnat
SET hinta = 8.75
WHERE tuoteNro = 1;

SELECT hinta
FROM Hinnat
WHERE tuotenro = 1;





/*2.*/

INSERT INTO Asiakkaat (asiakasID, postiNro, asiakasNimi, email, osoite, asiakasPuhNro) /* Luodaan Kolme esimerkki asiakasta */ 
VALUES  (1, '88188', 'Matti Mokkonen', 'matti@testi.com', 'Kruunuhaankatu 1', 844012344),
        (2, 'eezee', 'Maija Porkkana', 'maija@testi.com', 'Testikatu 2', 987654321),
        (3, '00308', 'Teppo Härmälä', 'teppo@testi.com', 'Koekuja 3', 456123789);

INSERT INTO sisältää (tuotenro, tilausNro, määrä, kerätty) /* Luodaan sisältää kohtaan ilman grammoja ja määrällä ja toimiii */ 
VALUES (1, 1, 13, 1);

INSERT INTO sisältää (tuotenro, tilausNro, grammat, kerätty) /* Luodaan sisältää kohtaan ilman määrää ja grammoilla ja toimii */ 
VALUES (6, 6, 35, 0);

INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID) 
VALUES  (1, '1', '0', 1, 1, 1, 1),
        (2, '1', '0', 2, 2, 2, 2), /* Luodaan tilauksia asiakkaille*/
        (3, '1', '0', 3, 3, 3, 3),
        (6, '1', '0', 2, 1, 1, 1);

INSERT INTO Tuotteet (tuotenro, tuotenimi, koko, säilytys, ravintoID) /* Luodaan tuotteita */ 
VALUES  (1, 'Tuote 1', '180x100', 'jääkaappi', 1),
        (2, 'Tuote 2', '200x200', 'pakaste', 2),
        (3, 'Tuote 3', '300x300', 'huone', 3);

INSERT INTO Hinnat (tuotenro, alkamisaika, lopetusAika, hinta) /* Luodaan tuotteille hintoja */ 
VALUES  (1, '12-05-1986', '12-06-1986', 10.50),
        (2, '01-01-2001', '02-02-2002', 15.75),
        (3, '03-03-20083', '04-04-2884', 20.00);

SELECT Tuotteet.tuoteNimi, sisältää.määrä, Hinnat.hinta
FROM Asiakkaat
JOIN Tilaukset ON Asiakkaat.asiakasID = Tilaukset.asiakasID
JOIN sisältää ON Tilaukset.tilausNro = sisältää.tilausNro
JOIN Tuotteet ON sisältää.tuoteNro = Tuotteet.tuoteNro
JOIN Hinnat ON Tuotteet.tuoteNro = Hinnat.tuoteNro
WHERE Asiakkaat.asiakasID = 1
AND Tilaukset.tila = '0';



/*3.*/



INSERT INTO Pakkaukset (pakkausID, säilytyslämpötila, tuoteLkm, toimitusID) /* Luodaan Pakkaukset rivejä */ 
VALUES  (1, 'jääkaappi', 5, 1),
        (2, 'pakaste', 10, 2), 
        (3, 'huone', 15, 3),
        (4, 'huone', 12, 1);

INSERT INTO Kuljetusaikavälit (kuljetusväliID, päivämäärä, alkamisAika, kesto) /* Luodaan kuljetus... rivejä */ 
VALUES  (1, '2024-05-07', '08:00', 240),
        (2, '2024-05-07', '10:00', 240),
        (3, '2024-05-07', '12:00', 240);
        
INSERT INTO Toimitusreitit (toimitusID, maxTilausLkm, kuljetusväliID, myymäläID) /* Luodaan toimitusreitti rivejä */ 
VALUES  (1, 20, 1, 1),
        (2, 30, 2, 2),
        (3, 40, 3, 3), 
        (4, 20, 1, 1);

SELECT Pakkaukset.pakkausID, Pakkaukset.säilytyslämpötila, Pakkaukset.tuoteLkm
FROM Pakkaukset
JOIN Toimitusreitit ON Pakkaukset.toimitusID = Toimitusreitit.toimitusID
WHERE Toimitusreitit.kuljetusväliID = 1;



/*4.*/



INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID) 
VALUES  (1, 'Tuote 1', '100x100', 'jääkaappi', 1, 'EI'), 
        (2, 'Tuote 2', '200x200', 'pakaste', 2, 'L'), 
        (3, 'Tuote 3', '300x300', 'huone', 3, 'V'); 

INSERT INTO ErikoisruokavalioTyyppi (tyyppiID) 
VALUES ('L'), ('V'), ('G'), ('EI');

SELECT Tuotteet.*
FROM Tuotteet
JOIN ErikoisruokavalioTyyppi ON Tuotteet.tyyppiID = ErikoisruokavalioTyyppi.tyyppiID
WHERE ErikoisruokavalioTyyppi.tyyppiID = 'L';



/*5.*/



INSERT INTO Asiakkaat (asiakasID, postiNro, asiakasNimi, email, osoite, asiakasPuhNro)
VALUES  (1, '00100', 'Matti Mokkonen', 'matti@testi.com', 'Kruunuhaankatu 1', 044012344),
        (2, '00200', 'Maija Porkkana', 'maija@testi.com', 'Testikatu 2', 987654321),
        (3, '00300', 'Teppo Härmälä', 'teppo@testi.com', 'Koekuja 3', 456123789);

/* Luodaan Kolme esimerkki asiakasta */

INSERT INTO sisältää (tuoteNro, tilausNro, määrä, kerätty) /* Luodaan sisältää kohtaan ilman grammoja ja määrällä ja toimiii */
VALUES (1, 1, 13, 1);

INSERT INTO Tuotteet (tuoteNro, tuotenimi, koko, säilytys, ravintoID) /* Luodaan tuotteita */
VALUES  (1, 'Tuote 1', '100x100', 'jääkaappi', 1),
        (3, 'Tuote 3', '300x300', 'huone', 3),
        (2, 'Tuote 2', '200x200', 'pakaste', 2),
        (6, 'Tuote 1', '1x100', 'jääkaappi', 1);

INSERT INTO Hinnat (tuoteNro, alkamisAika, lopetusAika, hinta) /* luodaan tuotteille hintoja */
VALUES  (7, '12-05-1986', '12-06-1986', 10.50),
        (8, '01-01-2001', '02-02-2002', 15.75),
        (9, '03-03-2003', '04-04-2004', 20.00);

INSERT INTO sisältää (tuoteNro, tilausNro, grammat, kerätty) /* Luodaan sisältää kohtaan ilman määrää ja grammoilla ja toimii */
VALUES (6, 6, 35, 0);

INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID)
VALUES (1, '1', '0', 1, 1, 1, 1),
       (2, '1', '0', 2, 2, 2, 2), /* Luodaan tilauksia asiakkaille*/
       (3, '1', '0', 3, 3, 3, 3),
       (6, '1', '0', 2, 1, 1, 1);


SELECT Tuotteet.tuoteNro, Tuotteet.tuoteNimi, SUM(sisältää.määrä) AS myyntimäärä, SUM(sisältää.määrä * Hinnat.hinta) AS kokonaishinta
FROM sisältää     
JOIN Tuotteet ON sisältää.tuoteNro = Tuotteet.tuoteNro
JOIN Tilaukset ON sisältää.tilausNro = Tilaukset.tilausNro
JOIN Hinnat ON Tuotteet.tuoteNro = Hinnat.tuoteNro
WHERE Tilaukset.kerääjäID = 1
GROUP BY Tuotteet.tuoteNro, Tuotteet.tuoteNimi;



/*6.*/



INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID)
VALUES (1, '1', '0', 1, 1, 1, 1),
       (2, '1', '0', 2, 2, 2, 2), /* Luodaan tilauksia asiakkaille*/
       (3, '1', '0', 3, 3, 3, 3),
       (6, '1', '0', 2, 1, 1, 1);

UPDATE Tilaukset
SET kerääjäID = NULL /*päivitetään tilausta, että tilauksella ei ole kerääjää*/
WHERE tilausNro = 1; /*tuli esim kipeäksi.*/

SELECT tilausNro
FROM Tilaukset
WHERE kerääjäID IS NULL;



/*7.*/


INSERT INTO Asiakkaat (asiakasID, postiNro, asiakasNimi, email, osoite, asiakasPuhNro) /* Luodaan Kolme esimerkki asiakasta */
VALUES (1, '00100', 'Matti Mokkonen', 'matti@testi.com', 'Kruunuhaankatu 1', 044012344), 
       (2, '00200', 'Maija Porkkana', 'maija@testi.com', 'Testikatu 2', 987654321), 
       (3, '00300', 'Teppo Härmälä', 'teppo@testi.com', 'Koekuja 3', 456123789);

INSERT INTO sisältää (tuoteNro, tilausNro, määrä, kerätty) /* Luodaan sisältää kohtaan ilman grammoja ja määrällä ja toimiii */ 
VALUES (1, 1, 13, 1);

INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID) /* Luodaan tuotteita */ 
VALUES (1, 'Tuote 1', '100x100', 'jääkaappi', 1),
       (2, 'Tuote 2', '200x200', 'pakaste', 2),
       (3, 'Tuote 3', '300x300', 'huone', 3),
       (6, 'Tuote 1', '1x100', 'jääkaappi', 1);

INSERT INTO Hinnat (tuotenro, alkamisAika, lopetusAika, hinta) /* Luodaan tuotteille hintoja */ 
VALUES  (7, '12-05-1986', '12-06-1986', 10.50),
        (8, '01-01-2001', '02-02-2002', 15.75),
        (9, '03-03-2003', '04-04-2004', 20.00);

INSERT INTO sisältää (tuotenro, tilausNro, grammat, kerätty) /* Luodaan sisältää kohtaan ilman määrää ja grammoilla ja toimii */ 
VALUES (6, 6, 35, 0);

INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID) 
VALUES (1, '1', '0', 1, 1, 1, 1),
       (2, '1', '0', 2, 2, 2, 2), /* Luodaan tilauksia asiakkaille*/
       (3, '1', '0', 3, 3, 3, 3),
       (6, '1', '0', 2, 1, 1, 1);



SELECT Tilaukset.tilaus Nro, COUNT (sisältää.tuoteNro) AS tuotteidenMäärä, SUM(sisältää.määrä * Hinnat.hinta) AS yhteishinta
FROM Tilaukset
JOIN sisältää ON Tilaukset.tilausNro = sisältää.tilausNro
JOIN Hinnat ON sisältää.tuoteNro = Hinnat.tuoteNro
WHERE Tilaukset.tilausNro = 1
GROUP BY Tilaukset.tilausNro;









/* 8. Kysely */








INSERT INTO Asiakkaat (asiakasID, postiNro, asiakasNimi, email, osoite, asiakasPuhNro)   /* Luodaan Arttu Wiskari ja toinen asiakas */
VALUES  (9, '00100', 'Arttu Wiskari', 'Wiskari@testi.com', 'Kruunuhaankatu 2', 044022344),
        (10, '00200', 'Arttu Härmälä', 'Härmälä@testi.com', 'Kruunuhaankatu 3', 044042344);
        
INSERT INTO Myymälät (myymäläID) /* Luodaan myymälä tilauksia varten: */
VALUES  (9); 

INSERT INTO Keräysaikavälit (keräysväliID, päivämäärä, alkamisAika, kesto, myymäläID) /* Luodaan keräysaikavälejä... */
VALUES  (4, '2024-05-07', '08:00', 120, 9), 
        (5, '2024-05-07', '10:00', 120, 9), 
        (6, '2024-05-07', '12:00', 120, 9); 
 
INSERT INTO Kerääjät (kerääjäID, kerääjäNimi, kerääjäPuhelinNro, tilausLkm, myymäläID) /* Luodaan kerääjiä: */
VALUES  (5, 'Kerääjä 5', 111222333, 5, 9), 
        (6, 'Kerääjä 6', 444555666, 10, 9); 


INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID) /* Luodaan asiakkaille tilauksia: */
VALUES  (8, '1', '0', 9, 9, 5, 4),
        (9, '1', '0', 9, 9, 5, 5),
        (10, '1', '0', 10, 9, 6, 6); 



SELECT tilausNro  /* Tietyn asiakkaan kaikki tilausnumerot, Tässä Wiskarin: */
FROM Tilaukset
WHERE asiakasID = 9;




/* 9.Kysely */



UPDATE Tilaukset /* Päivitetään Wiskarin tilaus 8 tilaan 1 eli toimitettuun: */
SET tila = '1'
WHERE asiakasID = 9 AND tilausNro = 8;

SELECT tila
FROM Tilaukset
WHERE tilausNro = 8;




/* 10.Kysely */



INSERT INTO Ravintosisällöt (ravintoID, energia, rasva, proteiini, hiilihydraatti)  /* Luodaan yli 100 menevä rasva */
VALUES  (4, 30, 10, 20, 30),
        (5, 30, 10, 20, 30),
        (6, 30, 10, 20, 30); 

INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID) /* Luodaan tuotteita lisää */
VALUES  (81, 'Tuote 81', '100x100', 'jääkaappi', 4, 'L' ), 
        (82, 'Tuote 82', '200x200', 'pakaste', 5, 'V') , 
        (83, 'Tuote 83', '300x300', 'huone', 6, 'Ei'); 
        
INSERT INTO Hinnat (tuoteNro, alkamisAika, lopetusAika, hinta) /* luodaan tuotteille hintoja */
VALUES  (81, '13-12-2023', '01-02-2024', 10.0), 
        (81, '01-01-2001', '02-02-2002', 5.0), 
        (81, '03-03-2003', '04-04-2004', 7.5),
        (82, '12-05-1986', '12-06-1986', 10.50), 
        (83, '08-01-2001', '18-02-2002', 15.75); 

SELECT AVG(hinta) AS keskihinta /* Lasketaan tuotteen numero 11 keskihinta: */
FROM Hinnat
WHERE tuoteNro = 81;



/* 11.Kysely */



/* Tällä seuraavalla nähdään, mitä tuotteita ja kuinka paljon jokin tilaus sisältää */

INSERT INTO Ravintosisällöt (ravintoID, energia, rasva, proteiini, hiilihydraatti)  /* Luodaan yli 100 menevä rasva */
VALUES  (90, 35, 10, 20, 30),
        (91, 30, 10, 22, 30),
        (92, 30, 15, 20, 30),
        (93, 30, 10, 20, 30),
        (94, 30, 10, 26, 30),
        (95, 31, 10, 20, 30); 

INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID) /* Luodaan tuotteita */
VALUES  (20, 'Tuote 20', '100x100', 'jääkaappi', 90, 'V'), 
        (21, 'Tuote 21', '200x200', 'pakaste', 91, 'V'), 
        (22, 'Tuote 22', '300x300', 'huone', 92, 'V'),
        (23, 'Tuote 23', '100x100', 'jääkaappi', 93, 'V'), 
        (24, 'Tuote 24', '200x200', 'pakaste', 94, 'V'), 
        (25, 'Tuote 25', '300x300', 'huone', 95, 'V'); 
        

INSERT INTO Asiakkaat (asiakasID, postiNro, asiakasNimi, email, osoite, asiakasPuhNro)   /* Luodaan Arttu Härmälä ja toinen asiakas */
VALUES  (20, '00100', 'Arttu Wiskari', 'Härmälä@testi.com', 'Kruunuhaankatu 2', 044022344),
        (21, '00200', 'Arttu Härmälä', 'Toinen@testi.com', 'Kruunuhaankatu 3', 044042344);
        
INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID) /* Luodaan asiakkaille tilauksia: */
VALUES  (20, '1', '0', 20, 9, 5, 4), 
        (21, '1', '0', 21, 9, 5, 5); 
        

INSERT INTO sisältää (tuoteNro, tilausNro, grammat, kerätty) /* Luodaan sisältää kohtaan ilman määrää ja grammoilla ja toimii */
VALUES  (20, 20, 35, 0),
        (21, 20, 38, 0),
        (22, 20, 40, 0),
        (23, 20, 5, 0),
        (24, 20, 100, 0),
        (25, 21, 32, 0);
        
SELECT Tuotteet.tuoteNro, Tuotteet.tuoteNimi, Tuotteet.koko, sisältää.grammat, sisältää.määrä, Tuotteet.säilytys  /* Tämän avulla saadaan tiettyyn
 tilaukseen kuuluvat tuotteet ja niiden tiedot: */
FROM Tuotteet, Tilaukset, sisältää
WHERE (Tuotteet.tuoteNro = sisältää.tuoteNro) AND (Tilaukset.tilausNro = sisältää.tilausNro) AND (Tilaukset.tilausNro = 20);





/* 12.Kysely */




/* Seuraavan käyttötarkoitus on tietää, kuka kerääjä on kerännyt tiettyä tilausta, jotta jos ja kun kerääjä on tehnyt virheen se 
   kyetään jäljittämään tähän kerääjään */
   
INSERT INTO Myymälät (myymäläID) /* Luodaan myymäliä kerääjiä varten: */
VALUES  (13), (14), (15); 

INSERT INTO Kerääjät (kerääjäID, kerääjäNimi, kerääjäPuhelinNro, tilausLkm, myymäläID) /* Luodaan kerääjiä: */
VALUES  (13, 'Kerääjä 13', 111222333, 5, 13), 
        (14, 'Kerääjä 14', 444555666, 10, 14),
        (15, 'Kerääjä 15', 111622333, 5, 15); 
        

INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID) /* Luodaan asiakkaille tilauksia: */
VALUES  (13, '1', '0', 20, 13, 13, 4), 
        (14, '1', '0', 21, 14, 14, 5); 
        

SELECT Kerääjät.kerääjäID, Kerääjät.kerääjäNimi
FROM Kerääjät, Tilaukset
WHERE tilausNro = 13 AND Kerääjät.kerääjäID = Tilaukset.kerääjäID;




/* 13.Kysely */





INSERT INTO Kerääjät (kerääjäID, kerääjäNimi, kerääjäPuhelinNro, tilausLkm, myymäläID) /* Luodaan kerääjiä: */
VALUES  (60, 'Kerääjä 60', 111222333, 5, 13), 
        (61, 'Kerääjä 61', 444555666, 10, 14),
        (62, 'Kerääjä 62', 111622333, 5, 15); 
        
INSERT INTO Keräysaikavälit (keräysväliID, päivämäärä, alkamisAika, kesto, myymäläID) /* Luodaan keräysaikavälejä... */
VALUES  (60, '2024-05-07', '08:00', 120, 13), 
        (61, '2024-05-07', '10:00', 120, 14), 
        (62, '2024-05-07', '12:00', 120, 14); 


INSERT INTO Töissä (kerääjäID, keräysväliID) /* Luodaan töissä rivejä ja toimii */ 
VALUES (60, 60), (61, 60), (62, 61); 
     
SELECT Kerääjät.kerääjäID, Kerääjät.kerääjäNimi, Kerääjät.myymäläID
FROM Kerääjät, Keräysaikavälit, Töissä
WHERE Kerääjät.kerääjäID = Töissä.kerääjäID AND Töissä.keräysväliID = Keräysaikavälit.keräysväliID AND Keräysaikavälit.keräysväliID = 60;




/* 14.Kysely */




INSERT INTO Ravintosisällöt (ravintoID, energia, rasva, proteiini, hiilihydraatti)  /* Luodaan rivejä ravintosisältöihin tuotteille */
VALUES  (20, 30, 10, 20, 30), 
        (21, 25, 20, 30, 40),
        (22, 2, 30, 40, 50);
        
INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID) /* Luodaan tuotteita */
VALUES  (71, 'Tuote 60', '100x100', 'jääkaappi',20, 'L' ), 
        (72, 'Tuote 61', '200x200', 'pakaste', 21, 'L'), 
        (73, 'Tuote 62', '300x300', 'huone', 22, 'L');
        
SELECT Ravintosisällöt.ravintoID, energia, rasva, proteiini, hiilihydraatti
FROM Ravintosisällöt JOIN Tuotteet ON Tuotteet.ravintoID  =Ravintosisällöt.ravintoID
WHERE Tuotteet.tuoteNro = 71 ;




/* 15.Kysely */

  

      

INSERT INTO Asiakkaat (asiakasID, postiNro, asiakasNimi, email, osoite, asiakasPuhNro)   /* Luodaan asiakkaita */
VALUES  (30, '00100', 'Petteri', 'Petteri@testi.com', 'Kruunuhaankatu 2', 044022344),
        (31, '00200', 'Jarkko', 'Jarkko@testi.com', 'Kruunuhaankatu 3', 044042344),
        (32, '00300', 'Kääpiö', 'Kääpiö@testi.com', 'Kruunuhaankatu 4', 044072344),
        (33, '00400', 'Jänis', 'Jänis@testi.com', 'Kruunuhaankatu 5', 044042394),
        (34, '00500', 'Koira', 'Koira@testi.com', 'Kruunuhaankatu 6', 044012344),
        (35, '00600', 'Ryhmä Hau', 'Ryhmähau@testi.com', 'Kruunuhaankatu 7', 044442344);
        


        
INSERT INTO Tilaukset (tilausNro, lupa, tila, asiakasID, myymäläID, kerääjäID, keräysväliID) /* Luodaan asiakkaille tilauksia: */
VALUES  (50, '1', '0', 30, 13, 13, 4), 
        (51, '1', '0', 31, 14, 14, 5),
        (52, '1', '0', 32, 13, 13, 4), 
        (53, '1', '0', 33, 14, 14, 5),
        (54, '1', '0', 34, 13, 13, 4), 
        (55, '1', '0', 35, 14, 14, 5),
        (56, '1', '0', 31, 13, 13, 4), 
        (57, '1', '0', 31, 14, 14, 5),
        (58, '1', '0', 31, 13, 13, 4), 
        (59, '1', '0', 30, 14, 14, 5); 

INSERT INTO Ravintosisällöt (ravintoID, energia, rasva, proteiini, hiilihydraatti)  /* Luodaan yli 100 menevä rasva */
VALUES  (100, 35, 10, 20, 30),
        (101, 30, 10, 22, 30),
        (102, 30, 15, 20, 30),
        (103, 30, 10, 20, 30),
        (104, 30, 10, 26, 30),
        (105, 31, 10, 20, 30),
        (106, 35, 10, 20, 30),
        (107, 38, 10, 22, 30),
        (108, 30, 15, 20, 30),
        (109, 30, 10, 29, 30),
        (110, 30, 17, 26, 30),
        (111, 31, 10, 20, 30); 
        
INSERT INTO Tuotteet (tuoteNro, tuoteNimi, koko, säilytys, ravintoID, tyyppiID) /* Luodaan tuotteita, näillä ei tietoa ravintosisällöstä */
VALUES  (50, 'Tuote 50', '100x100', 'jääkaappi', 100, 'L'), 
        (51, 'Tuote 51', '200x200', 'pakaste', 101, 'L'), 
        (52, 'Tuote 52', '300x300', 'huone', 102, 'L'),
        (53, 'Tuote 53', '100x100', 'jääkaappi', 103, 'V'), 
        (54, 'Tuote 54', '200x200', 'pakaste', 104, 'L'), 
        (55, 'Tuote 55', '300x300', 'huone', 105, 'Ei'),
        (56, 'Tuote 56', '100x100', 'jääkaappi', 106, 'L'), 
        (57, 'Tuote 57', '200x200', 'pakaste', 107, 'L'), 
        (58, 'Tuote 58', '300x300', 'huone', 108, 'L'),
        (59, 'Tuote 59', '100x100', 'jääkaappi', 109, 'L'), 
        (60, 'Tuote 60', '200x200', 'pakaste', 110, 'L'), 
        (61, 'Tuote 61', '300x300', 'huone', 111, 'L'); 
        
INSERT INTO Hinnat (tuoteNro, alkamisAika, lopetusAika, hinta) /* luodaan tuotteille hintoja */
VALUES  (50, '13-12-2023', '01-02-2024', 1.0), 
        (51, '01-01-2001', '02-02-2002', 2.0), 
        (52, '03-03-2003', '04-04-2004', 3.0),
        (53, '12-05-1986', '12-06-1986', 4.0), 
        (54, '08-01-2001', '18-02-2002', 5.0),
        (55, '13-12-2023', '01-02-2024', 6.0), 
        (56, '01-01-2001', '02-02-2002', 7.0), 
        (57, '03-03-2003', '04-04-2004', 8.0),
        (58, '12-05-1986', '12-06-1986', 9.0), 
        (59, '08-01-2001', '18-02-2002', 10.0),
        (60, '12-05-1986', '12-06-1986', 11.0), 
        (61, '08-01-2001', '18-02-2002', 12.0); 
        

INSERT INTO sisältää (tuoteNro, tilausNro, grammat, kerätty) /* Luodaan sisältää rivejä */
VALUES  (50, 51, 35, 0),
        (51, 50, 38, 0),
        (59, 50, 40, 0),
        (58, 53, 5, 0),
        (50, 56, 100, 0),
        (50, 57, 32, 0),
        (50, 58, 35, 0),
        (50, 59, 38, 0),
        (60, 54, 40, 0),
        (61, 54, 5, 0),
        (54, 52, 100, 0);
