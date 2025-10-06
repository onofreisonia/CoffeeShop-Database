-- Crearea bazei de date cu 3 fisiere de date si 2 fisiere log
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'CafeneaBD')
BEGIN
    DROP DATABASE CafeneaBD;
END
GO

CREATE DATABASE CafeneaBD
ON PRIMARY 
(NAME = CafeneaData1, FILENAME = 'insert path', SIZE = 10MB, MAXSIZE = UNLIMITED, FILEGROWTH = 5MB),
(NAME = CafeneaData2, FILENAME = 'insert path', SIZE = 10MB, MAXSIZE = UNLIMITED, FILEGROWTH = 5MB),
(NAME = CafeneaData3, FILENAME = 'insert path', SIZE = 10MB, MAXSIZE = UNLIMITED, FILEGROWTH = 5MB)
LOG ON
(NAME = CafeneaLog1, FILENAME = 'insert path', SIZE = 5MB, MAXSIZE = UNLIMITED, FILEGROWTH = 5MB),
(NAME = CafeneaLog2, FILENAME = 'insert path', SIZE = 5MB, MAXSIZE = UNLIMITED, FILEGROWTH = 5MB)
GO

USE CafeneaBD
GO

-- 1. Tabel Cafenea
IF OBJECT_ID('Cafenea', 'U') IS NOT NULL DROP TABLE Cafenea;
CREATE TABLE Cafenea (
    IDCafenea INT PRIMARY KEY CHECK (IDCafenea = 1),
    Nume NVARCHAR(100),
    Adresa NVARCHAR(255),
    Telefon NVARCHAR(20),
    Email NVARCHAR(100)
);

-- 2. Tabel PostAngajat
IF OBJECT_ID('PostAngajat', 'U') IS NOT NULL DROP TABLE PostAngajat;
CREATE TABLE PostAngajat (
    IDPost INT PRIMARY KEY IDENTITY,
    Denumire NVARCHAR(100),
    SalariuBaza DECIMAL(10,2)
);

-- 3. Tabel Angajat
IF OBJECT_ID('Angajat', 'U') IS NOT NULL DROP TABLE Angajat;
CREATE TABLE Angajat (
    IDAngajat INT PRIMARY KEY IDENTITY,
    IDCafenea INT FOREIGN KEY REFERENCES Cafenea(IDCafenea),
    IDPost INT FOREIGN KEY REFERENCES PostAngajat(IDPost),
    Nume NVARCHAR(100),
    Prenume NVARCHAR(100),
    Email NVARCHAR(100),
    Telefon NVARCHAR(20)
);

-- 4. Tabel SalariuAngajat
IF OBJECT_ID('SalariuAngajat', 'U') IS NOT NULL DROP TABLE SalariuAngajat;
CREATE TABLE SalariuAngajat (
    IDSalariu INT PRIMARY KEY IDENTITY,
    IDAngajat INT FOREIGN KEY REFERENCES Angajat(IDAngajat),
    Suma DECIMAL(10,2),
    DataPlata DATE
);

-- 5. Tabel Impozit
IF OBJECT_ID('Impozit', 'U') IS NOT NULL DROP TABLE Impozit;
CREATE TABLE Impozit (
    IDImpozit INT PRIMARY KEY IDENTITY,
    Denumire NVARCHAR(100),
    Procent DECIMAL(5,2)
);

-- 6. Tabel ImpozitSalariu (relație M:N între Salariu și Impozit)
IF OBJECT_ID('ImpozitSalariu', 'U') IS NOT NULL DROP TABLE ImpozitSalariu;
CREATE TABLE ImpozitSalariu (
    ID INT PRIMARY KEY IDENTITY,
    IDSalariu INT FOREIGN KEY REFERENCES SalariuAngajat(IDSalariu),
    IDImpozit INT FOREIGN KEY REFERENCES Impozit(IDImpozit),
    Valoare DECIMAL(10,2)
);

-- 7. Tabel Client
IF OBJECT_ID('Client', 'U') IS NOT NULL DROP TABLE Client;
CREATE TABLE Client (
    IDClient INT PRIMARY KEY IDENTITY,
    Nume NVARCHAR(100),
    Prenume NVARCHAR(100),
    Telefon NVARCHAR(20),
    Email NVARCHAR(100)
);

-- 8. Tabel Rezervare
IF OBJECT_ID('Rezervare', 'U') IS NOT NULL DROP TABLE Rezervare;
CREATE TABLE Rezervare (
    IDRezervare INT PRIMARY KEY IDENTITY,
    IDClient INT FOREIGN KEY REFERENCES Client(IDClient),
    IDCafenea INT FOREIGN KEY REFERENCES Cafenea(IDCafenea),
    DataRezevare DATE,
    Ora TIME
);

-- 9. Tabel CategorieProdus
IF OBJECT_ID('CategorieProdus', 'U') IS NOT NULL DROP TABLE CategorieProdus;
CREATE TABLE CategorieProdus (
    IDCategorie INT PRIMARY KEY IDENTITY,
    Denumire NVARCHAR(100)
);

-- 10. Tabel Produs
IF OBJECT_ID('Produs', 'U') IS NOT NULL DROP TABLE Produs;
CREATE TABLE Produs (
    IDProdus INT PRIMARY KEY IDENTITY,
    IDCategorie INT FOREIGN KEY REFERENCES CategorieProdus(IDCategorie),
    Nume NVARCHAR(100),
    PretVanzare DECIMAL(10,2)
);

-- 11. Tabel TaxaProdus
IF OBJECT_ID('TaxaProdus', 'U') IS NOT NULL DROP TABLE TaxaProdus;
CREATE TABLE TaxaProdus (
    IDTaxaProdus INT PRIMARY KEY IDENTITY,
    IDProdus INT FOREIGN KEY REFERENCES Produs(IDProdus),
    NumeTaxa NVARCHAR(100),
    ValoarePct DECIMAL(5,2)
);

-- 12. Tabel Comanda
IF OBJECT_ID('Comanda', 'U') IS NOT NULL DROP TABLE Comanda;
CREATE TABLE Comanda (
    IDComanda INT PRIMARY KEY IDENTITY,
    IDClient INT FOREIGN KEY REFERENCES Client(IDClient),
    IDAngajat INT FOREIGN KEY REFERENCES Angajat(IDAngajat),
    IDRezervare INT NULL FOREIGN KEY REFERENCES Rezervare(IDRezervare),
    DataComanda DATETIME
);

-- 13. Tabel DetaliiComanda
IF OBJECT_ID('DetaliiComanda', 'U') IS NOT NULL DROP TABLE DetaliiComanda;
CREATE TABLE DetaliiComanda (
    IDDetaliu INT PRIMARY KEY IDENTITY,
    IDComanda INT FOREIGN KEY REFERENCES Comanda(IDComanda),
    IDProdus INT FOREIGN KEY REFERENCES Produs(IDProdus),
    Cantitate INT,
    PretUnitar DECIMAL(10,2),
    ValoareTaxa DECIMAL(10,2),
    subtotal AS (Cantitate * PretUnitar) PERSISTED
);

-- 14. Tabel Plata
IF OBJECT_ID('Plata', 'U') IS NOT NULL DROP TABLE Plata;
CREATE TABLE Plata (
    IDPlata INT PRIMARY KEY IDENTITY,
    IDComanda INT FOREIGN KEY REFERENCES Comanda(IDComanda),
    MetodaPlata NVARCHAR(50),
    SumaTotala DECIMAL(10,2),
    DataPlata DATE
);

-- 15. Tabel Furnizor
IF OBJECT_ID('Furnizor', 'U') IS NOT NULL DROP TABLE Furnizor;
CREATE TABLE Furnizor (
    IDFurnizor INT PRIMARY KEY IDENTITY,
    Nume NVARCHAR(100),
    Contact NVARCHAR(100),
    Adresa NVARCHAR(255)
);

-- 16. Tabel Ingredient
IF OBJECT_ID('Ingredient', 'U') IS NOT NULL DROP TABLE Ingredient;
CREATE TABLE Ingredient (
    IDIngredient INT PRIMARY KEY IDENTITY,
    IDFurnizor INT FOREIGN KEY REFERENCES Furnizor(IDFurnizor),
    Nume NVARCHAR(100),
    PretUnitar DECIMAL(10,2)
);

-- 17. Tabel ProdusIngrediente
IF OBJECT_ID('ProdusIngrediente', 'U') IS NOT NULL DROP TABLE ProdusIngrediente;
CREATE TABLE ProdusIngrediente (
    ID INT PRIMARY KEY IDENTITY,
    IDProdus INT FOREIGN KEY REFERENCES Produs(IDProdus),
    IDIngredient INT FOREIGN KEY REFERENCES Ingredient(IDIngredient),
    Cantitate DECIMAL(10,2)
);

-- 18. Tabel StocIngredient
IF OBJECT_ID('StocIngredient', 'U') IS NOT NULL DROP TABLE StocIngredient;
CREATE TABLE StocIngredient (
    IDStoc INT PRIMARY KEY IDENTITY,
    IDIngredient INT FOREIGN KEY REFERENCES Ingredient(IDIngredient),
    CantitateDisponibila DECIMAL(10,2),
    UnitateMasura NVARCHAR(50)
);

-- 19. Tabel Recenzie
IF OBJECT_ID('Recenzie', 'U') IS NOT NULL DROP TABLE Recenzie;
CREATE TABLE Recenzie (
    IDRecenzie INT PRIMARY KEY IDENTITY,
    IDCafenea INT FOREIGN KEY REFERENCES Cafenea(IDCafenea),
    IDClient INT FOREIGN KEY REFERENCES Client(IDClient),
    Text NVARCHAR(1000),
    Scor INT CHECK (Scor BETWEEN 1 AND 5),
    DataRecenzie DATE
);



--Inserarea datelor

-- 1. Inserare in "Cafenea"
INSERT INTO Cafenea (IDCafenea, Nume, Adresa, Telefon, Email)
VALUES (1, 'Cafeneaua Vesela', 'Strada Principala 123', '0712345678', 'contact@cafenea.ro');
SELECT * FROM Cafenea

-- 2. Inserare in "PostAngajat"
INSERT INTO PostAngajat (Denumire, SalariuBaza)
VALUES 
('Barista', 2800),
('Manager', 4500),
('Chelner', 2500),
('Ajutor bucatar', 2300);
SELECT * FROM PostAngajat

-- 3. Inserare in "Angajat"
INSERT INTO Angajat (IDCafenea, IDPost, Nume, Prenume, Email, Telefon)
VALUES 
(1, 1, 'Popescu', 'Andrei', 'andrei.popescu@cafenea.ro', '0721122334'),
(1, 2, 'Ionescu', 'Maria', 'maria.ionescu@cafenea.ro', '0733445566'),
(1, 3, 'Lupu', 'Alexandru', 'alex.lupu@cafenea.ro', '0744556677'),
(1, 1, 'Marin', 'Florin', 'florin.marin@cafenea.ro', '0799112233'),
(1, 4, 'Ilie', 'Ana', 'ana.ilie@cafenea.ro', '0799223344');
SELECT * FROM Angajat

-- 4. Inserare in "SalariuAngajat"
INSERT INTO SalariuAngajat (IDAngajat, Suma, DataPlata)
VALUES 
(1, 2900, '2024-03-01'),
(2, 4500, '2024-03-01'),
(3, 2500, '2024-03-01'),
(4, 2800, '2024-04-01'),
(5, 2300, '2024-04-01');
SELECT * FROM SalariuAngajat

-- 5. Inserare in "Impozit"
INSERT INTO Impozit (Denumire, Procent)
VALUES 
('Impozit Venit', 10),
('CAS', 25),
('CASS', 10);
SELECT * FROM Impozit

-- 6. Inserare in "ImpozitSalariu"
INSERT INTO ImpozitSalariu (IDSalariu, IDImpozit, Valoare)
VALUES 
(1, 1, 290),
(1, 2, 725),
(2, 1, 450),
(2, 2, 1125),
(3, 1, 250),
(3, 3, 250),
(4, 1, 280),
(4, 2, 700),
(5, 3, 184);
SELECT * FROM ImpozitSalariu

-- 7. Inserare in "Client"
INSERT INTO Client (Nume, Prenume, Telefon, Email)
VALUES 
('Georgescu', 'Elena', '0755667788', 'elena.georgescu@email.com'),
('Radulescu', 'Cristian', '0744778899', 'cristian.radulescu@email.com'),
('Dumitru', 'Ana', '0733556677', 'ana.dumitru@email.com'),
('Stan', 'Daniela', '0755999888', 'daniela.stan@email.com'),
('Mihai', 'Roxana', '0766888777', 'roxana.mihai@email.com');
SELECT * FROM Client

-- 8. Inserare in "Rezervare"
INSERT INTO Rezervare (IDClient, IDCafenea, DataRezevare, Ora)
VALUES 
(1, 1, '2024-04-25', '10:30'),
(2, 1, '2024-04-26', '11:00'),
(3, 1, '2024-04-27', '12:30');
SELECT * FROM Rezervare

-- 9. Inserare in "CategorieProdus"
INSERT INTO CategorieProdus (Denumire)
VALUES 
('Cafea'),
('Desert'),
('Ceai');
SELECT * FROM CategorieProdus;

-- 10. Inserare in "Produs"
INSERT INTO Produs (IDCategorie, Nume, PretVanzare)
VALUES 
(1, 'Espresso', 10.5),
(1, 'Latte', 13.0),
(2, 'Tiramisu', 17.0),
(3, 'Ceai verde', 8.0),
(1, 'Cappuccino', 11.5),
(2, 'Brownie', 15.0);
SELECT * FROM Produs;

-- 11. Inserare in "TaxaProdus"
INSERT INTO TaxaProdus (IDProdus, NumeTaxa, ValoarePct)
VALUES 
(1, 'TVA', 9.0),
(2, 'TVA', 9.0),
(3, 'TVA', 9.0),
(4, 'TVA', 9.0);
SELECT * FROM TaxaProdus;

-- 12. Inserare in "Comanda"
INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
VALUES 
(1, 1, 1, '2024-04-25 10:45'),
(2, 2, 2, '2024-04-26 11:15'),
(3, 3, 3, '2024-04-27 12:45');
SELECT * FROM Comanda;

-- 13. Inserare in "DetaliiComanda"
INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
VALUES 
(1, 1, 2, 10.5, 1.89),
(2, 2, 1, 13.0, 1.17),
(3, 3, 2, 17.0, 3.06);
SELECT * FROM DetaliiComanda;

-- 14. Inserare in "Plata"
INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
VALUES 
(1, 'Card', 22.89, '2024-04-25'),
(2, 'Cash', 14.17, '2024-04-26'),
(3, 'Card', 37.06, '2024-04-27');
SELECT * FROM Plata;

-- 15. Inserare in "Furnizor"
INSERT INTO Furnizor (Nume, Contact, Adresa)
VALUES 
('CaffeImports SRL', '0733000001', 'Strada Cafelei 1'),
('SweetDelights SRL', '0733000002', 'Strada Desertului 5');
SELECT * FROM Furnizor;

-- 16. Inserare in "Ingredient"
INSERT INTO Ingredient (IDFurnizor, Nume, PretUnitar)
VALUES 
(1, 'Cafea Arabica', 40.0),
(2, 'Mascarpone', 22.0);
SELECT * FROM Ingredient;

-- 17. Inserare in "ProdusIngrediente"
INSERT INTO ProdusIngrediente (IDProdus, IDIngredient, Cantitate)
VALUES 
(1, 1, 14.0),
(3, 2, 100.0);
SELECT * FROM ProdusIngrediente;

-- 18. Inserare in "StocIngredient"
INSERT INTO StocIngredient (IDIngredient, CantitateDisponibila, UnitateMasura)
VALUES 
(1, 1000, 'grame'),
(2, 500, 'grame');
SELECT * FROM StocIngredient;

-- 19. Inserare in "Recenzie"
INSERT INTO Recenzie (IDCafenea, IDClient, Text, Scor, DataRecenzie)
VALUES 
(1, 1, 'Foarte buna cafeaua!', 5, '2024-04-25'),
(1, 2, 'Tiramisu delicios!', 4, '2024-04-26'),
(1, 3, 'Ceaiul a fost cam rece.', 2, '2024-04-27'),
(1, 4, 'Cappuccino excelent!', 5, '2024-04-28'),
(1, 5, 'Brownie cam uscat.', 3, '2024-04-29');
SELECT * FROM Recenzie;

--View-uri
--View 1- Comezi detaliate
GO
CREATE VIEW V_ComenziDetaliate AS
SELECT 
    c.IDComanda,
    cl.Nume + ' ' + cl.Prenume AS NumeClient,
    p.Nume AS Produs,
    dc.Cantitate,
    dc.PretUnitar,
    dc.ValoareTaxa,
    dc.subtotal,
    dc.subtotal + dc.ValoareTaxa AS TotalProdus
FROM Comanda c
JOIN Client cl ON c.IDClient = cl.IDClient
JOIN DetaliiComanda dc ON c.IDComanda = dc.IDComanda
JOIN Produs p ON dc.IDProdus = p.IDProdus;
GO

-- Demonstrarea functionalitatii
SELECT * FROM V_ComenziDetaliate;

--View 2- Angajati Salarii Nete
GO
CREATE VIEW V_AngajatiSalariiNete AS
SELECT 
    a.Nume + ' ' + a.Prenume AS NumeAngajat,
    sa.Suma AS SalariuBrut,
    ISNULL(SUM(isal.Valoare), 0) AS TotalImpozite,
    sa.Suma - ISNULL(SUM(isal.Valoare), 0) AS SalariuNet
FROM Angajat a
JOIN SalariuAngajat sa ON a.IDAngajat = sa.IDAngajat
LEFT JOIN ImpozitSalariu isal ON sa.IDSalariu = isal.IDSalariu
GROUP BY a.Nume, a.Prenume, sa.Suma;
GO

-- Demonstrarea functionalitatii
SELECT * FROM V_AngajatiSalariiNete;


--View 3- Recenzii Pozitive
GO
CREATE VIEW V_RecenziiPozitive AS
SELECT 
    cl.Nume + ' ' + cl.Prenume AS NumeClient,
    r.Scor,
    r.Text,
    r.DataRecenzie
FROM Recenzie r
JOIN Client cl ON r.IDClient = cl.IDClient
WHERE r.Scor >= 4;
GO
-- Demonstrarea functionalitatii
SELECT * FROM V_RecenziiPozitive;


--View 4- Vanzari Angajat
GO
CREATE VIEW V_VanzariAngajat AS
SELECT 
    a.Nume + ' ' + a.Prenume AS NumeAngajat,
    SUM(dc.subtotal + dc.ValoareTaxa) AS TotalVanzari
FROM Angajat a
JOIN Comanda c ON a.IDAngajat = c.IDAngajat
JOIN DetaliiComanda dc ON c.IDComanda = dc.IDComanda
GROUP BY a.Nume, a.Prenume;

GO
-- Demonstrarea functionalitatii
SELECT * FROM V_VanzariAngajat;

--View 5- Produse Ingrediente
GO
CREATE VIEW V_ProduseIngrediente AS
SELECT 
    p.Nume AS Produs,
    i.Nume AS Ingredient,
    pi.Cantitate,
    i.PretUnitar
FROM Produs p
JOIN ProdusIngrediente pi ON p.IDProdus = pi.IDProdus
JOIN Ingredient i ON pi.IDIngredient = i.IDIngredient;
GO
-- Demonstrarea functionalitatii
SELECT * FROM V_ProduseIngrediente;


--View 6- Comenzi Fara Rezervare
GO
CREATE VIEW V_ComenziFaraRezervare AS
SELECT 
    c.IDComanda,
    cl.Nume + ' ' + cl.Prenume AS NumeClient,
    c.DataComanda
FROM Comanda c
JOIN Client cl ON c.IDClient = cl.IDClient
WHERE c.IDRezervare IS NULL;
GO

-- Demonstrarea functionalitatii
-- In acest moment nu exista nicio comanda facuta fara rezervare, asa ca vom insera una manual
INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
VALUES (1, 2, NULL, GETDATE());
SELECT * FROM V_ComenziFaraRezervare;

--View 7- 
GO
CREATE VIEW V_StocuriScazute AS
SELECT 
    i.Nume AS Ingredient,
    si.CantitateDisponibila,
    si.UnitateMasura
FROM StocIngredient si
JOIN Ingredient i ON si.IDIngredient = i.IDIngredient
WHERE si.CantitateDisponibila < 200;
GO
-- Demonstrarea functionalitatii
-- In acest moment nu exista niciun ingredient cu cantitatea mai mica de 200 de grame, asa ca vom insera una manual
-- Inserare ingredient nou
INSERT INTO Ingredient (IDFurnizor, Nume, PretUnitar)
VALUES (1, 'Vanilie', 35.0);
-- Inserare stoc mic pentru ingredientul nou 
DECLARE @IDIngredientVanilie INT = SCOPE_IDENTITY();
INSERT INTO StocIngredient (IDIngredient, CantitateDisponibila, UnitateMasura)
VALUES (@IDIngredientVanilie, 150, 'grame');
SELECT * FROM V_StocuriScazute;


--Proceduri:

--Procedura 1: Creati o procedură care adauga un nou client doar daca nu exista deja unul cu același email
-- Crearea procedurii
IF OBJECT_ID('AdaugaClientDacaNuExista', 'P') IS NOT NULL
    DROP PROCEDURE AdaugaClientDacaNuExista;
GO
CREATE PROCEDURE AdaugaClientDacaNuExista
    @Nume NVARCHAR(100),
    @Prenume NVARCHAR(100),
    @Telefon NVARCHAR(20),
    @Email NVARCHAR(100)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Client WHERE Email = @Email)
        PRINT 'Clientul cu acest email exista deja.'
    ELSE
    BEGIN
        INSERT INTO Client (Nume, Prenume, Telefon, Email)
        VALUES (@Nume, @Prenume, @Telefon, @Email);
        PRINT 'Client adaugat cu succes.'
    END
END;
GO

-- Apelul si demonstrarea functionalitatii
EXEC AdaugaClientDacaNuExista 'Ion', 'Radu', '0722111444', 'ion.radu@email.com';
SELECT * FROM Client WHERE Email = 'ion.radu@email.com';

 
--Procedura 2: Creati o procedura care adauga un produs nou doar daca pretul este sub 10 lei
-- Crearea procedurii
IF OBJECT_ID('AdaugaProdusSub10Lei', 'P') IS NOT NULL
    DROP PROCEDURE AdaugaProdusSub10Lei;
GO
CREATE PROCEDURE AdaugaProdusSub10Lei
    @IDCategorie INT,
    @Nume NVARCHAR(100),
    @Pret DECIMAL(10,2)
AS
BEGIN
    IF @Pret >= 10
        PRINT 'Produsul nu poate fi adaugat. Pretul trebuie sa fie sub 10 lei.'
    ELSE
    BEGIN
        INSERT INTO Produs (IDCategorie, Nume, PretVanzare)
        VALUES (@IDCategorie, @Nume, @Pret);
        PRINT 'Produs adaugat cu succes.'
    END
END;
GO

-- Apelul si demonstrarea functionalitatii
EXEC AdaugaProdusSub10Lei 3, 'Ceai de menta', 8.5;
SELECT * FROM Produs WHERE Nume = 'Ceai de menta';


-- Procedura 3: Creati o procedura care adauga un angajat doar daca postul exista si inregistreaza salariul cu impozitele aferente
-- Crearea procedurii
IF OBJECT_ID('AdaugaAngajatCuSalariuSiImpozite', 'P') IS NOT NULL
    DROP PROCEDURE AdaugaAngajatCuSalariuSiImpozite;
GO

CREATE PROCEDURE AdaugaAngajatCuSalariuSiImpozite
    @IDCafenea INT,
    @IDPost INT,
    @Nume NVARCHAR(100),
    @Prenume NVARCHAR(100),
    @Email NVARCHAR(100),
    @Telefon NVARCHAR(20),
    @DataPlata DATE
AS
BEGIN
    DECLARE @SalariuBaza DECIMAL(10,2), @IDAngajat INT, @IDSalariu INT
    IF NOT EXISTS (SELECT 1 FROM PostAngajat WHERE IDPost = @IDPost)
    BEGIN
        PRINT 'Postul nu exista.';
        RETURN;
    END
    SELECT @SalariuBaza = SalariuBaza FROM PostAngajat WHERE IDPost = @IDPost;
    INSERT INTO Angajat (IDCafenea, IDPost, Nume, Prenume, Email, Telefon)
    VALUES (@IDCafenea, @IDPost, @Nume, @Prenume, @Email, @Telefon);
    SET @IDAngajat = SCOPE_IDENTITY();
    INSERT INTO SalariuAngajat (IDAngajat, Suma, DataPlata)
    VALUES (@IDAngajat, @SalariuBaza, @DataPlata);

    SET @IDSalariu = SCOPE_IDENTITY();
    INSERT INTO ImpozitSalariu (IDSalariu, IDImpozit, Valoare)
    SELECT 
        @IDSalariu,
        IDImpozit,
        ROUND(@SalariuBaza * Procent / 100, 2)
    FROM Impozit;

    PRINT 'Angajat, salariu si impozite adaugate cu succes.'
END;
GO
-- Apelul si demonstrarea functionalitatii
EXEC AdaugaAngajatCuSalariuSiImpozite 
    @IDCafenea = 1,
    @IDPost = 2,
    @Nume = 'Cojocaru',
    @Prenume = 'Iulia',
    @Email = 'iulia.cojocaru@cafenea.ro',
    @Telefon = '0777333444',
    @DataPlata = '2024-05-14';

SELECT * FROM Angajat WHERE Email = 'iulia.cojocaru@cafenea.ro';

--Procedura 4: Creati o procedura care adauga o recenzie doar daca scorul este >= 4 si clientul nu a mai lasat o recenzie in aceeasi zi
-- Crearea procedurii
IF OBJECT_ID('AdaugaRecenzieValidata', 'P') IS NOT NULL
    DROP PROCEDURE AdaugaRecenzieValidata;
GO
CREATE PROCEDURE AdaugaRecenzieValidata
    @IDCafenea INT,
    @IDClient INT,
    @Text NVARCHAR(1000),
    @Scor INT,
    @DataRecenzie DATE
AS
BEGIN
    IF @Scor < 4
        PRINT 'Recenzia nu a fost salvata. Scorul este prea mic.'
    ELSE IF EXISTS (
        SELECT 1 FROM Recenzie 
        WHERE IDClient = @IDClient AND DataRecenzie = @DataRecenzie
    )
        PRINT 'Clientul a lasat deja o recenzie în aceasta zi.'
    ELSE
    BEGIN
        INSERT INTO Recenzie (IDCafenea, IDClient, Text, Scor, DataRecenzie)
        VALUES (@IDCafenea, @IDClient, @Text, @Scor, @DataRecenzie);
        PRINT 'Recenzia a fost adaugata cu succes.'
    END
END;
GO

-- Apelul si demonstrarea functionalitatii
EXEC AdaugaRecenzieValidata 1, 1, 'Super cafea!', 5, '2024-05-13';
SELECT * FROM Recenzie WHERE IDClient = 1 AND DataRecenzie = '2024-05-13';


--Procedura 5: Creati o procedura care adauga o comanda doar daca angajatul a avut deja o alta comanda in ziua respectiva (activ)
-- Crearea procedurii
IF OBJECT_ID('AdaugaComandaDacaAngajatActiv', 'P') IS NOT NULL
    DROP PROCEDURE AdaugaComandaDacaAngajatActiv;
GO
CREATE PROCEDURE AdaugaComandaDacaAngajatActiv
    @IDClient INT,
    @IDAngajat INT,
    @IDRezervare INT = NULL,
    @DataComanda DATETIME
AS
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM Comanda 
        WHERE IDAngajat = @IDAngajat 
        AND CAST(DataComanda AS DATE) = CAST(@DataComanda AS DATE)
    )
        PRINT 'Angajatul nu a avut comenzi în aceasta zi. Nu este considerat activ.'
    ELSE
    BEGIN
        INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
        VALUES (@IDClient, @IDAngajat, @IDRezervare, @DataComanda);
        PRINT 'Comanda a fost înregistrata.'
    END
END;
GO

-- Apelul si demonstrarea funcționalitatii
EXEC AdaugaComandaDacaAngajatActiv 1, 1, NULL, '2024-04-25 15:45';
SELECT * FROM Comanda WHERE IDAngajat = 1 AND CAST(DataComanda AS DATE) = '2024-04-25';

--Procedura 6: Creati o procedura care afiseaza salariile si impozitele totale pentru un angajat dat dupa email
IF OBJECT_ID('AfisareSalariiSiImpozite', 'P') IS NOT NULL
    DROP PROCEDURE AfisareSalariiSiImpozite;
GO
CREATE PROCEDURE AfisareSalariiSiImpozite
    @Email NVARCHAR(100)
AS
BEGIN
    SELECT 
        A.Nume + ' ' + A.Prenume AS NumeAngajat,
        S.IDSalariu,
        S.Suma AS SalariuBrut,
        ISNULL(SUM(I.Valoare), 0) AS TotalImpozite
    FROM Angajat A
    INNER JOIN SalariuAngajat S ON A.IDAngajat = S.IDAngajat
    LEFT JOIN ImpozitSalariu I ON S.IDSalariu = I.IDSalariu
    WHERE A.Email = @Email
    GROUP BY A.Nume, A.Prenume, S.IDSalariu, S.Suma
END;
GO

-- Apelul si demonstrarea functionalitatii
EXEC AfisareSalariiSiImpozite 'andrei.popescu@cafenea.ro';


--Procedura 7: Creati o procedura care sterge o recenzie doar daca scorul este sub 3 si clientul nu are mai mult de 2 recenzii salvate
IF OBJECT_ID('StergeRecenzieSlaba', 'P') IS NOT NULL
    DROP PROCEDURE StergeRecenzieSlaba;
GO
CREATE PROCEDURE StergeRecenzieSlaba
    @IDRecenzie INT
AS
BEGIN
    DECLARE @IDClient INT;
    SELECT @IDClient = IDClient FROM Recenzie WHERE IDRecenzie = @IDRecenzie;

    IF EXISTS (
        SELECT 1 FROM Recenzie WHERE IDRecenzie = @IDRecenzie AND Scor < 3
    )
    BEGIN
        IF (SELECT COUNT(*) FROM Recenzie WHERE IDClient = @IDClient) <= 2
        BEGIN
            DELETE FROM Recenzie WHERE IDRecenzie = @IDRecenzie;
            PRINT 'Recenzia a fost stearsa.';
        END
        ELSE
            PRINT 'Clientul are prea multe recenzii. Nu se sterge.';
    END
    ELSE
        PRINT 'Recenzia nu are un scor suficient de mic pentru a fi stearsa.';
END;
GO

-- Apelul si demonstrarea functionalitatii
SELECT * FROM Recenzie WHERE IDRecenzie = 3;
EXEC StergeRecenzieSlaba 3;
SELECT * FROM Recenzie WHERE IDRecenzie = 3;

--Procedura 8: Creati o procedura care modifica adresa de mail unui client, doar daca noua adresa este diferita de cea existenta
-- Crearea procedurii
IF OBJECT_ID('ModificaAdresaEmailClient', 'P') IS NOT NULL
    DROP PROCEDURE ModificaAdresaEmailClient;
GO
CREATE PROCEDURE ModificaAdresaEmailClient
    @IDClient INT,
    @NouaAdresaEmail NVARCHAR(255)
AS
BEGIN
    DECLARE @AdresaEmailCurenta NVARCHAR(255);
    SELECT @AdresaEmailCurenta = Email FROM Client WHERE IDClient = @IDClient;

    IF @AdresaEmailCurenta = @NouaAdresaEmail
        PRINT 'Adresa este deja aceasta. Nu s-a efectuat nicio modificare.'
    ELSE
    BEGIN
        UPDATE Client SET Email = @NouaAdresaEmail WHERE IDClient = @IDClient;
        PRINT 'Adresa a fost actualizata.'
    END
END;
GO
-- Apelul si demonstrarea functionalitatii
SELECT Email FROM Client WHERE IDClient = 1;
EXEC ModificaAdresaEmailClient 1, 'elena.georgescu123@email.com';
SELECT Email FROM Client WHERE IDClient = 1;


--Procedura 9: Creati o procedura care afiseaza produsele dintr-o categorie specificata, ordonate descrescator dupa pret
-- Crearea procedurii
IF OBJECT_ID('AfiseazaProduseCategorie', 'P') IS NOT NULL
    DROP PROCEDURE AfiseazaProduseCategorie;
GO
CREATE PROCEDURE AfiseazaProduseCategorie
    @IDCategorie INT
AS
BEGIN
    SELECT Nume, PretVanzare
    FROM Produs
    WHERE IDCategorie = @IDCategorie
    ORDER BY PretVanzare DESC;
END;
GO
-- Apelul si demonstrarea functionalitatii
EXEC AfiseazaProduseCategorie 1;


--Procedura 10:Creati o procedura care sterge o rezervare doar daca ora este mai mica decat ora curenta si nu exista comenzi asociate
-- Crearea procedurii
IF OBJECT_ID('StergeRezervareDacaExpirata', 'P') IS NOT NULL
    DROP PROCEDURE StergeRezervareDacaExpirata;
GO
CREATE PROCEDURE StergeRezervareDacaExpirata
    @IDRezervare INT
AS
BEGIN
    DECLARE @Ora TIME, @Data DATE;
    SELECT @Ora = Ora, @Data = DataRezevare FROM Rezervare WHERE IDRezervare = @IDRezervare;

    IF EXISTS (
        SELECT 1 FROM Comanda WHERE IDRezervare = @IDRezervare
    )
        PRINT 'Exista comenzi asociate. Rezervarea nu poate fi stearsa.'
    ELSE IF @Data < GETDATE() OR (@Data = CAST(GETDATE() AS DATE) AND @Ora < CAST(GETDATE() AS TIME))
    BEGIN
        DELETE FROM Rezervare WHERE IDRezervare = @IDRezervare;
        PRINT 'Rezervare stearsa cu succes.';
    END
    ELSE
        PRINT 'Rezervarea este in viitor. Nu se poate sterge.';
END;
GO
-- Apelul si demonstrarea functionalitatii
-- In acest moment nu exista rezervari care sa nu aiba comenzi asociate, asa ca vom insera una manual
INSERT INTO Rezervare (IDClient, IDCafenea, DataRezevare, Ora)
VALUES (1, 1, '2024-05-10', '14:00');
SELECT * FROM Rezervare
WHERE DataRezevare = '2024-05-10' AND Ora = '14:00';
EXEC StergeRezervareDacaExpirata 4;
SELECT * FROM Rezervare WHERE IDRezervare = 4;


--Procedura 11: Creati o procedura care calculeaza si afiseaza totalul incasarilor zilnice din plati (grupat pe zi)
-- Crearea procedurii
IF OBJECT_ID('AfiseazaIncasariZilnice', 'P') IS NOT NULL
    DROP PROCEDURE AfiseazaIncasariZilnice;
GO
CREATE PROCEDURE AfiseazaIncasariZilnice
AS
BEGIN
    SELECT DataPlata, SUM(SumaTotala) AS TotalIncasari
    FROM Plata
    GROUP BY DataPlata
    ORDER BY DataPlata DESC;
END;
GO
-- Apelul si demonstrarea functionalitatii
EXEC AfiseazaIncasariZilnice;


--Procedura 12: Creati o procedura care returneaza angajatii care au procesat un numar minim de comenzi (primit ca parametru)
-- Crearea procedurii
IF OBJECT_ID('AngajatiCuMinimComenzi', 'P') IS NOT NULL
    DROP PROCEDURE AngajatiCuMinimComenzi;
GO
CREATE PROCEDURE AngajatiCuMinimComenzi
    @NumarMinim INT
AS
BEGIN
    SELECT A.Nume, A.Prenume, COUNT(C.IDComanda) AS NrComenzi
    FROM Angajat A
    JOIN Comanda C ON A.IDAngajat = C.IDAngajat
    GROUP BY A.Nume, A.Prenume
    HAVING COUNT(C.IDComanda) >= @NumarMinim
    ORDER BY NrComenzi DESC;
END;
GO

-- Apelul si demonstrarea functionalitatii
EXEC AngajatiCuMinimComenzi 2;


--Procedura 13: Creati o procedura care afiseaza pentru fiecare furnizor numarul total de echipamente livrate
-- Crearea procedurii
IF OBJECT_ID('NumarEchipamenteFurnizor', 'P') IS NOT NULL
    DROP PROCEDURE NumarEchipamenteFurnizor;
GO
CREATE PROCEDURE NumarEchipamenteFurnizor
AS
BEGIN
    SELECT F.Nume, COUNT(PI.IDIngredient) AS NumarEchipamente
    FROM Furnizor F
    JOIN Ingredient I ON F.IDFurnizor = I.IDFurnizor
    JOIN ProdusIngrediente PI ON I.IDIngredient = PI.IDIngredient
    GROUP BY F.Nume
END;
GO
-- Apelul si demonstrarea functionalitatii
EXEC NumarEchipamenteFurnizor;



--Triggere:

--Trigger 1: Creati un trigger care sa interzica stergerea unui produs daca acesta apare in vreo comanda
IF OBJECT_ID('trg_NuStergeProdusComandat', 'TR') IS NOT NULL
    DROP TRIGGER trg_NuStergeProdusComandat;
GO
CREATE TRIGGER trg_NuStergeProdusComandat
ON Produs
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1 
        FROM deleted d
        JOIN DetaliiComanda dc ON dc.IDProdus = d.IDProdus
    )
    BEGIN
        PRINT 'Nu se poate sterge produsul! Exista deja in comenzi.';
        RETURN;
    END

    DELETE FROM Produs WHERE IDProdus IN (SELECT IDProdus FROM deleted);
    PRINT 'Produs sters cu succes.';
END;
GO

-- Testare:
DELETE FROM Produs WHERE IDProdus = 1;


--Trigger 2: Creati un trigger care la inserarea unui produs ce contine ingrediente, scade automat cantitatea din stocul de ingrediente
IF OBJECT_ID('trg_ActualizeazaStocIngredient', 'TR') IS NOT NULL
    DROP TRIGGER trg_ActualizeazaStocIngredient;
GO
CREATE TRIGGER trg_ActualizeazaStocIngredient
ON DetaliiComanda
AFTER INSERT
AS
BEGIN
    UPDATE SI
    SET SI.CantitateDisponibila -= PI.Cantitate * i.Cantitate
    FROM inserted i
    JOIN ProdusIngrediente PI ON i.IDProdus = PI.IDProdus
    JOIN StocIngredient SI ON SI.IDIngredient = PI.IDIngredient
	 PRINT 'Ingredient folosit. Cantitatea din stoc a fost redusa.'
END;
GO

-- Testare:
SELECT SI.IDIngredient, SI.CantitateDisponibila
FROM StocIngredient SI
JOIN ProdusIngrediente PI ON SI.IDIngredient = PI.IDIngredient
WHERE PI.IDProdus = 1;

INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
VALUES (1, 1, 2, 10.5, 1.0);
SELECT SI.IDIngredient, SI.CantitateDisponibila
FROM StocIngredient SI
JOIN ProdusIngrediente PI ON SI.IDIngredient = PI.IDIngredient
WHERE PI.IDProdus = 1;


--Trigger 3: Creati un trigger care impiedica stergerea unei comenzi daca exista o plata asociata
IF OBJECT_ID('Trig_ProtectieStergereComandaPlatita', 'TR') IS NOT NULL
    DROP TRIGGER Trig_ProtectieStergereComandaPlatita;
GO
CREATE TRIGGER Trig_ProtectieStergereComandaPlatita
ON Comanda
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM deleted d
        JOIN Plata p ON p.IDComanda = d.IDComanda
    )
        PRINT 'Nu se poate sterge comanda deoarece exista o plata inregistrata.'
    ELSE
        DELETE FROM Comanda WHERE IDComanda IN (SELECT IDComanda FROM deleted)
END;
GO

--Testare:
DELETE FROM Comanda WHERE IDComanda = 1;


--Trigger 4: Creati un trigger care interzice unui client sa faca doua rezervari in aceeasi zi
IF OBJECT_ID('Trig_InterziceRezervareDubla', 'TR') IS NOT NULL
    DROP TRIGGER Trig_InterziceRezervareDubla;
GO
CREATE TRIGGER Trig_InterziceRezervareDubla
ON Rezervare
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Rezervare r ON i.IDClient = r.IDClient AND i.DataRezevare = r.DataRezevare
    )
        PRINT 'Clientul are deja o rezervare in aceeasi zi.'
    ELSE
        INSERT INTO Rezervare(IDClient, IDCafenea, DataRezevare, Ora)
        SELECT IDClient, IDCafenea, DataRezevare, Ora FROM inserted
END;
GO

--Testare:
INSERT INTO Rezervare(IDClient, IDCafenea, DataRezevare, Ora)
VALUES (1, 1, '2024-04-25', '18:00');


--Trigger 5: Creati un trigger care sterge automat toate detaliile unei comenzi daca comanda este stearsa
IF OBJECT_ID('trg_StergeDetaliiLaComanda', 'TR') IS NOT NULL
    DROP TRIGGER trg_StergeDetaliiLaComanda;
GO
CREATE TRIGGER trg_StergeDetaliiLaComanda
ON Comanda
AFTER DELETE
AS
BEGIN
    DELETE FROM DetaliiComanda
    WHERE IDComanda IN (SELECT IDComanda FROM deleted);
    PRINT 'Detaliile comenzii au fost sterse.';
END;
GO

-- Testare:
DELETE FROM Comanda WHERE IDComanda = 4;


--Trigger 6: Creati un trigger care afiseaza un mesaj daca textul unei recenzii are sub 10 caractere
IF OBJECT_ID('trg_AtentionareTextScurtRecenzie', 'TR') IS NOT NULL
    DROP TRIGGER trg_AtentionareTextScurtRecenzie;
GO
CREATE TRIGGER trg_AtentionareTextScurtRecenzie
ON Recenzie
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted WHERE LEN(Text) < 10
    )
        PRINT 'Atentie: Textul recenziei este foarte scurt si poate fi considerat irelevant.'
END;
GO

--Testare:
INSERT INTO Recenzie(IDCafenea, IDClient, Text, Scor, DataRecenzie)
VALUES (1, 2, 'Ok', 4, GETDATE());

-- Trigger 7: Nu permite plata sub totalul comenzii
IF OBJECT_ID('trg_VerificaSumaPlata', 'TR') IS NOT NULL
    DROP TRIGGER trg_VerificaSumaPlata;
GO
CREATE TRIGGER trg_VerificaSumaPlata
ON Plata
INSTEAD OF INSERT
AS
BEGIN
    DECLARE @IDComanda INT, @SumaPlata DECIMAL(10,2), @TotalProduse DECIMAL(10,2);
    SELECT TOP 1 @IDComanda = IDComanda, @SumaPlata = SumaTotala FROM inserted;

    SELECT @TotalProduse = SUM(Cantitate * PretUnitar)
    FROM DetaliiComanda
    WHERE IDComanda = @IDComanda;

    IF @SumaPlata < @TotalProduse
        PRINT 'Plata nu a fost acceptata. Suma este mai mica decat totalul produselor.';
    ELSE
        INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
        SELECT IDComanda, MetodaPlata, SumaTotala, DataPlata FROM inserted;
END;
GO

-- Testare:
INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
VALUES (3, 'Cash', 30.0, GETDATE());


-- Trigger 8: Atentionare ingredient scump
IF OBJECT_ID('trg_IngredientScump', 'TR') IS NOT NULL
    DROP TRIGGER trg_IngredientScump;
GO
CREATE TRIGGER trg_IngredientScump
ON Ingredient
AFTER INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE PretUnitar > 100)
        PRINT 'Atentie: Un ingredient are un pret mai mare de 100 lei.';
END;
GO

-- Testare:
INSERT INTO Ingredient (IDFurnizor, Nume, PretUnitar)
VALUES (1, 'Vanilie naturala', 150.0)

-- Trigger 9: Nu permite stergerea clientului cu comenzi
IF OBJECT_ID('trg_NuStergeClientCuComenzi', 'TR') IS NOT NULL
    DROP TRIGGER trg_NuStergeClientCuComenzi;
GO
CREATE TRIGGER trg_NuStergeClientCuComenzi
ON Client
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM deleted d
        JOIN Comanda c ON c.IDClient = d.IDClient
    )
        PRINT 'Clientul are comenzi inregistrate si nu poate fi sters.';
    ELSE
        DELETE FROM Client WHERE IDClient IN (SELECT IDClient FROM deleted);
END;
GO

-- Testare:
DELETE FROM Client WHERE IDClient = 1; 


-- Trigger 10: Avertizare actualizare stoc
IF OBJECT_ID('trg_ActualizareStocIngredient', 'TR') IS NOT NULL
    DROP TRIGGER trg_ActualizareStocIngredient;
GO
CREATE TRIGGER trg_ActualizareStocIngredient
ON StocIngredient
AFTER UPDATE
AS
BEGIN
    PRINT 'Stocul a fost actualizat.';
END;
GO

-- Testare:
UPDATE StocIngredient
SET CantitateDisponibila = 850
WHERE IDIngredient = 1;

-- Trigger 11: Actualizare automata a subtotalului
IF OBJECT_ID('trg_UpdateSubtotalDetalii', 'TR') IS NOT NULL
    DROP TRIGGER trg_UpdateSubtotalDetalii;
GO
CREATE TRIGGER trg_UpdateSubtotalDetalii
ON DetaliiComanda
AFTER UPDATE
AS
BEGIN
    PRINT 'Subtotalul a fost recalculat automat pe baza valorilor actualizate.';
    
END;
GO

-- Testare:
SELECT IDDetaliu, Cantitate, PretUnitar, subtotal FROM DetaliiComanda WHERE IDDetaliu = 1;
UPDATE DetaliiComanda
SET Cantitate = 3
WHERE IDDetaliu = 1;
SELECT IDDetaliu, Cantitate, PretUnitar, subtotal FROM DetaliiComanda WHERE IDDetaliu = 1;

-- Trigger 12: Avertizare la email duplicat in Angajat
IF OBJECT_ID('trg_EmailDuplicatAngajat', 'TR') IS NOT NULL
    DROP TRIGGER trg_EmailDuplicatAngajat;
GO
CREATE TRIGGER trg_EmailDuplicatAngajat
ON Angajat
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Angajat a ON i.Email = a.Email AND i.IDAngajat <> a.IDAngajat
    )
        PRINT 'Atentie: Emailul introdus exista deja in baza de date.';
END;
GO

-- Testare:
INSERT INTO Angajat (IDCafenea, IDPost, Nume, Prenume, Email, Telefon)
VALUES (1, 1, 'Test', 'Email', 'andrei.popescu@cafenea.ro', '0700000000');


--155 DE CERINTE
	--Interogari SELECT
		--Interogari SELECT cu join
		--1. Afisati numele clientilor care au comenzi achitate, data si suma totala a comenzii, alaturi de numele angajatului a procesat comanda
		SELECT 
			C.Nume + ' ' + C.Prenume AS NumeClient,
			Com.DataComanda,
			P.SumaTotala,
			A.Nume + ' ' + A.Prenume AS NumeAngajat
		FROM Comanda Com
		JOIN Client C ON Com.IDClient = C.IDClient
		JOIN Plata P ON Com.IDComanda = P.IDComanda
		JOIN Angajat A ON Com.IDAngajat = A.IDAngajat;

		--2. Afisati produsele care au ingredient asociate, categoria din care fac parte si numele furnizorului unuia dintre ingredientele sale.
		SELECT 
			P.Nume AS Produs,
			CP.Denumire AS Categorie,
			F.Nume AS Furnizor
		FROM Produs P
		JOIN CategorieProdus CP ON P.IDCategorie = CP.IDCategorie
		JOIN ProdusIngrediente PI ON P.IDProdus = PI.IDProdus
		JOIN Ingredient I ON PI.IDIngredient = I.IDIngredient
		JOIN Furnizor F ON I.IDFurnizor = F.IDFurnizor;

		--3. Afisati numele angajatilor care au procesat comenzi pentru care exista plata inregistrata, alaturi de metoda de plata si suma totala
		SELECT 
			A.Nume + ' ' + A.Prenume AS Angajat,
			Com.IDComanda,
			P.MetodaPlata,
			P.SumaTotala
		FROM Angajat A
		JOIN Comanda Com ON A.IDAngajat = Com.IDAngajat
		JOIN Plata P ON Com.IDComanda = P.IDComanda;

		--4.  Afisati toate comenzile care au cel putin un produs ce contine ingrediente si detalii despre furnizorul acestora.
		SELECT 
			Com.IDComanda,
			P.Nume AS Produs,
			I.Nume AS Ingredient,
			F.Nume AS Furnizor
		FROM Comanda Com
		JOIN DetaliiComanda DC ON Com.IDComanda = DC.IDComanda
		JOIN Produs P ON DC.IDProdus = P.IDProdus
		JOIN ProdusIngrediente PI ON P.IDProdus = PI.IDProdus
		JOIN Ingredient I ON PI.IDIngredient = I.IDIngredient
		JOIN Furnizor F ON I.IDFurnizor = F.IDFurnizor;

		--5. Afisati toate recenziile acordate de clienti, impreuna cu data uneia dintre comenzile acestora si numele produselor din acea comanda
		SELECT 
			R.Text,
			R.Scor,
			C.Nume + ' ' + C.Prenume AS Client,
			Co.DataComanda,
			P.Nume AS Produs
		FROM Recenzie R
		JOIN Client C ON R.IDClient = C.IDClient
		JOIN Comanda Co ON Co.IDClient = C.IDClient
		JOIN DetaliiComanda DC ON DC.IDComanda = Co.IDComanda
		JOIN Produs P ON DC.IDProdus = P.IDProdus;

		--6. Afisati numele fiecarui angajat, postul sau, suma ultimului salariu primit si valoarea totala a impozitelor aferente acelui salariu.
		WITH UltimulSalariu AS (
			SELECT *, ROW_NUMBER() OVER (PARTITION BY IDAngajat ORDER BY DataPlata DESC) AS rn
			FROM SalariuAngajat
		)
		SELECT 
			A.Nume + ' ' + A.Prenume AS Angajat,
			PA.Denumire AS Post,
			US.Suma AS Salariu,
			SUM(ISL.Valoare) AS TotalImpozite
		FROM Angajat A
		JOIN PostAngajat PA ON A.IDPost = PA.IDPost
		JOIN UltimulSalariu US ON A.IDAngajat = US.IDAngajat AND US.rn = 1
		LEFT JOIN ImpozitSalariu ISL ON US.IDSalariu = ISL.IDSalariu
		GROUP BY A.Nume, A.Prenume, PA.Denumire, US.Suma;

		--Interogari SELECT cu gruparea datelor
		--1.Afisati numarul total de comenzi plasate in fiecare zi.
		SELECT 
			CAST(DataComanda AS DATE) AS Data,
			COUNT(*) AS NumarComenzi
		FROM Comanda
		GROUP BY CAST(DataComanda AS DATE)
		ORDER BY Data;

		--2. Afisati suma totala platita de fiecare client.
		SELECT 
			C.Nume + ' ' + C.Prenume AS Client,
			SUM(P.SumaTotala) AS TotalPlatit
		FROM Client C
		JOIN Comanda Com ON C.IDClient = Com.IDClient
		JOIN Plata P ON Com.IDComanda = P.IDComanda
		GROUP BY C.Nume, C.Prenume
		ORDER BY TotalPlatit DESC;

		--3. Afisati pentru fiecare categorie de produs, numarul de produse disponibile.
		SELECT 
			CP.Denumire AS Categorie,
			COUNT(P.IDProdus) AS NumarProduse
		FROM CategorieProdus CP
		JOIN Produs P ON CP.IDCategorie = P.IDCategorie
		GROUP BY CP.Denumire;

		--4. Afisati pentru fiecare furnizor media preturilor ingredientelor furnizate.
		SELECT 
			F.Nume AS Furnizor,
			AVG(I.PretUnitar) AS PretMediu
		FROM Furnizor F
		JOIN Ingredient I ON F.IDFurnizor = I.IDFurnizor
		GROUP BY F.Nume;

		--5. Afisati numarul de recenzii primite de fiecare cafenea.
		SELECT 
			C.Nume AS Cafenea,
			COUNT(R.IDRecenzie) AS NumarRecenzii
		FROM Cafenea C
		JOIN Recenzie R ON C.IDCafenea = R.IDCafenea
		GROUP BY C.Nume;

		--6. Afisati pentru fiecare metoda de plata suma totala platita.
		SELECT 
			MetodaPlata,
			SUM(SumaTotala) AS TotalPlatit
		FROM Plata
		GROUP BY MetodaPlata;

		--Interogari SELECT cu filtrarea de grup

		INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
		VALUES 
		(1, 1, NULL, '2025-05-10 12:00'),
		(1, 1, NULL, '2025-05-11 13:30'),
		(2, 2, NULL, '2025-05-12 15:15'),
		(2, 2, NULL, '2025-05-13 16:00'),
		(2, 2, NULL, '2025-05-14 17:45');
		
		INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
		VALUES 
		(5, 1, 2, 10.5, 1.89),
		(6, 2, 1, 8.0, 1.20),
		(7, 1, 1, 10.5, 1.89),
		(8, 2, 2, 8.0, 1.20),
		(9, 1, 3, 10.5, 1.89);

		INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
		VALUES 
		(5, 'Card', 22.89, '2025-05-10'),
		(6, 'Cash', 9.20, '2025-05-11'),
		(7, 'Card', 12.39, '2025-05-12'),
		(8, 'Cash', 18.40, '2025-05-13'),
		(9, 'Card', 34.89, '2025-05-14');

		INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
		VALUES 
		(1, 1, NULL, '2025-05-15'),
		(1, 1, NULL, '2025-05-16'),
		(1, 1, NULL, '2025-05-17');

		INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
		VALUES 
		(10, 'Card', 130.00, '2025-05-15'),
		(11, 'Cash', 120.00, '2025-05-16'),
		(12, 'Card', 125.00, '2025-05-17');

		INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
		VALUES 
		(2, 2, NULL, '2025-05-18'),
		(2, 2, NULL, '2025-05-19');

		INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
		VALUES 
		(13, 'Card', 70.00, '2025-05-18'),
		(14, 'Cash', 65.00, '2025-05-19');

		INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
		VALUES 
		(9, 1, 5, 10.5, 1.89),
		(10, 2, 4, 12.0, 1.20),
		(11, 1, 3, 10.5, 1.89);

		INSERT INTO Ingredient (IDFurnizor, Nume, PretUnitar)
		VALUES 
		(1, 'Menta', 5.00),
		(1, 'Scortisoara', 4.50),
		(1, 'Ghimbir', 6.00),
		(1, 'Lamaie', 3.50),
		(1, 'Anason', 4.00);

		--1. Afișați angajații care au procesat mai mult de 2 comenzi.
		SELECT IDAngajat, COUNT(*) AS NrComenzi
		FROM Comanda
		GROUP BY IDAngajat
		HAVING COUNT(*) > 2;

		--2.Afișați clienții care au făcut cel puțin 3 comenzi.
		SELECT IDClient, COUNT(*) AS NrComenzi
		FROM Comanda
		GROUP BY IDClient
		HAVING COUNT(*) >= 3;

		--3. Afișați produsele care au fost comandate de mai mult de 2 ori.
		SELECT IDProdus, COUNT(*) AS NrComenzi
		FROM DetaliiComanda
		GROUP BY IDProdus
		HAVING COUNT(*) > 2;

		--4.Afișați angajații care au avut plăți procesate cu valoare totală mai mare de 300.
		SELECT IDAngajat, SUM(SumaTotala) AS TotalPlati
		FROM Comanda C
		JOIN Plata P ON C.IDComanda = P.IDComanda
		GROUP BY IDAngajat
		HAVING SUM(SumaTotala) > 300;

		--5.Afișați clienții care au plasat comenzi cu o valoare medie mai mare de 50.
		SELECT IDClient, AVG(SumaTotala) AS Medie
		FROM Comanda C
		JOIN Plata P ON C.IDComanda = P.IDComanda
		GROUP BY IDClient
		HAVING AVG(SumaTotala) > 50;

		--6.Afișați produsele cu un total de vânzări (fără taxe) mai mare de 100.
		SELECT IDProdus, SUM(subtotal) AS TotalVanzari
		FROM DetaliiComanda
		GROUP BY IDProdus
		HAVING SUM(subtotal) > 100;

		--7.Afișați furnizorii care au livrat mai mult de 3 ingrediente.
		SELECT IDFurnizor, COUNT(*) AS NrIngrediente
		FROM Ingredient
		GROUP BY IDFurnizor
		HAVING COUNT(*) > 3;

		--8.Afișați angajații care au procesat comenzi în cel puțin 2 zile diferite.
		SELECT IDAngajat, COUNT(DISTINCT CAST(DataComanda AS DATE)) AS ZileDistincte
		FROM Comanda
		GROUP BY IDAngajat
		HAVING COUNT(DISTINCT CAST(DataComanda AS DATE)) >= 2;

		--Interogari SELECT cu gruparea datelor filtrate

		--1.Afisati angajatii care au procesat comenzi doar in anul 2024 si numarul comenzilor
		SELECT IDAngajat, COUNT(*) AS NrComenzi
		FROM Comanda
		WHERE YEAR(DataComanda) = 2024
		GROUP BY IDAngajat;

		--2. Afisati produsele vandute in luna aprilie si cantitatea totala
		SELECT IDProdus, SUM(Cantitate) AS Total
		FROM DetaliiComanda DC
		JOIN Comanda C ON DC.IDComanda = C.IDComanda
		WHERE MONTH(C.DataComanda) = 4
		GROUP BY IDProdus;

		--3.Afisati angajatii care au primit salariu in ultimele doua luni si suma totala a salariilor
			-- Inserare salarii în ultimele 2 luni
			INSERT INTO SalariuAngajat (IDAngajat, Suma, DataPlata)
			VALUES 
				(1, 3000, '2025-04-15'),
				(2, 2700, '2025-04-20'),
				(3, 3100, '2025-05-10');

		SELECT IDAngajat, SUM(Suma) AS TotalSalariu
		FROM SalariuAngajat
		WHERE DataPlata >= DATEADD(MONTH, -2, GETDATE())
		GROUP BY IDAngajat;

		--4. Afisati clientii care au facut comenzi in zile de weekend si numarul comenzilor
		SELECT IDClient, COUNT(*) AS NrComenzi
		FROM Comanda
		WHERE DATEPART(WEEKDAY, DataComanda) IN (1, 7)
		GROUP BY IDClient;

		--5.Afisati produsele vandute intre 1 martie 2024 si 1 mai 2024 si valoarea totala

		SELECT IDProdus, SUM(subtotal + ValoareTaxa) AS Total
		FROM DetaliiComanda DC
		JOIN Comanda C ON DC.IDComanda = C.IDComanda
		WHERE C.DataComanda BETWEEN '2024-03-01' AND '2024-05-01'
		GROUP BY IDProdus;

		--6.Afisati pentru fiecare furnizor totalul livrarilor (ingredientelor) efectuate in comenzile procesate de angajatul cu ID = 1
		SELECT F.Nume AS Furnizor, SUM(PI.Cantitate) AS TotalLivrat
		FROM Comanda C
		JOIN DetaliiComanda DC ON C.IDComanda = DC.IDComanda
		JOIN Produs P ON DC.IDProdus = P.IDProdus
		JOIN ProdusIngrediente PI ON P.IDProdus = PI.IDProdus
		JOIN Ingredient I ON PI.IDIngredient = I.IDIngredient
		JOIN Furnizor F ON I.IDFurnizor = F.IDFurnizor
		WHERE C.IDAngajat = 1
		GROUP BY F.Nume;


		--Interogari SELECT cu operatori pe seturi de date

		--1. Afisati clientii care NU au plasat comenzi
		SELECT IDClient, Nume, Prenume
		FROM Client
		EXCEPT
		SELECT DISTINCT C.IDClient, C.Nume, C.Prenume
		FROM Comanda CO
		JOIN Client C ON CO.IDClient = C.IDClient;

		--2.Afisati angajatii care au procesat comenzi dar NU au introdus plati.
		INSERT INTO Angajat (IDCafenea, IDPost, Nume, Prenume, Email, Telefon)
		VALUES (1, 2, 'Enache', 'Raluca', 'raluca.enache@cafenea.ro', '0700123456');
		INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
		VALUES (2, 6, NULL, '2025-05-18');

		SELECT DISTINCT IDAngajat
		FROM Comanda
		EXCEPT
		SELECT DISTINCT C.IDAngajat
		FROM Comanda C
		JOIN Plata P ON C.IDComanda = P.IDComanda;

		--3.Afisati clientii care au facut recenzii dar NU au plasat comenz
		SELECT DISTINCT IDClient
		FROM Recenzie
		EXCEPT
		SELECT DISTINCT IDClient
		FROM Comanda;

		--4.Afisati produsele care NU au ingrediente asociate
		SELECT IDProdus, Nume
		FROM Produs
		EXCEPT
		SELECT DISTINCT P.IDProdus, P.Nume
		FROM Produs P
		JOIN ProdusIngrediente PI ON P.IDProdus = PI.IDProdus;

		--5.Afisati toate metodele de plata DISTINCTE si cele folosite doar o data
		-- Inseram o plata cu o metoda noua, folosita o singura data
		INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
		VALUES (11, 'Transfer', 45.00, '2025-05-17');

		SELECT MetodaPlata FROM Plata
		INTERSECT
		SELECT MetodaPlata FROM (
			SELECT MetodaPlata
			FROM Plata
			GROUP BY MetodaPlata
			HAVING COUNT(*) = 1
		) AS MP;

		--6.Afisati furnizorii care au livrat ingrediente ce au fost folosite in produse comandate
		SELECT DISTINCT f.IDFurnizor, f.Nume
		FROM Furnizor f
		INTERSECT
		SELECT DISTINCT f.IDFurnizor, f.Nume
		FROM Furnizor f
		JOIN Ingredient i ON f.IDFurnizor = i.IDFurnizor
		JOIN ProdusIngrediente pi ON i.IDIngredient = pi.IDIngredient
		JOIN DetaliiComanda dc ON dc.IDProdus = pi.IDProdus;


		--Interogari SELECT complexe combinate

		-- Inseram comenzi noi in 2024 pentru angajatul cu ID 1
		INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
		VALUES 
		(1, 1, NULL, '2024-03-01'),
		(2, 1, NULL, '2024-04-01'),
		(3, 1, NULL, '2024-05-01');

		-- Salvam ID-urile comenzilor
		DECLARE @IDCom1 INT = SCOPE_IDENTITY() - 2;
		DECLARE @IDCom2 INT = SCOPE_IDENTITY() - 1;
		DECLARE @IDCom3 INT = SCOPE_IDENTITY();

		-- Inseram plati corespunzatoare pentru a depasi 150 in total
		INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
		VALUES 
		(@IDCom1, 'Card', 60, '2024-03-01'),
		(@IDCom2, 'Cash', 55, '2024-04-01'),
		(@IDCom3, 'Card', 50, '2024-05-01');

		--1. Afisati pentru fiecare angajat care a procesat comenzi in anul 2024, numarul de comenzi si suma totala platita, doar daca suma totala depaseste 150.
		SELECT A.IDAngajat, COUNT(*) AS NrComenzi, SUM(P.SumaTotala) AS TotalPlati
		FROM Comanda C
		JOIN Plata P ON C.IDComanda = P.IDComanda
		JOIN Angajat A ON C.IDAngajat = A.IDAngajat
		WHERE YEAR(C.DataComanda) = 2024
		GROUP BY A.IDAngajat
		HAVING SUM(P.SumaTotala) > 150;

		--2.Afisati angajatii care au introdus comenzi dar nu au introdus nicio recenzie in aceeasi zi.
		SELECT DISTINCT C.IDAngajat
		FROM Comanda C
		WHERE CAST(C.DataComanda AS DATE) NOT IN (
			SELECT DISTINCT R.DataRecenzie
			FROM Recenzie R
		);


		--3.Afisati pentru fiecare client care a plasat comenzi, produsul cel mai scump comandat si suma totala achitata
		SELECT C.IDClient, MAX(D.PretUnitar) AS ProdusMaxPret, SUM(P.SumaTotala) AS TotalPlatit
		FROM Client C
		JOIN Comanda Com ON C.IDClient = Com.IDClient
		JOIN Plata P ON Com.IDComanda = P.IDComanda
		JOIN DetaliiComanda D ON Com.IDComanda = D.IDComanda
		GROUP BY C.IDClient;


		--4.Afisati produsele care au fost comandate de cel putin 2 ori si care nu au ingrediente asociate.
		SELECT IDProdus
		FROM DetaliiComanda
		GROUP BY IDProdus
		HAVING COUNT(*) >= 2
		EXCEPT
		SELECT DISTINCT PI.IDProdus
		FROM ProdusIngrediente PI;

		
		--5.Afisati pentru fiecare zi numarul comenzilor, valoarea totala a platilor si metoda de plata cea mai frecventa.
		SELECT 
			CAST(P.DataPlata AS DATE) AS Data,
			COUNT(C.IDComanda) AS NrComenzi,
			SUM(P.SumaTotala) AS Total,
			(SELECT TOP 1 MetodaPlata 
			 FROM Plata P2 
			 WHERE CAST(P2.DataPlata AS DATE) = CAST(P.DataPlata AS DATE)
			 GROUP BY MetodaPlata 
			 ORDER BY COUNT(*) DESC) AS MetodaFrecventa
		FROM Plata P
		JOIN Comanda C ON P.IDComanda = C.IDComanda
		GROUP BY CAST(P.DataPlata AS DATE);


		--6.Afisati clientii care au plasat comenzi si au acordat recenzii, dar numai daca scorul recenziilor este de minim 4.
		SELECT DISTINCT C.IDClient, C.Nume + ' ' + C.Prenume AS Nume
		FROM Client C
		JOIN Comanda Co ON C.IDClient = Co.IDClient
		JOIN Recenzie R ON C.IDClient = R.IDClient
		WHERE R.Scor >= 4;

		--7.Afisati pentru fiecare produs care a fost comandat, cantitatea totala vanduta, pretul mediu unitar si numarul total de comenzi in care a aparut, doar daca a fost vandut in mai mult de o comanda.
		SELECT 
			P.IDProdus,
			P.Nume AS Produs,
			SUM(DC.Cantitate) AS TotalCantitate,
			AVG(DC.PretUnitar) AS PretMediu,
			COUNT(DISTINCT DC.IDComanda) AS NrComenzi
		FROM Produs P
		JOIN DetaliiComanda DC ON P.IDProdus = DC.IDProdus
		GROUP BY P.IDProdus, P.Nume
		HAVING COUNT(DISTINCT DC.IDComanda) > 1;


		--8.Afisati angajatii care au procesat comenzi pentru clienti care au acordat cel putin doua recenzii si valoarea totala procesata pentru acei clienti.
		-- Clientul cu ID 3 primeste 2 recenzii
			INSERT INTO Recenzie (IDCafenea, IDClient, Text, Scor, DataRecenzie)
			VALUES 
			(1, 3, 'Excelent!', 5, '2024-04-01'),
			(1, 3, 'Foarte bun!', 4, '2024-05-01');

			-- Comenzi pentru clientul 3, procesate de angajatul 2
			INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
			VALUES 
			(3, 2, NULL, '2024-04-10'),
			(3, 2, NULL, '2024-04-15');

			-- Salvam ID-urile
			DECLARE @IDCom4 INT = SCOPE_IDENTITY() - 1;
			DECLARE @IDCom5 INT = SCOPE_IDENTITY();

			-- Plati pentru comenzile respective
			INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
			VALUES 
			(@IDCom4, 'Card', 40, '2024-04-10'),
			(@IDCom5, 'Cash', 35, '2024-04-15');
		SELECT 
			A.IDAngajat,
			A.Nume + ' ' + A.Prenume AS Angajat,
			SUM(P.SumaTotala) AS TotalProcesat
		FROM Angajat A
		JOIN Comanda C ON A.IDAngajat = C.IDAngajat
		JOIN Plata P ON C.IDComanda = P.IDComanda
		WHERE C.IDClient IN (
			SELECT IDClient
			FROM Recenzie
			GROUP BY IDClient
			HAVING COUNT(*) >= 2
		)
		GROUP BY A.IDAngajat, A.Nume, A.Prenume;

	--INSERT-URI
	
		--1. Adaugati un client nou cu informatii complete
		INSERT INTO Client (Nume, Prenume, Telefon, Email)
		VALUES ('Marin', 'Alexandru', '0723123456', 'alex.marin@email.com');
		SELECT * FROM Client WHERE Email = 'alex.marin@email.com';

		--2. Adaugati un produs nou cu pret sub 10 lei intr-o categorie existenta
		INSERT INTO Produs (IDCategorie, Nume, PretVanzare)
		VALUES (2, 'Apa plata 0.5L', 6.5);
		SELECT * FROM Produs WHERE Nume = 'Apa plata 0.5L';

		--3. Adaugati un furnizor nou cu toate datele
		INSERT INTO Furnizor (Nume, Contact, Adresa)
		VALUES ('CafeDepot', '0733111000', 'Str. Brazilor nr. 12');
		SELECT * FROM Furnizor WHERE Nume = 'CafeDepot';

		--4. Adaugati un ingredient nou livrat de furnizorul adaugat anterior
		DECLARE @idf INT = (SELECT IDFurnizor FROM Furnizor WHERE Nume = 'CafeDepot');
		INSERT INTO Ingredient (IDFurnizor, Nume, PretUnitar)
		VALUES (@idf, 'Lapte vegetal', 18.0);
		SELECT * FROM Ingredient WHERE IDFurnizor = @idf;

		--5. Adaugati un post nou de angajat
		INSERT INTO PostAngajat (Denumire, SalariuBaza)
		VALUES ('Ajutor barista', 2300);
		SELECT * FROM PostAngajat WHERE Denumire = 'Ajutor barista';

		--6. Adaugati o recenzie pozitiva de la clientul cu ID 2
		INSERT INTO Recenzie (IDCafenea, IDClient, Text, Scor, DataRecenzie)
		VALUES (1, 2, 'Servicii excelente, cafea buna!', 5, '2025-05-16');
		SELECT * FROM Recenzie WHERE IDClient = 2 AND Scor = 5;

		--7. Adaugati o rezervare pentru clientul 3 pentru ora 17
		INSERT INTO Rezervare (IDClient, IDCafenea, DataRezevare, Ora)
		VALUES (3, 1, '2025-05-18', '17:00');
		SELECT * FROM Rezervare WHERE IDClient = 3;

		--8. Adaugati o comanda pentru clientul 3 si angajatul 2
		INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
		VALUES (3, 2, NULL, '2025-05-16');
		SELECT * FROM Comanda WHERE IDClient = 3;

		--9. Asociati produsul 1 si 2 la comanda de mai sus
		INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
		VALUES 
		((SELECT MAX(IDComanda) FROM Comanda), 1, 1, 10.5, 1.89),
		((SELECT MAX(IDComanda) FROM Comanda), 2, 2, 8.0, 1.20);
		SELECT * FROM DetaliiComanda WHERE IDComanda = (SELECT MAX(IDComanda) FROM Comanda);

		--10. Inregistrati plata pentru comanda anterioara
		INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
		VALUES ((SELECT MAX(IDComanda) FROM Comanda), 'Cash', 29.49, '2025-05-16');
		SELECT * FROM Plata WHERE IDComanda = (SELECT MAX(IDComanda) FROM Comanda);

		--11. Adaugati o noua categorie de produse
		INSERT INTO CategorieProdus (Denumire)
		VALUES ('Suplimente naturale');
		SELECT * FROM CategorieProdus WHERE Denumire = 'Suplimente naturale';

		--12. Adaugati un produs in noua categorie cu pret sub 10 lei
		INSERT INTO Produs (IDCategorie, Nume, PretVanzare)
		VALUES ((SELECT IDCategorie FROM CategorieProdus WHERE Denumire = 'Suplimente naturale'), 'Ceai detoxifiant', 9.9);
		SELECT * FROM Produs WHERE Nume = 'Ceai detoxifiant';

		--13. Adaugati un ingredient pentru produsul nou creat
		INSERT INTO ProdusIngrediente (IDProdus, IDIngredient, Cantitate)
		VALUES ((SELECT MAX(IDProdus) FROM Produs), 1, 15);
		SELECT * FROM ProdusIngrediente WHERE IDProdus = (SELECT MAX(IDProdus) FROM Produs);

		--14. Adaugati un angajat nou si atribuiti un post existent
		INSERT INTO Angajat (IDCafenea, IDPost, Nume, Prenume, Email, Telefon)
		VALUES (1, 1, 'Gheorghe', 'Irina', 'irina.gheorghe@cafenea.ro', '0766777888');
		SELECT * FROM Angajat WHERE Email = 'irina.gheorghe@cafenea.ro';

		--15. Atribuiti un salariu angajatului adaugat anterior
		DECLARE @IDAng INT = (SELECT MAX(IDAngajat) FROM Angajat);
		INSERT INTO SalariuAngajat (IDAngajat, Suma, DataPlata)
		VALUES (@IDAng, 2500, '2025-05-16');
		SELECT * FROM SalariuAngajat WHERE IDAngajat = @IDAng;

		--16. Adaugati un impozit nou de tip "Sanatate"
		INSERT INTO Impozit (Denumire, Procent)
		VALUES ('Sanatate', 8.5);
		SELECT * FROM Impozit WHERE Denumire = 'Sanatate';

		--17. Asociati impozitul de tip "Sanatate" la salariul angajatului anterior
		DECLARE @IDSalariu INT = (SELECT TOP 1 IDSalariu FROM SalariuAngajat ORDER BY IDSalariu DESC);
		DECLARE @IDImpozit INT = (SELECT IDImpozit FROM Impozit WHERE Denumire = 'Sanatate');
		DECLARE @Suma DECIMAL(10,2) = (SELECT Suma FROM SalariuAngajat WHERE IDSalariu = @IDSalariu);
		INSERT INTO ImpozitSalariu (IDSalariu, IDImpozit, Valoare)
		VALUES (@IDSalariu, @IDImpozit, @Suma * 8.5 / 100);
		SELECT * FROM ImpozitSalariu WHERE IDSalariu = @IDSalariu;

		--18. Introduceti o rezervare pentru clientul 1 la ora 15:00 in data de 10 iunie 2025
		INSERT INTO Rezervare (IDClient, IDCafenea, DataRezevare, Ora)
		VALUES (1, 1, '2025-06-10', '15:00');
		SELECT * FROM Rezervare WHERE IDClient = 1 AND DataRezevare = '2025-06-10';

		--19. Adaugati o recenzie pentru clientul 1, cu scor 5 si comentariu
		INSERT INTO Recenzie (IDCafenea, IDClient, Text, Scor, DataRecenzie)
		VALUES (1, 1, 'Experienta excelenta, recomand!', 5, GETDATE());
		SELECT * FROM Recenzie WHERE IDClient = 1 ORDER BY DataRecenzie DESC;

		--20. Inregistrati o comanda pentru clientul 1 si angajatul 1, legata de rezervarea cu ID 1
		INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
		VALUES (1, 1, 1, GETDATE());
		SELECT * FROM Comanda WHERE IDClient = 1 ORDER BY DataComanda DESC;

		--21. Adaugati o noua recenzie pentru cafeneaua 1 de catre clientul 2, cu un scor si un text semnificativ
		INSERT INTO Recenzie (IDCafenea, IDClient, Text, Scor, DataRecenzie)
		VALUES (1, 2, 'Cafea excelenta, atmosfera relaxanta!', 5, '2025-05-16');
		SELECT * FROM Recenzie WHERE IDClient = 2;

		--22. Adaugati un nou produs cu pret si categorie existente
		INSERT INTO Produs (IDCategorie, Nume, PretVanzare)
		VALUES (1, 'Cafea cu gheata', 11.5);
		SELECT * FROM Produs WHERE Nume = 'Cafea cu gheata';

		--23. Asociati produsul nou adaugat cu doua ingrediente existente
		INSERT INTO ProdusIngrediente (IDProdus, IDIngredient, Cantitate)
		VALUES 
		((SELECT MAX(IDProdus) FROM Produs), 1, 50),
		((SELECT MAX(IDProdus) FROM Produs), 2, 20);
		SELECT * FROM ProdusIngrediente WHERE IDProdus = (SELECT MAX(IDProdus) FROM Produs);

		--24. Adaugati o noua rezervare pentru clientul 3 la cafeneaua 1 la ora 15
		INSERT INTO Rezervare (IDClient, IDCafenea, DataRezevare, Ora)
		VALUES (3, 1, '2025-05-18', '15:00');
		SELECT * FROM Rezervare WHERE IDClient = 3;

		--25. Introduceti o comanda pentru clientul 3 fara rezervare
		INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
		VALUES (3, 2, NULL, '2025-05-16');
		SELECT * FROM Comanda WHERE IDClient = 3;

		--26. Asociati comenzii de mai sus doua produse existente
		INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
		VALUES 
		((SELECT MAX(IDComanda) FROM Comanda), 1, 2, 10.5, 1.89),
		((SELECT MAX(IDComanda) FROM Comanda), 2, 1, 8.0, 1.2);
		SELECT * FROM DetaliiComanda WHERE IDComanda = (SELECT MAX(IDComanda) FROM Comanda);

		--27. Inregistrati o plata pentru comanda adaugata anterior
		INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
		VALUES ((SELECT MAX(IDComanda) FROM Comanda), 'Card', 32.49, '2025-05-16');
		SELECT * FROM Plata WHERE IDComanda = (SELECT MAX(IDComanda) FROM Comanda);

		--28. Adaugati un nou angajat pe postul de barista cu toate datele complete
		INSERT INTO Angajat (IDCafenea, IDPost, Nume, Prenume, Email, Telefon)
		VALUES (1, 1, 'Voicu', 'Alina', 'alina.voicu@cafenea.ro', '0777111222');
		SELECT * FROM Angajat WHERE Email = 'alina.voicu@cafenea.ro';

		--29. Atribuiti un salariu angajatului adaugat si inregistrati impozitele
		DECLARE @IDAng2 INT = (SELECT MAX(IDAngajat) FROM Angajat);
		INSERT INTO SalariuAngajat (IDAngajat, Suma, DataPlata)
		VALUES (@IDAng2, 2600, '2025-05-16');
		DECLARE @IDSal INT = SCOPE_IDENTITY();
		INSERT INTO ImpozitSalariu (IDSalariu, IDImpozit, Valoare)
		SELECT @IDSal, IDImpozit, ROUND(Procent * 2600 / 100, 2)
		FROM Impozit;
		SELECT * FROM SalariuAngajat WHERE IDAngajat = @IDAng2;

		--30. Adaugati un nou furnizor si ingredient asociat
		INSERT INTO Furnizor (Nume, Contact, Adresa)
		VALUES ('FreshBeans', '0744000000', 'Str. Espresso 7');
		DECLARE @IDFurn INT = SCOPE_IDENTITY();
		INSERT INTO Ingredient (IDFurnizor, Nume, PretUnitar)
		VALUES (@IDFurn, 'Cacao pudra', 25.0);
		SELECT * FROM Ingredient WHERE IDFurnizor = @IDFurn;

	--UPDATE-uri
		--1. Modificati adresa cafenelei principale cu o locatie noua.
		SELECT * FROM Cafenea WHERE IDCafenea = 1;
		UPDATE Cafenea SET Adresa = 'Strada Universitatii nr. 10, Bucuresti' WHERE IDCafenea = 1;
		SELECT * FROM Cafenea WHERE IDCafenea = 1;

		--2. Actualizati salariul angajatului cu ID-ul 1, crescandu-l cu 500 de lei.
		SELECT * FROM SalariuAngajat WHERE IDAngajat = 1;
		UPDATE SalariuAngajat SET Suma = Suma + 500 WHERE IDAngajat = 1;
		SELECT * FROM SalariuAngajat WHERE IDAngajat = 1;

		--3. Schimbati denumirea postului cu ID-ul 2 in „Manager de locatie”.
		SELECT * FROM PostAngajat WHERE IDPost = 2;
		UPDATE PostAngajat SET Denumire = 'Manager de locatie' WHERE IDPost = 2;
		SELECT * FROM PostAngajat WHERE IDPost = 2;

		--4. Reduceti pretul produselor din categoria „Deserturi” cu 10%.
		SELECT * FROM Produs WHERE IDCategorie = (SELECT IDCategorie FROM CategorieProdus WHERE Denumire = 'Desert');
		UPDATE Produs SET PretVanzare = PretVanzare * 0.9 WHERE IDCategorie = (SELECT IDCategorie FROM CategorieProdus WHERE Denumire = 'Desert');
		SELECT * FROM Produs WHERE IDCategorie = (SELECT IDCategorie FROM CategorieProdus WHERE Denumire = 'Desert');

		--5. Actualizati numarul de telefon al clientului cu ID-ul 5.
		SELECT * FROM Client WHERE IDClient = 5;
		UPDATE Client SET Telefon = '0712345678' WHERE IDClient = 5;
		SELECT * FROM Client WHERE IDClient = 5;

		--6. Modificati scorul recenziei cu ID-ul 3 la valoarea maxima (5).
		SELECT * FROM Recenzie WHERE IDRecenzie = 3;
		UPDATE Recenzie SET Scor = 5 WHERE IDRecenzie = 3;
		SELECT * FROM Recenzie WHERE IDRecenzie = 3;

		--7. Schimbati metoda de plata pentru plata cu ID-ul 4 in „Transfer bancar”.
		SELECT * FROM Plata WHERE IDPlata = 4;
		UPDATE Plata SET MetodaPlata = 'Transfer bancar' WHERE IDPlata = 4;
		SELECT * FROM Plata WHERE IDPlata = 4;

		--8. Cresteti cu 100 grame stocul ingredientului cu ID-ul 2.
		SELECT * FROM StocIngredient WHERE IDIngredient = 2;
		UPDATE StocIngredient SET CantitateDisponibila = CantitateDisponibila + 100 WHERE IDIngredient = 2;
		SELECT * FROM StocIngredient WHERE IDIngredient = 2;

		--9. Actualizati adresa furnizorului cu ID-ul 1.
		SELECT * FROM Furnizor WHERE IDFurnizor = 1;
		UPDATE Furnizor SET Adresa = 'Strada Noua 45, Bucuresti' WHERE IDFurnizor = 1;
		SELECT * FROM Furnizor WHERE IDFurnizor = 1;

		--10. Actualizati procentul impozitului cu denumirea „CAS” la 30%.
		SELECT * FROM Impozit WHERE Denumire = 'CAS';
		UPDATE Impozit SET Procent = 30 WHERE Denumire = 'CAS';
		SELECT * FROM Impozit WHERE Denumire = 'CAS';

		--11. schimbati denumirea categoriei cu ID-ul 2 in „Bauturi Racoritoare”
		SELECT * FROM CategorieProdus WHERE IDCategorie = 2;
		UPDATE CategorieProdus SET Denumire = 'Bauturi Racoritoare' WHERE IDCategorie = 2;
		SELECT * FROM CategorieProdus WHERE IDCategorie = 2;

		--12. actualizati data platii pentru salariul cu ID-ul 3 la data curenta
		SELECT * FROM SalariuAngajat WHERE IDSalariu = 3;
		UPDATE SalariuAngajat SET DataPlata = CAST(GETDATE() AS DATE) WHERE IDSalariu = 3;
		SELECT * FROM SalariuAngajat WHERE IDSalariu = 3;

		--13. setati cantitatea disponibila a ingredientului cu ID-ul 2 la 0
		SELECT * FROM StocIngredient WHERE IDIngredient = 2;
		UPDATE StocIngredient SET CantitateDisponibila = 0 WHERE IDIngredient = 2;
		SELECT * FROM StocIngredient WHERE IDIngredient = 2;

		--14. cresteti cu 15% valoarea taxei pentru toate produsele
		SELECT * FROM TaxaProdus;
		UPDATE TaxaProdus SET ValoarePct = ROUND(ValoarePct * 1.15, 2);
		SELECT * FROM TaxaProdus;

		--15. modificati prenumele angajatului cu ID-ul 2
		SELECT * FROM Angajat WHERE IDAngajat = 2;
		UPDATE Angajat SET Prenume = 'Andreea' WHERE IDAngajat = 2;
		SELECT * FROM Angajat WHERE IDAngajat = 2;

		--16. actualizati adresa clientului cu ID-ul 4
		SELECT * FROM Client WHERE IDClient = 4;
		UPDATE Client SET Telefon = '0745123987' WHERE IDClient = 4;
		SELECT * FROM Client WHERE IDClient = 4;

		--17. schimbati telefonul furnizorului cu ID-ul 3
		SELECT * FROM Furnizor WHERE IDFurnizor = 3;
		UPDATE Furnizor SET Contact = '0742000111' WHERE IDFurnizor = 3;
		SELECT * FROM Furnizor WHERE IDFurnizor = 3;

		--18. reduceti pretul tuturor produselor cu peste 10 de lei cu 5 lei
		SELECT * FROM Produs WHERE PretVanzare > 10;
		UPDATE Produs SET PretVanzare = PretVanzare - 5 WHERE PretVanzare > 10;
		SELECT * FROM Produs WHERE PretVanzare > 5;

		--19. modificati denumirea produsului cu ID-ul 1 in „Espresso Clasic”
		SELECT * FROM Produs WHERE IDProdus = 1;
		UPDATE Produs SET Nume = 'Espresso Clasic' WHERE IDProdus = 1;
		SELECT * FROM Produs WHERE IDProdus = 1;

		--20. cresteti salariul tuturor angajatilor cu 10%
		SELECT * FROM SalariuAngajat;
		UPDATE SalariuAngajat SET Suma = ROUND(Suma * 1.1, 2);
		SELECT * FROM SalariuAngajat;

		--21. actualizati emailul clientului cu ID-ul 3
		SELECT * FROM Client WHERE IDClient = 3;
		UPDATE Client SET Email = 'client3@nouemail.ro' WHERE IDClient = 3;
		SELECT * FROM Client WHERE IDClient = 3;

		--22. cresteti cu 2% valoarea tuturor taxelor produselor
		SELECT * FROM TaxaProdus;
		UPDATE TaxaProdus SET ValoarePct = ROUND(ValoarePct * 1.02, 2);
		SELECT * FROM TaxaProdus;

		--23. setati pretul la 0 pentru produsele fara categorie
		-- Inserare produse fara categorie 
		INSERT INTO Produs (IDCategorie, Nume, PretVanzare)
		VALUES 
		(NULL, 'Produs Fara Categorie 1', 15.0),
		(NULL, 'Produs Fara Categorie 2', 20.5);

		SELECT * FROM Produs WHERE IDCategorie IS NULL;
		UPDATE Produs SET PretVanzare = 0 WHERE IDCategorie IS NULL;
		SELECT * FROM Produs WHERE IDCategorie IS NULL;

		--24. mariti cu 50 grame cantitatea disponibila pentru ingredientul cu ID-ul 2
		SELECT * FROM StocIngredient WHERE IDIngredient = 2;
		UPDATE StocIngredient SET CantitateDisponibila = CantitateDisponibila + 50 WHERE IDIngredient = 2;
		SELECT * FROM StocIngredient WHERE IDIngredient = 2;

		--25. modificati telefonul angajatului cu ID-ul 2
		SELECT * FROM Angajat WHERE IDAngajat = 2;
		UPDATE Angajat SET Telefon = '0730111222' WHERE IDAngajat = 2;
		SELECT * FROM Angajat WHERE IDAngajat = 2;

		--26. setati scorul recenziilor mai vechi de 1 an la 3
		SELECT * FROM Recenzie WHERE DataRecenzie < DATEADD(YEAR, -1, GETDATE());
		UPDATE Recenzie SET Scor = 3 WHERE DataRecenzie < DATEADD(YEAR, -1, GETDATE());
		SELECT * FROM Recenzie WHERE DataRecenzie < DATEADD(YEAR, -1, GETDATE());

		--27. actualizati suma salariului pentru angajatul cu ID-ul 1 la o valoare fixa
		SELECT * FROM SalariuAngajat WHERE IDAngajat = 1;
		UPDATE SalariuAngajat SET Suma = 3500 WHERE IDAngajat = 1;
		SELECT * FROM SalariuAngajat WHERE IDAngajat = 1;

		--28. schimbati metoda de plata in „Transfer” pentru toate platile efectuate in mai 2025
		SELECT * FROM Plata WHERE MONTH(DataPlata) = 5 AND YEAR(DataPlata) = 2025;
		UPDATE Plata SET MetodaPlata = 'Transfer' WHERE MONTH(DataPlata) = 5 AND YEAR(DataPlata) = 2025;
		SELECT * FROM Plata WHERE MONTH(DataPlata) = 5 AND YEAR(DataPlata) = 2025;

		--29. modificati prenumele clientului cu ID-ul 4
		SELECT * FROM Client WHERE IDClient = 4;
		UPDATE Client SET Prenume = 'Cristina' WHERE IDClient = 4;
		SELECT * FROM Client WHERE IDClient = 4;

		--30. mariti pretul produselor din categoria 3 cu 3 lei
		SELECT * FROM Produs WHERE IDCategorie = 3;
		UPDATE Produs SET PretVanzare = PretVanzare + 3 WHERE IDCategorie = 3;
		SELECT * FROM Produs WHERE IDCategorie = 3;

	--DELETE-uri
		-- 1. Stergeti comenzile plasate de clientii care au acordat recenzii cu scor egal 3
		BEGIN TRAN;
		SELECT * FROM Comanda WHERE IDClient IN (
			SELECT DISTINCT IDClient FROM Recenzie WHERE Scor = 3
		);
		DELETE FROM DetaliiComanda WHERE IDComanda IN (
			SELECT IDComanda FROM Comanda WHERE IDClient IN (
				SELECT DISTINCT IDClient FROM Recenzie WHERE Scor = 3
			)
		);
		DELETE FROM Plata WHERE IDComanda IN (
			SELECT IDComanda FROM Comanda WHERE IDClient IN (
				SELECT DISTINCT IDClient FROM Recenzie WHERE Scor = 3
			)
		);
		DELETE FROM Comanda WHERE IDClient IN (
			SELECT DISTINCT IDClient FROM Recenzie WHERE Scor = 3
		);
		SELECT * FROM Comanda WHERE IDClient IN (
			SELECT DISTINCT IDClient FROM Recenzie WHERE Scor = 3
		);
		ROLLBACK;

		-- 2. Stergeti recenziile acordate de clientul cu ID-ul 5
		BEGIN TRAN;
		SELECT * FROM Recenzie WHERE IDClient = 5;
		DELETE FROM Recenzie WHERE IDClient = 5;
		SELECT * FROM Recenzie WHERE IDClient = 5;
		ROLLBACK;

		-- 3. Stergeti rezervarile care nu au asociata nicio comanda
		BEGIN TRAN;
		SELECT * FROM Rezervare WHERE IDRezervare NOT IN (
			SELECT DISTINCT IDRezervare FROM Comanda WHERE IDRezervare IS NOT NULL
		);
		DELETE FROM Rezervare WHERE IDRezervare NOT IN (
			SELECT DISTINCT IDRezervare FROM Comanda WHERE IDRezervare IS NOT NULL
		);
		SELECT * FROM Rezervare WHERE IDRezervare NOT IN (
			SELECT DISTINCT IDRezervare FROM Comanda WHERE IDRezervare IS NOT NULL
		);
		ROLLBACK;

		-- 4. Stergeti taxele produselor care nu au fost vandute
		BEGIN TRAN;
		SELECT * FROM TaxaProdus WHERE IDProdus NOT IN (
			SELECT DISTINCT IDProdus FROM DetaliiComanda
		);
		DELETE FROM TaxaProdus WHERE IDProdus NOT IN (
			SELECT DISTINCT IDProdus FROM DetaliiComanda
		);
		SELECT * FROM TaxaProdus WHERE IDProdus NOT IN (
			SELECT DISTINCT IDProdus FROM DetaliiComanda
		);
		ROLLBACK;

		-- 5. Stergeti ingredientele care nu sunt asociate niciunui produs
			BEGIN TRAN;
		BEGIN TRY
			-- Stergem doar ingredientele complet neutilizate (nici in produse, nici in stoc)
			DELETE FROM Ingredient
			WHERE IDIngredient NOT IN (SELECT DISTINCT IDIngredient FROM ProdusIngrediente)
			  AND IDIngredient NOT IN (SELECT DISTINCT IDIngredient FROM StocIngredient);

			COMMIT;
			PRINT 'Ingredientele neutilizate au fost sterse.';
		END TRY
		BEGIN CATCH
			ROLLBACK;
			PRINT 'Eroare la stergerea ingredientelor.';
		END CATCH;

		-- Testare:
		SELECT * FROM Ingredient
		WHERE IDIngredient NOT IN (SELECT DISTINCT IDIngredient FROM ProdusIngrediente)
		  AND IDIngredient NOT IN (SELECT DISTINCT IDIngredient FROM StocIngredient);
		GO

		-- 6. Stergeti platile realizate prin metoda 'Cash'
		BEGIN TRAN;
		SELECT * FROM Plata WHERE MetodaPlata = 'Cash';
		DELETE FROM Plata WHERE MetodaPlata = 'Cash';
		SELECT * FROM Plata WHERE MetodaPlata = 'Cash';
		ROLLBACK;
		
		-- 7. Stergeti comenzile care nu au fost platite
		BEGIN TRAN;
		SELECT * FROM Comanda WHERE IDComanda NOT IN (
			SELECT DISTINCT IDComanda FROM Plata
		);
		DELETE FROM DetaliiComanda WHERE IDComanda IN (
			SELECT IDComanda FROM Comanda WHERE IDComanda NOT IN (
				SELECT DISTINCT IDComanda FROM Plata
			)
		);
		DELETE FROM Comanda WHERE IDComanda NOT IN (
			SELECT DISTINCT IDComanda FROM Plata
		);
		SELECT * FROM Comanda WHERE IDComanda NOT IN (
			SELECT DISTINCT IDComanda FROM Plata
		);
		ROLLBACK;

		-- 8. Stergeti comenzile platite cu suma sub 15 lei, impreuna cu platile si detaliile lor
		BEGIN TRAN;
		SELECT C.IDComanda, P.SumaTotala
		FROM Comanda C
		JOIN Plata P ON C.IDComanda = P.IDComanda
		JOIN DetaliiComanda DC ON DC.IDComanda = C.IDComanda
		WHERE P.SumaTotala < 15;

		DELETE DC
		FROM DetaliiComanda DC
		JOIN Comanda C ON DC.IDComanda = C.IDComanda
		JOIN Plata P ON C.IDComanda = P.IDComanda
		WHERE P.SumaTotala < 15;

		DELETE P
		FROM Plata P
		JOIN Comanda C ON C.IDComanda = P.IDComanda
		WHERE P.SumaTotala < 15;

		DELETE C
		FROM Comanda C
		JOIN Plata P ON C.IDComanda = P.IDComanda
		WHERE P.SumaTotala < 15;

		SELECT C.IDComanda
		FROM Comanda C
		JOIN Plata P ON C.IDComanda = P.IDComanda
		WHERE P.SumaTotala < 15;
		ROLLBACK;

		-- 9. Stergeti toate platile realizate prin 'Card' pentru produse din categoria 'Cafea'

		BEGIN TRAN;
		SELECT P.IDPlata, P.SumaTotala
		FROM Plata P
		JOIN Comanda C ON P.IDComanda = C.IDComanda
		JOIN DetaliiComanda DC ON C.IDComanda = DC.IDComanda
		JOIN Produs PR ON DC.IDProdus = PR.IDProdus
		JOIN CategorieProdus CP ON PR.IDCategorie = CP.IDCategorie
		WHERE CP.Denumire = 'Cafea' AND P.MetodaPlata = 'Card';

		DELETE P
		FROM Plata P
		JOIN Comanda C ON P.IDComanda = C.IDComanda
		JOIN DetaliiComanda DC ON C.IDComanda = DC.IDComanda
		JOIN Produs PR ON DC.IDProdus = PR.IDProdus
		JOIN CategorieProdus CP ON PR.IDCategorie = CP.IDCategorie
		WHERE CP.Denumire = 'Cafea' AND P.MetodaPlata = 'Card';

		SELECT * FROM Plata
		WHERE MetodaPlata = 'Cafea';
		ROLLBACK;

		-- 10. Stergeti ingredientele care nu sunt incluse in niciun produs, nu au stoc si nici furnizor
		BEGIN TRAN;
		SELECT I.IDIngredient, I.Nume
		FROM Ingredient I
		LEFT JOIN ProdusIngrediente PI ON I.IDIngredient = PI.IDIngredient
		LEFT JOIN StocIngredient SI ON I.IDIngredient = SI.IDIngredient
		LEFT JOIN Furnizor F ON I.IDFurnizor = F.IDFurnizor
		WHERE PI.IDIngredient IS NULL AND SI.IDStoc IS NULL;

		DELETE I
		FROM Ingredient I
		LEFT JOIN ProdusIngrediente PI ON I.IDIngredient = PI.IDIngredient
		LEFT JOIN StocIngredient SI ON I.IDIngredient = SI.IDIngredient
		LEFT JOIN Furnizor F ON I.IDFurnizor = F.IDFurnizor
		WHERE PI.IDIngredient IS NULL AND SI.IDStoc IS NULL;

		SELECT * FROM Ingredient;
		ROLLBACK;

		--11. Stergeti produsele din categoria 'Cafea' care nu au fost niciodata comandate si nu au ingrediente
		BEGIN TRAN;
		SELECT P.IDProdus FROM Produs P
		JOIN CategorieProdus CP ON P.IDCategorie = CP.IDCategorie
		LEFT JOIN DetaliiComanda DC ON P.IDProdus = DC.IDProdus
		LEFT JOIN ProdusIngrediente PI ON P.IDProdus = PI.IDProdus
		WHERE CP.Denumire = 'Cafea' AND DC.IDProdus IS NULL AND PI.IDProdus IS NULL;

		DELETE P
		FROM Produs P
		JOIN CategorieProdus CP ON P.IDCategorie = CP.IDCategorie
		LEFT JOIN DetaliiComanda DC ON P.IDProdus = DC.IDProdus
		LEFT JOIN ProdusIngrediente PI ON P.IDProdus = PI.IDProdus
		WHERE CP.Denumire = 'Cafea' AND DC.IDProdus IS NULL AND PI.IDProdus IS NULL;

		SELECT * FROM Produs;
		ROLLBACK;

		--12. Stergeti taxele asociate produselor care nu mai au ingrediente in stoc
		BEGIN TRAN;
				-- Inserăm un furnizor (dacă nu există deja)
		INSERT INTO Furnizor (Nume, Contact, Adresa)
		VALUES ('FurnizorTest12', '0700000012', 'Strada Stoc 0');

		-- Inserăm un ingredient asociat furnizorului
		INSERT INTO Ingredient (Nume, IDFurnizor, PretUnitar)
		VALUES ('IngredientTest12', 
				(SELECT TOP 1 IDFurnizor FROM Furnizor WHERE Nume = 'FurnizorTest12'), 
				3.5);

		-- Setăm stocul la 0 pentru ingredientul creat
		INSERT INTO StocIngredient (IDIngredient, CantitateDisponibila)
		VALUES (
			(SELECT TOP 1 IDIngredient FROM Ingredient WHERE Nume = 'IngredientTest12'),
			0
		);

		-- Inserăm o categorie nouă pentru produsul test
		INSERT INTO CategorieProdus (Denumire)
		VALUES ('CategorieTest12');

		-- Inserăm produsul
		INSERT INTO Produs (Nume, IDCategorie, PretVanzare)
		VALUES ('ProdusTest12',
				(SELECT TOP 1 IDCategorie FROM CategorieProdus WHERE Denumire = 'CategorieTest12'),
				20.0);

		-- Asociem produsul cu ingredientul
		INSERT INTO ProdusIngrediente (IDProdus, IDIngredient, Cantitate)
		VALUES (
			(SELECT TOP 1 IDProdus FROM Produs WHERE Nume = 'ProdusTest12'),
			(SELECT TOP 1 IDIngredient FROM Ingredient WHERE Nume = 'IngredientTest12'),
			1.0
		);

		-- Adăugăm o taxă pentru produs
		INSERT INTO TaxaProdus (IDProdus, ValoarePct)
		VALUES (
			(SELECT TOP 1 IDProdus FROM Produs WHERE Nume = 'ProdusTest12'),
			2.5
		);

		SELECT * FROM TaxaProdus;

		SELECT TP.*
		FROM TaxaProdus TP
		JOIN Produs P ON TP.IDProdus = P.IDProdus
		JOIN ProdusIngrediente PI ON P.IDProdus = PI.IDProdus
		JOIN Ingredient I ON PI.IDIngredient = I.IDIngredient
		JOIN StocIngredient SI ON SI.IDIngredient = I.IDIngredient
		WHERE SI.CantitateDisponibila = 0;

		DELETE TP
		FROM TaxaProdus TP
		JOIN Produs P ON TP.IDProdus = P.IDProdus
		JOIN ProdusIngrediente PI ON P.IDProdus = PI.IDProdus
		JOIN Ingredient I ON PI.IDIngredient = I.IDIngredient
		JOIN StocIngredient SI ON SI.IDIngredient = I.IDIngredient
		WHERE SI.CantitateDisponibila = 0;

		SELECT * FROM TaxaProdus;
		ROLLBACK;

		--13. Stergeti comenzile platite in luna mai de clienti care nu au recenzii
		BEGIN TRAN;
		-- Inserăm un client nou fără recenzie
		INSERT INTO Client (Nume, Prenume, Telefon, Email)
		VALUES ('ClientNoReview13', 'Test', '0700000013', 'client13@test.com');

		-- Inserăm comanda în luna mai (fără rezervare)
		INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
		VALUES (
			(SELECT TOP 1 IDClient FROM Client WHERE Nume = 'ClientNoReview13'),
			(SELECT TOP 1 IDAngajat FROM Angajat), -- presupunem că sunt deja angajați
			NULL,
			'2025-05-14'
		);

		-- Inserăm detalii comandă
		INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
		VALUES (
			(SELECT TOP 1 IDComanda FROM Comanda ORDER BY IDComanda DESC),
			(SELECT TOP 1 IDProdus FROM Produs), -- presupunem că sunt deja produse
			1,
			10.0,
			1.5
		);

		-- Inserăm plata pentru comanda respectivă
		INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
		VALUES (
			(SELECT TOP 1 IDComanda FROM Comanda ORDER BY IDComanda DESC),
			'Card',
			11.5,
			'2025-05-14'
		);
		SELECT * FROM Comanda;
		SELECT C.IDComanda
		FROM Comanda C
		JOIN Plata P ON C.IDComanda = P.IDComanda
		WHERE MONTH(P.DataPlata) = 5 AND C.IDClient NOT IN (
			SELECT IDClient FROM Recenzie
		);

		DELETE DC
		FROM DetaliiComanda DC
		JOIN Comanda C ON DC.IDComanda = C.IDComanda
		JOIN Plata P ON C.IDComanda = P.IDComanda
		WHERE MONTH(P.DataPlata) = 5 AND C.IDClient NOT IN (
			SELECT IDClient FROM Recenzie
		);

		DELETE P
		FROM Plata P
		JOIN Comanda C ON P.IDComanda = C.IDComanda
		WHERE MONTH(P.DataPlata) = 5 AND C.IDClient NOT IN (
			SELECT IDClient FROM Recenzie
		);

		DELETE C
		FROM Comanda C
		WHERE MONTH(C.DataComanda) = 5 AND C.IDClient NOT IN (
			SELECT IDClient FROM Recenzie
		);

		SELECT * FROM Comanda;
		ROLLBACK;

		--14. Stergeti angajatii fara post, fara comenzi si fara salarii
		BEGIN TRAN;
		-- Inserăm un angajat fără post, fără comenzi și fără salarii
		INSERT INTO Angajat (Nume, Prenume, Telefon, Email, IDPost)
		VALUES ('AngajatFara', 'Activitate', '0700000021', 'fara@activitate.com', NULL);
		SELECT * FROM Angajat;
		SELECT * 
		FROM Angajat A
		LEFT JOIN Comanda C ON A.IDAngajat = C.IDAngajat
		LEFT JOIN SalariuAngajat S ON A.IDAngajat = S.IDAngajat
		WHERE A.IDPost IS NULL AND C.IDComanda IS NULL AND S.IDSalariu IS NULL;

		DELETE A
		FROM Angajat A
		LEFT JOIN Comanda C ON A.IDAngajat = C.IDAngajat
		LEFT JOIN SalariuAngajat S ON A.IDAngajat = S.IDAngajat
		WHERE A.IDPost IS NULL AND C.IDComanda IS NULL AND S.IDSalariu IS NULL;

		SELECT * FROM Angajat;
		ROLLBACK;

		
		--15. Stergeti recenziile acordate pentru produse din categoria Cafea, comandate inainte de 1 aprilie 2025
		BEGIN TRAN;

		SELECT R.IDRecenzie, R.Text
		FROM Recenzie R
		JOIN Client C ON R.IDClient = C.IDClient
		JOIN Comanda Com ON Com.IDClient = C.IDClient
		JOIN DetaliiComanda DC ON Com.IDComanda = DC.IDComanda
		JOIN Produs P ON DC.IDProdus = P.IDProdus
		JOIN CategorieProdus CP ON P.IDCategorie = CP.IDCategorie
		WHERE CP.Denumire = 'Cafea' AND Com.DataComanda < '2025-04-01';

		DELETE R
		FROM Recenzie R
		JOIN Client C ON R.IDClient = C.IDClient
		JOIN Comanda Com ON Com.IDClient = C.IDClient
		JOIN DetaliiComanda DC ON Com.IDComanda = DC.IDComanda
		JOIN Produs P ON DC.IDProdus = P.IDProdus
		JOIN CategorieProdus CP ON P.IDCategorie = CP.IDCategorie
		WHERE CP.Denumire = 'Cafea' AND Com.DataComanda < '2025-04-01';

		SELECT * FROM Recenzie;
		ROLLBACK;

		
		--16. Stergeti clientii care nu au comenzi, rezervari sau recenzii
		BEGIN TRAN;
		SELECT * FROM Client
		WHERE IDClient NOT IN (SELECT DISTINCT IDClient FROM Comanda)
		AND IDClient NOT IN (SELECT DISTINCT IDClient FROM Rezervare)
		AND IDClient NOT IN (SELECT DISTINCT IDClient FROM Recenzie);

		DELETE FROM Client
		WHERE IDClient NOT IN (SELECT DISTINCT IDClient FROM Comanda)
		AND IDClient NOT IN (SELECT DISTINCT IDClient FROM Rezervare)
		AND IDClient NOT IN (SELECT DISTINCT IDClient FROM Recenzie);

		SELECT * FROM Client;
		ROLLBACK;

		--17. Stergeti produsele cu pret 0 si fara comenzi inregistrate
			BEGIN TRAN;
			SELECT * FROM Produs
			WHERE PretVanzare = 0
			AND IDProdus NOT IN (SELECT DISTINCT IDProdus FROM DetaliiComanda);

			DELETE FROM Produs
			WHERE PretVanzare = 0
			AND IDProdus NOT IN (SELECT DISTINCT IDProdus FROM DetaliiComanda);

			SELECT * FROM Produs;
			ROLLBACK;

		--18. Stergeti toate recenziile mai vechi de 1 an
				BEGIN TRAN;
				SELECT * FROM Recenzie
				WHERE DataRecenzie < DATEADD(YEAR, -1, GETDATE());

				DELETE FROM Recenzie
				WHERE DataRecenzie < DATEADD(YEAR, -1, GETDATE());

				SELECT * FROM Recenzie;
				ROLLBACK;

		--19. Stergeti recenziile acordate de clienti care nu au nicio comanda in sistem
			BEGIN TRAN;
			SELECT * FROM Recenzie
			WHERE IDClient NOT IN (SELECT DISTINCT IDClient FROM Comanda);

			DELETE FROM Recenzie
			WHERE IDClient NOT IN (SELECT DISTINCT IDClient FROM Comanda);

			SELECT * FROM Recenzie
			WHERE IDClient NOT IN (SELECT DISTINCT IDClient FROM Comanda);
			ROLLBACK;


		--20. Stergeti recenziile clienților care au acordat doar o singura recenzie
		BEGIN TRAN;
		SELECT * FROM Recenzie
		WHERE IDClient IN (
			SELECT IDClient
			FROM Recenzie
			GROUP BY IDClient
			HAVING COUNT(*) = 1
		);

		DELETE FROM Recenzie
		WHERE IDClient IN (
			SELECT IDClient
			FROM Recenzie
			GROUP BY IDClient
			HAVING COUNT(*) = 1
		);

		SELECT * FROM Recenzie;
		ROLLBACK;

		--21. Stergeti produsele care nu au categorie
		BEGIN TRAN;
		SELECT * FROM Produs
		WHERE IDCategorie IS NULL;

		DELETE FROM Produs
		WHERE IDCategorie IS NULL;

		SELECT * FROM Produs;
		ROLLBACK;

		-- 22. Stergeti produsele care nu au fost niciodata comandate, nu au ingrediente si nu au taxe asociate
		BEGIN TRAN;
		SELECT * FROM Produs
		WHERE IDProdus NOT IN (SELECT IDProdus FROM DetaliiComanda)
		AND IDProdus NOT IN (SELECT IDProdus FROM ProdusIngrediente)
		AND IDProdus NOT IN (SELECT IDProdus FROM TaxaProdus);
		DELETE FROM Produs
		WHERE IDProdus NOT IN (SELECT IDProdus FROM DetaliiComanda)
		AND IDProdus NOT IN (SELECT IDProdus FROM ProdusIngrediente)
		AND IDProdus NOT IN (SELECT IDProdus FROM TaxaProdus);
		SELECT * FROM Produs
		ROLLBACK;


		--Tranzactii:
		--1. Realizati o tranzactie pentru adaugarea unei comenzi si a detaliilor asociate acesteia
		BEGIN TRANSACTION;
		BEGIN TRY
			-- Inserare comanda
			INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
			VALUES (3, 2, NULL, GETDATE());

			DECLARE @ComandaNouaID INT = SCOPE_IDENTITY();

			-- Inserare detalii comanda
			INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
			VALUES 
				(@ComandaNouaID, 1, 2, 10.5, 1.89),
				(@ComandaNouaID, 2, 1, 13.0, 1.17);

			COMMIT TRANSACTION;
			PRINT 'Comanda si detaliile au fost adaugate cu succes.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'A aparut o eroare la inserare.';
		END CATCH;
		SELECT TOP 1 * FROM Comanda ORDER BY IDComanda DESC;
		SELECT * FROM DetaliiComanda WHERE IDComanda = (SELECT TOP 1 IDComanda FROM Comanda ORDER BY IDComanda DESC);

		--2. Realizati o tranzactie care sa actualizeze pretul mai multor produse, dar doar daca acestea fac parte din aceeasi categorie
		SELECT IDProdus, PretVanzare FROM Produs WHERE IDCategorie = 1;
		BEGIN TRANSACTION;
		BEGIN TRY
			UPDATE Produs
			SET PretVanzare = PretVanzare + 1
			WHERE IDCategorie = 1;

			COMMIT TRANSACTION;
			PRINT 'Preturile produselor din categoria 1 au fost actualizate.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la actualizarea preturilor.';
		END CATCH;
		SELECT IDProdus, PretVanzare FROM Produs WHERE IDCategorie = 1;

		--3. Realizati o tranzactie pentru stergerea unei comenzi si a tuturor inregistrarilor asociate (detalii + plata)
		SELECT * FROM Comanda WHERE IDComanda = 2;
		SELECT * FROM DetaliiComanda WHERE IDComanda = 2;
		SELECT * FROM Plata WHERE IDComanda = 2;

		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @ComandaID INT = 2;

			DELETE FROM Plata WHERE IDComanda = @ComandaID;
			DELETE FROM DetaliiComanda WHERE IDComanda = @ComandaID;
			DELETE FROM Comanda WHERE IDComanda = @ComandaID;

			COMMIT TRANSACTION;
			PRINT 'Comanda si datele asociate au fost sterse.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Stergerea a esuat.';
		END CATCH;
		SELECT * FROM Comanda WHERE IDComanda = 2;
		SELECT * FROM DetaliiComanda WHERE IDComanda = 2;
		SELECT * FROM Plata WHERE IDComanda = 2;

		--4. Realizati o tranzactie care verifica daca un client are recenzii, si daca nu are, adauga una automat
		SELECT * FROM Recenzie WHERE IDClient = 6;

		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @ClientID INT = 6;

			IF NOT EXISTS (
				SELECT 1 FROM Recenzie WHERE IDClient = @ClientID
			)
			BEGIN
				INSERT INTO Recenzie (IDCafenea, IDClient, Text, Scor, DataRecenzie)
				VALUES (1, @ClientID, 'Recenzie automata', 4, GETDATE());
				PRINT 'Recenzia a fost adaugata.';
			END
			ELSE
				PRINT 'Clientul are deja recenzii.';

			COMMIT TRANSACTION;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Tranzactia a esuat.';
		END CATCH;
		SELECT * FROM Recenzie WHERE IDClient = 6;

		--5. Realizati o tranzactie care adauga un salariu si impozitele asociate, iar daca apare vreo eroare, totul se anuleaza
		BEGIN TRANSACTION;
		BEGIN TRY
   
			INSERT INTO SalariuAngajat (IDAngajat, Suma, DataPlata)
			VALUES (3, 2700, '2024-05-01');
			DECLARE @SalariuNouID INT = SCOPE_IDENTITY();
			DECLARE @IDImp1 INT = (SELECT TOP 1 IDImpozit FROM Impozit WHERE Denumire = 'TVA');
			DECLARE @IDImp2 INT = (SELECT TOP 1 IDImpozit FROM Impozit WHERE Denumire = 'CAS');
			DECLARE @Pct1 DECIMAL(5,2) = (SELECT Procent FROM Impozit WHERE IDImpozit = @IDImp1);
			DECLARE @Pct2 DECIMAL(5,2) = (SELECT Procent FROM Impozit WHERE IDImpozit = @IDImp2);
			INSERT INTO ImpozitSalariu (IDSalariu, IDImpozit, Valoare)
			VALUES
				(@SalariuNouID, @IDImp1, @Pct1 * 2700 / 100),
				(@SalariuNouID, @IDImp2, @Pct2 * 2700 / 100);

			COMMIT TRANSACTION;
			PRINT 'Salariul si impozitele aferente au fost adaugate.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Tranzactia a fost anulata din cauza unei erori.';
		END CATCH;
		SELECT TOP 1 * FROM SalariuAngajat ORDER BY IDSalariu DESC;
		SELECT * FROM ImpozitSalariu WHERE IDSalariu = (SELECT TOP 1 IDSalariu FROM SalariuAngajat ORDER BY IDSalariu DESC);

		--6. Realizati o tranzactie care adauga un ingredient nou, un furnizor (daca nu exista deja) si actualizeaza stocul
		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @Furnizor NVARCHAR(100) = 'NaturalSuppliers';
			DECLARE @IDFurnizor INT;

			IF NOT EXISTS (SELECT 1 FROM Furnizor WHERE Nume = @Furnizor)
			BEGIN
				INSERT INTO Furnizor (Nume, Contact, Adresa)
				VALUES (@Furnizor, '0700000000', 'Strada Naturii 1');
				SET @IDFurnizor = SCOPE_IDENTITY();
			END
			ELSE
				SET @IDFurnizor = (SELECT IDFurnizor FROM Furnizor WHERE Nume = @Furnizor);

			-- Adaugare ingredient
			INSERT INTO Ingredient (IDFurnizor, Nume, PretUnitar)
			VALUES (@IDFurnizor, 'Scortisoara', 30.0);

			-- Actualizare stoc
			DECLARE @IDIngredient INT = SCOPE_IDENTITY();
			INSERT INTO StocIngredient (IDIngredient, CantitateDisponibila, UnitateMasura)
			VALUES (@IDIngredient, 500, 'grame');

			COMMIT TRANSACTION;
			PRINT 'Ingredient si stoc adaugate cu succes.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'A aparut o eroare in tranzactie.';
		END CATCH;
		SELECT * FROM Furnizor WHERE Nume = 'NaturalSuppliers';
		SELECT * FROM Ingredient WHERE Nume = 'Scortisoara';
		SELECT * FROM StocIngredient WHERE IDIngredient = (SELECT TOP 1 IDIngredient FROM Ingredient WHERE Nume = 'Scortisoara');

		--7.  Realizati o tranzactie care adauga o rezervare, o comanda si plata aferenta pentru un client existent.
		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @IDClient INT = 3;
			DECLARE @IDAngajat INT = 2;
			DECLARE @IDCafenea INT = 1;

			-- Inserare rezervare
			INSERT INTO Rezervare (IDClient, IDCafenea, DataRezevare, Ora)
			VALUES (@IDClient, @IDCafenea, CAST(GETDATE() AS DATE), '18:00');

			DECLARE @IDRezervare INT = SCOPE_IDENTITY();

			-- Inserare comanda
			INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
			VALUES (@IDClient, @IDAngajat, @IDRezervare, GETDATE());

			DECLARE @IDComanda INT = SCOPE_IDENTITY();

			-- Inserare plata
			INSERT INTO Plata (IDComanda, MetodaPlata, SumaTotala, DataPlata)
			VALUES (@IDComanda, 'Card', 50.00, CAST(GETDATE() AS DATE));

			COMMIT TRANSACTION;
			PRINT 'Rezervare, comanda si plata adaugate cu succes.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare in tranzactie.';
		END CATCH;

		-- Testare:
		SELECT TOP 1 * FROM Rezervare ORDER BY IDRezervare DESC;
		SELECT TOP 1 * FROM Comanda ORDER BY IDComanda DESC;
		SELECT TOP 1 * FROM Plata ORDER BY IDPlata DESC;

		--8. Realizati o tranzactie care adauga un produs nou, il asociaza cu un ingredient existent si ii seteaza o taxa.
		GO
		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @IDIngredient INT = (SELECT TOP 1 IDIngredient FROM Ingredient);
			DECLARE @IDCategorie INT = (SELECT TOP 1 IDCategorie FROM CategorieProdus);

			-- Inserare produs nou
			INSERT INTO Produs (IDCategorie, Nume, PretVanzare)
			VALUES (@IDCategorie, 'ProdusNouTranzactie8', 25.00);
			DECLARE @IDProdus INT = SCOPE_IDENTITY();

			-- Asociere ingredient
			INSERT INTO ProdusIngrediente (IDProdus, IDIngredient, Cantitate)
			VALUES (@IDProdus, @IDIngredient, 1.5);

			-- Adaugare taxa
			INSERT INTO TaxaProdus (IDProdus, NumeTaxa, ValoarePct)
			VALUES (@IDProdus, 'TVA', 3.00);

			COMMIT TRANSACTION;
			PRINT 'Produs, ingredient si taxa inregistrate cu succes.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare in tranzactie.';
		END CATCH;

		-- Testare:
		SELECT * FROM Produs WHERE Nume = 'ProdusNouTranzactie8';
		SELECT * FROM ProdusIngrediente WHERE IDProdus = (SELECT TOP 1 IDProdus FROM Produs WHERE Nume = 'ProdusNouTranzactie8');
		SELECT * FROM TaxaProdus WHERE IDProdus = (SELECT TOP 1 IDProdus FROM Produs WHERE Nume = 'ProdusNouTranzactie8');


		--9.  Realizati o tranzactie care adauga un client nou, ii face automat o rezervare si o recenzie initiala.
		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @IDCafenea INT = 1;

			-- Adăugare client
			INSERT INTO Client (Nume, Prenume, Telefon, Email)
			VALUES ('ClientNou9', 'Test', '0700000009', 'client9@test.com');
			DECLARE @IDClient9 INT = SCOPE_IDENTITY();

			-- Rezervare automată
			INSERT INTO Rezervare (IDClient, IDCafenea, DataRezevare, Ora)
			VALUES (@IDClient9, @IDCafenea, CAST(GETDATE() AS DATE), '16:00');

			-- Recenzie inițială
			INSERT INTO Recenzie (IDCafenea, IDClient, Text, Scor, DataRecenzie)
			VALUES (@IDCafenea, @IDClient9, 'Recenzie initiala automata', 5, CAST(GETDATE() AS DATE));

			COMMIT TRANSACTION;
			PRINT 'Client, rezervare si recenzie adaugate.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare in tranzactie.';
		END CATCH;

		-- Testare:
		SELECT * FROM Client WHERE Email = 'client9@test.com';
		SELECT * FROM Rezervare WHERE IDClient = (SELECT TOP 1 IDClient FROM Client WHERE Email = 'client9@test.com');
		SELECT * FROM Recenzie WHERE IDClient = (SELECT TOP 1 IDClient FROM Client WHERE Email = 'client9@test.com');
		GO

		 --10. Realizati o tranzactie care sterge o comanda mai veche de 1 an si o inlocuieste cu o comanda noua simplificata pentru acelasi client.

		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @IDComandaVeche INT = (
				SELECT TOP 1 IDComanda FROM Comanda WHERE DataComanda < DATEADD(YEAR, -1, GETDATE())
			);
			IF @IDComandaVeche IS NULL
			BEGIN
				PRINT 'Nu exista comenzi vechi.';
				ROLLBACK TRANSACTION;
				RETURN;
			END;

			DECLARE @IDClient INT = (SELECT IDClient FROM Comanda WHERE IDComanda = @IDComandaVeche);
			DECLARE @IDAngajat INT = (SELECT IDAngajat FROM Comanda WHERE IDComanda = @IDComandaVeche);
			DECLARE @IDProdus INT = (SELECT TOP 1 IDProdus FROM Produs);

			-- Stergere comanda veche + detalii + plata
			DELETE FROM Plata WHERE IDComanda = @IDComandaVeche;
			DELETE FROM DetaliiComanda WHERE IDComanda = @IDComandaVeche;
			DELETE FROM Comanda WHERE IDComanda = @IDComandaVeche;

			-- Comanda noua
			INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
			VALUES (@IDClient, @IDAngajat, NULL, GETDATE());
			DECLARE @IDComandaNoua INT = SCOPE_IDENTITY();

			-- Detalii comanda noua
			INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
			VALUES (@IDComandaNoua, @IDProdus, 1, 15.0, 1.5);

			COMMIT TRANSACTION;
			PRINT 'Comanda veche a fost inlocuita cu una noua.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la inlocuirea comenzii.';
		END CATCH;

		-- Testare:
		SELECT * FROM Comanda WHERE DataComanda >= DATEADD(DAY, -1, GETDATE());
		SELECT * FROM DetaliiComanda WHERE IDComanda = (SELECT TOP 1 IDComanda FROM Comanda ORDER BY IDComanda DESC);
		GO

		--11. Realizati o tranzactie care simuleaza receptia unui ingredient si actualizeaza stocul acestuia.

		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @IDIngredient INT = (SELECT TOP 1 IDIngredient FROM Ingredient);
			DECLARE @CantitateNoua DECIMAL(10,2) = 250;

			-- Verifică dacă ingredientul are deja stoc
			IF EXISTS (SELECT 1 FROM StocIngredient WHERE IDIngredient = @IDIngredient)
			BEGIN
				UPDATE StocIngredient
				SET CantitateDisponibila = CantitateDisponibila + @CantitateNoua
				WHERE IDIngredient = @IDIngredient;
			END
			ELSE
			BEGIN
				INSERT INTO StocIngredient (IDIngredient, CantitateDisponibila, UnitateMasura)
				VALUES (@IDIngredient, @CantitateNoua, 'grame');
			END

			COMMIT TRANSACTION;
			PRINT 'Stocul a fost actualizat.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la actualizarea stocului.';
		END CATCH;

		-- Testare:
		SELECT * FROM StocIngredient WHERE IDIngredient = (SELECT TOP 1 IDIngredient FROM Ingredient);
		GO


		--12. Realizati o tranzactie care aloca un post si un salariu unui angajat care nu are functie definita.
		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @IDAngajat INT = (
				SELECT TOP 1 IDAngajat FROM Angajat WHERE IDPost IS NULL
			);
			DECLARE @IDPost INT = (SELECT TOP 1 IDPost FROM PostAngajat);

			IF @IDAngajat IS NULL
			BEGIN
				PRINT 'Nu exista angajati fara functie.';
				ROLLBACK TRANSACTION;
				RETURN;
			END

			-- Alocare post
			UPDATE Angajat SET IDPost = @IDPost WHERE IDAngajat = @IDAngajat;

			-- Salariu
			INSERT INTO SalariuAngajat (IDAngajat, Suma, DataPlata)
			VALUES (@IDAngajat, (SELECT SalariuBaza FROM PostAngajat WHERE IDPost = @IDPost), GETDATE());

			COMMIT TRANSACTION;
			PRINT 'Postul si salariul au fost alocate.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la alocarea postului.';
		END CATCH;

		-- Testare:
		SELECT * FROM Angajat WHERE IDAngajat = (SELECT TOP 1 IDAngajat FROM Angajat WHERE IDPost IS NOT NULL ORDER BY IDAngajat DESC);
		SELECT * FROM SalariuAngajat WHERE IDAngajat = (SELECT TOP 1 IDAngajat FROM Angajat WHERE IDPost IS NOT NULL ORDER BY IDAngajat DESC);
		GO

		--13.  Realizati o tranzactie care adauga un furnizor si doua ingrediente noi asociate acestuia.
		BEGIN TRANSACTION;
		BEGIN TRY
			-- Inserare furnizor
			INSERT INTO Furnizor (Nume, Contact, Adresa)
			VALUES ('FurnizorNou13', '0700000013', 'Strada Noua 13');
			DECLARE @IDFurnizor INT = SCOPE_IDENTITY();

			-- Inserare ingrediente
			INSERT INTO Ingredient (IDFurnizor, Nume, PretUnitar)
			VALUES (@IDFurnizor, 'Ingredient13_A', 18.5),
				   (@IDFurnizor, 'Ingredient13_B', 22.3);

			COMMIT TRANSACTION;
			PRINT 'Furnizor si ingrediente adaugate.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la adaugarea furnizorului sau ingredientelor.';
		END CATCH;

		-- Testare:
		SELECT * FROM Furnizor WHERE Nume = 'FurnizorNou13';
		SELECT * FROM Ingredient WHERE IDFurnizor = (SELECT TOP 1 IDFurnizor FROM Furnizor WHERE Nume = 'FurnizorNou13');
		GO


		--14. Realizati o tranzactie care creeaza o comanda automata pentru clientul cu cele mai multe recenzii.
		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @IDClient INT = (
				SELECT TOP 1 IDClient
				FROM Recenzie
				GROUP BY IDClient
				ORDER BY COUNT(*) DESC
			);
			DECLARE @IDAngajat INT = (SELECT TOP 1 IDAngajat FROM Angajat);
			DECLARE @IDProdus INT = (SELECT TOP 1 IDProdus FROM Produs);

			IF @IDClient IS NULL OR @IDProdus IS NULL
			BEGIN
				PRINT 'Clientul sau produsul lipsesc.';
				ROLLBACK TRANSACTION;
				RETURN;
			END

			-- Comanda automată
			INSERT INTO Comanda (IDClient, IDAngajat, IDRezervare, DataComanda)
			VALUES (@IDClient, @IDAngajat, NULL, GETDATE());
			DECLARE @IDComanda INT = SCOPE_IDENTITY();

			-- Detalii comanda
			INSERT INTO DetaliiComanda (IDComanda, IDProdus, Cantitate, PretUnitar, ValoareTaxa)
			VALUES (@IDComanda, @IDProdus, 1, 12.0, 1.0);

			COMMIT TRANSACTION;
			PRINT 'Comanda automata a fost creata.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la generarea comenzii.';
		END CATCH;

		-- Testare:
		SELECT * FROM Comanda WHERE IDClient = (
			SELECT TOP 1 IDClient
			FROM Recenzie
			GROUP BY IDClient
			ORDER BY COUNT(*) DESC
		);
		GO

		--15. Realizati o tranzactie care acorda un bonus de 500 lei angajatilor care au procesat mai mult de 3 comenzi.
		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @DataCurenta DATE = GETDATE();

			INSERT INTO SalariuAngajat (IDAngajat, Suma, DataPlata)
			SELECT IDAngajat, 500, @DataCurenta
			FROM (
				SELECT IDAngajat
				FROM Comanda
				GROUP BY IDAngajat
				HAVING COUNT(*) > 3
			) AS A;

			COMMIT TRANSACTION;
			PRINT 'Bonusurile au fost acordate.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la acordarea bonusurilor.';
		END CATCH;

		-- Testare:
		SELECT * FROM SalariuAngajat WHERE Suma = 500 AND DataPlata = CAST(GETDATE() AS DATE);
		GO

		--16. Realizati o tranzactie care sterge recenziile clientilor care nu au mai plasat comenzi in ultimele 12 luni.
		BEGIN TRANSACTION;
		BEGIN TRY
			DELETE FROM Recenzie
			WHERE IDClient IN (
				SELECT IDClient FROM Client
				WHERE IDClient NOT IN (
					SELECT DISTINCT IDClient
					FROM Comanda
					WHERE DataComanda >= DATEADD(YEAR, -1, GETDATE())
				)
			);

			COMMIT TRANSACTION;
			PRINT 'Recenziile au fost sterse.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la stergerea recenziilor.';
		END CATCH;

		-- Testare:
		SELECT * FROM Recenzie
		WHERE IDClient NOT IN (
			SELECT DISTINCT IDClient
			FROM Comanda
			WHERE DataComanda >= DATEADD(YEAR, -1, GETDATE())
		);
		GO

		--17. Realizati o tranzactie care sterge rezervarile clientilor care nu au plasat nicio comanda asociata acestora.
		BEGIN TRANSACTION;
		BEGIN TRY
			DELETE FROM Rezervare
			WHERE IDRezervare NOT IN (
				SELECT DISTINCT IDRezervare FROM Comanda WHERE IDRezervare IS NOT NULL
			);

			COMMIT TRANSACTION;
			PRINT 'Rezervarile au fost anulate.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la anularea rezervarilor.';
		END CATCH;

		-- Testare:
		SELECT * FROM Rezervare
		WHERE IDRezervare NOT IN (
			SELECT DISTINCT IDRezervare FROM Comanda WHERE IDRezervare IS NOT NULL
		);
		GO

		--18. Realizati o tranzactie care sterge ingredientele care nu au furnizor, nu au stoc si nu sunt folosite la niciun produs.
		BEGIN TRANSACTION;
		BEGIN TRY
			DELETE I
			FROM Ingredient I
			LEFT JOIN StocIngredient SI ON I.IDIngredient = SI.IDIngredient
			LEFT JOIN ProdusIngrediente PI ON I.IDIngredient = PI.IDIngredient
			WHERE I.IDFurnizor IS NULL AND SI.IDStoc IS NULL AND PI.IDProdus IS NULL;

			COMMIT TRANSACTION;
			PRINT 'Ingredientele au fost sterse.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la stergerea ingredientelor.';
		END CATCH;

		-- Testare:
		SELECT * FROM Ingredient I
		LEFT JOIN StocIngredient SI ON I.IDIngredient = SI.IDIngredient
		LEFT JOIN ProdusIngrediente PI ON I.IDIngredient = PI.IDIngredient
		WHERE I.IDFurnizor IS NULL AND SI.IDStoc IS NULL AND PI.IDProdus IS NULL;
		GO

		--19. Realizati o tranzactie care actualizeaza produsele cu pret 0, setand un pret minim prestabilit.
		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @PretMinim DECIMAL(10,2) = 5.00;

			UPDATE Produs
			SET PretVanzare = @PretMinim
			WHERE PretVanzare = 0;

			COMMIT TRANSACTION;
			PRINT 'Produsele cu pret zero au fost actualizate.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la actualizarea preturilor.';
		END CATCH;

		-- Testare:
		SELECT * FROM Produs WHERE PretVanzare = 5.00;
		GO

		--20.  Realizati o tranzactie care asociaza aleatoriu un produs existent cu mai multi furnizori prin ingrediente distincte.
		BEGIN TRANSACTION;
		BEGIN TRY
			DECLARE @IDProdus INT = (SELECT TOP 1 IDProdus FROM Produs ORDER BY NEWID());

			-- Selectam 2 furnizori diferiți
			DECLARE @IDF1 INT = (SELECT TOP 1 IDFurnizor FROM Furnizor ORDER BY NEWID());
			DECLARE @IDF2 INT = (SELECT TOP 1 IDFurnizor FROM Furnizor WHERE IDFurnizor <> @IDF1 ORDER BY NEWID());

			-- Adăugăm ingrediente noi
			INSERT INTO Ingredient (IDFurnizor, Nume, PretUnitar)
			VALUES (@IDF1, 'IngredientDistribuit1', 10.0),
				   (@IDF2, 'IngredientDistribuit2', 12.0);

			DECLARE @IDIng1 INT = (SELECT TOP 1 IDIngredient FROM Ingredient WHERE Nume = 'IngredientDistribuit1');
			DECLARE @IDIng2 INT = (SELECT TOP 1 IDIngredient FROM Ingredient WHERE Nume = 'IngredientDistribuit2');

			-- Asociere ingrediente cu produsul
			INSERT INTO ProdusIngrediente (IDProdus, IDIngredient, Cantitate)
			VALUES (@IDProdus, @IDIng1, 2.0),
				   (@IDProdus, @IDIng2, 1.5);

			COMMIT TRANSACTION;
			PRINT 'Produsul a fost asociat cu noi furnizori.';
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
			PRINT 'Eroare la redistribuirea ingredientelor.';
		END CATCH;

		-- Testare:
		SELECT * FROM ProdusIngrediente WHERE IDProdus = (SELECT TOP 1 IDProdus FROM Produs ORDER BY NEWID());
		GO

		--CTE-uri
		--1.Afisati clientii care au plasat cel putin 2 comenzi, impreuna cu numarul comenzilor si valoarea medie totala.
		WITH ComenziClient AS (
			SELECT C.IDClient, COUNT(DISTINCT C.IDComanda) AS NrComenzi, AVG(P.SumaTotala) AS MedieSuma
			FROM Comanda C
			JOIN Plata P ON C.IDComanda = P.IDComanda
			GROUP BY C.IDClient
		)
		SELECT CL.Nume, CL.Prenume, CC.NrComenzi, CC.MedieSuma
		FROM ComenziClient CC
		JOIN Client CL ON CC.IDClient = CL.IDClient
		WHERE CC.NrComenzi >= 2;


		--2. Afisati produsele care au fost comandate mai mult decat media comenzilor pe produs.
		WITH ComenziProdus AS (
			SELECT IDProdus, SUM(Cantitate) AS TotalVandut
			FROM DetaliiComanda
			GROUP BY IDProdus
		),
		MediaGlobal AS (
			SELECT AVG(TotalVandut * 1.0) AS MedieGlobala
			FROM ComenziProdus
		)
		SELECT P.Nume, CP.Denumire, C.TotalVandut
		FROM ComenziProdus C
		JOIN Produs P ON C.IDProdus = P.IDProdus
		JOIN CategorieProdus CP ON P.IDCategorie = CP.IDCategorie
		CROSS JOIN MediaGlobal M
		WHERE C.TotalVandut > M.MedieGlobala;

		--3. Afisati clientii care au acordat recenzii mai slabe decat scorul mediu global.
		WITH ScoruriClient AS (
			SELECT IDClient, AVG(Scor) AS ScorClient
			FROM Recenzie
			GROUP BY IDClient
		),
		ScorMediu AS (
			SELECT AVG(Scor * 1.0) AS ScorGlobal FROM Recenzie
		)
		SELECT C.Nume, C.Prenume, S.ScorClient
		FROM ScoruriClient S
		JOIN Client C ON C.IDClient = S.IDClient
		CROSS JOIN ScorMediu G
		WHERE S.ScorClient < G.ScorGlobal;

		--4. Afisati angajatii care au procesat comenzi cu o valoare medie mai mare de 20 lei.
		WITH ComenziAngajat AS (
			SELECT IDAngajat, AVG(P.SumaTotala) AS MedieComenzi
			FROM Comanda C
			JOIN Plata P ON C.IDComanda = P.IDComanda
			GROUP BY IDAngajat
		)
		SELECT A.Nume, A.Prenume, CA.MedieComenzi
		FROM ComenziAngajat CA
		JOIN Angajat A ON CA.IDAngajat = A.IDAngajat
		WHERE CA.MedieComenzi > 20;

		--5. Afisati cele mai comandate 3 produse dupa cantitatea totala vanduta.
		WITH Vanzari AS (
			SELECT IDProdus, SUM(Cantitate) AS TotalCantitate
			FROM DetaliiComanda
			GROUP BY IDProdus
		)
		SELECT TOP 3 P.Nume, V.TotalCantitate
		FROM Vanzari V
		JOIN Produs P ON V.IDProdus = P.IDProdus
		ORDER BY V.TotalCantitate DESC;

		--6. Afisati angajatii impreuna cu suma totala a salariilor primite si valoarea totala a impozitelor retinute.
		WITH Salarii AS (
			SELECT IDAngajat, SUM(Suma) AS TotalSalariu
			FROM SalariuAngajat
			GROUP BY IDAngajat
		),
		Impozite AS (
			SELECT SA.IDAngajat, SUM(ISa.Valoare) AS TotalImpozit
			FROM ImpozitSalariu ISa
			JOIN SalariuAngajat SA ON ISa.IDSalariu = SA.IDSalariu
			GROUP BY SA.IDAngajat
		)
		SELECT A.Nume, A.Prenume, ISNULL(S.TotalSalariu, 0) AS TotalSalariu, ISNULL(I.TotalImpozit, 0) AS TotalImpozit
		FROM Angajat A
		LEFT JOIN Salarii S ON A.IDAngajat = S.IDAngajat
		LEFT JOIN Impozite I ON A.IDAngajat = I.IDAngajat;

		--7. Afisati clientii care au facut rezervari, dar nu au plasat nicio comanda.
		WITH RezervariFaraComanda AS (
			SELECT IDClient
			FROM Rezervare
			WHERE IDClient NOT IN (SELECT DISTINCT IDClient FROM Comanda)
		)
		SELECT C.Nume, C.Prenume
		FROM RezervariFaraComanda R
		JOIN Client C ON R.IDClient = C.IDClient;

		--8. Afisati categoria care contine cele mai multe produse.
		WITH NrProduse AS (
			SELECT IDCategorie, COUNT(*) AS Nr
			FROM Produs
			GROUP BY IDCategorie
		)
		SELECT TOP 1 CP.Denumire, N.Nr
		FROM NrProduse N
		JOIN CategorieProdus CP ON N.IDCategorie = CP.IDCategorie
		ORDER BY N.Nr DESC;

		--9. Afisati recenziile scrise in ultimele 30 de zile si media scorului pentru fiecare client.
		WITH Recente AS (
			SELECT * FROM Recenzie
			WHERE DataRecenzie >= DATEADD(DAY, -30, GETDATE())
		),
		MedieScor AS (
			SELECT IDClient, AVG(Scor * 1.0) AS MedieScor FROM Recenzie GROUP BY IDClient
		)
		SELECT R.IDRecenzie, C.Nume, C.Prenume, R.Scor, M.MedieScor
		FROM Recente R
		JOIN Client C ON R.IDClient = C.IDClient
		JOIN MedieScor M ON R.IDClient = M.IDClient;

		--10. Afisati cele mai scumpe 5 produse si categoria din care fac parte.
		WITH ProduseScumpe AS (
			SELECT P.IDProdus, P.Nume, P.PretVanzare, CP.Denumire AS Categorie
			FROM Produs P
			JOIN CategorieProdus CP ON P.IDCategorie = CP.IDCategorie
		)
		SELECT TOP 5 * FROM ProduseScumpe ORDER BY PretVanzare DESC;

		--11. Afisati toate produsele care nu au fost comandate niciodata.
		WITH NeverOrdered AS (
			SELECT IDProdus FROM Produs
			WHERE IDProdus NOT IN (SELECT DISTINCT IDProdus FROM DetaliiComanda)
		)
		SELECT P.Nume, CP.Denumire
		FROM NeverOrdered N
		JOIN Produs P ON N.IDProdus = P.IDProdus
		JOIN CategorieProdus CP ON P.IDCategorie = CP.IDCategorie;

		--12. Afisati primii 3 angajati care au procesat cele mai multe comenzi.
		WITH ComenziAngajat AS (
			SELECT IDAngajat, COUNT(*) AS NrComenzi
			FROM Comanda
			GROUP BY IDAngajat
		)
		SELECT TOP 3 A.Nume, A.Prenume, C.NrComenzi
		FROM ComenziAngajat C
		JOIN Angajat A ON C.IDAngajat = A.IDAngajat
		ORDER BY C.NrComenzi DESC;

		--13. Afisati pentru fiecare produs numarul de ingrediente asociate, chiar daca nu are niciunul.
		WITH IngredientePerProdus AS (
			SELECT P.IDProdus, P.Nume, COUNT(PI.IDIngredient) AS NrIngrediente
			FROM Produs P
			LEFT JOIN ProdusIngrediente PI ON P.IDProdus = PI.IDProdus
			GROUP BY P.IDProdus, P.Nume
		)
		SELECT * FROM IngredientePerProdus ORDER BY NrIngrediente DESC;

--BACK-UP
BACKUP DATABASE CafeneaBD
TO DISK = 'insert path'
WITH INIT, FORMAT, NAME = 'Backup Final CafeneaBD';