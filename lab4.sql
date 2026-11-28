CREATE DATABASE bibliotheque;
USE bibliotheque;
CREATE TABLE AUTEUR (
id INT PRIMARY KEY,
nom  VARCHAR (80) NOT NULL
);
CREATE TABLE OUVRAGE(
id INT PRIMARY KEY,
titre VARCHAR(80) NOT NULL,
disponible BOOLEAN,
auteur_id INT,
FOREIGN KEY (auteur_id) REFERENCES AUTEUR(id)
);
CREATE TABLE ABONNE(
id INT PRIMARY KEY,
nom VARCHAR(80) NOT NULL,
email VARCHAR(80) UNIQUE
);
CREATE TABLE EMPRUNT(
ouvrage_id INT,
FOREIGN KEY(ouvrage_id) REFERENCES OUVRAGE(id),
abonne_id INT,
FOREIGN KEY (abonne_id) REFERENCES ABONNE(id),
date_emprunt DATE,
date_retour DATE 
);
INSERT INTO AUTEUR (id, nom) VALUES (1, 'Victor Hugo');
INSERT INTO OUVRAGE (id, titre, disponible, auteur_id) VALUES 
(1, 'Les Misérables', TRUE, 1),
(2, 'Le Dernier Jour d un Condamne', TRUE, 1),
(3, 'Notre-Dame de Paris', FALSE, 1);
INSERT INTO AUTEUR (nom) VALUES ('Albert Camus');
INSERT INTO AUTEUR (nom) VALUES ('Jean-Paul Sartre') ;
SELECT LAST_INSERT_ID();
INSERT INTO OUVRAGE (id, titre, disponible, auteur_id) 
VALUES (4, 'Livre Orphelin', TRUE, 99);
UPDATE OUVRAGE 
SET disponible = TRUE 
WHERE id = 3;
UPDATE EMPRUNT 
SET date_retour = CURRENT_DATE + INTERVAL 7 day
WHERE date_retour < CURRENT_DATE;
UPDATE OUVRAGE o
SET disponible = FALSE
WHERE EXISTS (
    SELECT 1 FROM EMPRUNT e 
    WHERE e.ouvrage_id = o.id 
    AND e.date_retour >= CURRENT_DATE
);
DELETE FROM AUTEUR WHERE id = 1;
DELETE FROM OUVRAGE WHERE auteur_id = 1;
DELETE FROM AUTEUR WHERE id = 1;
DELETE FROM EMPRUNT 
WHERE date_retour < CURRENT_DATE - INTERVAL 1 year ;
START TRANSACTION;

INSERT INTO ABONNE (id, nom, email) VALUES (1, 'Jean Dupont', 'jean.dupont@example.com');
INSERT INTO EMPRUNT (ouvrage_id, abonne_id, date_emprunt, date_retour) 
VALUES (1, 1, CURRENT_DATE, CURRENT_DATE + INTERVAL 14 day );
COMMIT;

START TRANSACTION;
UPDATE OUVRAGE SET disponible = FALSE WHERE id = 1;
INSERT INTO EMPRUNT (ouvrage_id, abonne_id, date_emprunt, date_retour) 
VALUES (1, 1, CURRENT_DATE, CURRENT_DATE + INTERVAL 14 day );

ROLLBACK;

DELIMITER //
CREATE PROCEDURE emprunter_ouvrage()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Transaction annulée' AS message;
    END;

    START TRANSACTION;

    UPDATE OUVRAGE SET disponible = FALSE WHERE id = 1;

    IF (SELECT COUNT(*) FROM EMPRUNT
        WHERE abonne_id = 1 AND date_retour >= CURRENT_DATE) >= 5 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Limite d''emprunts atteinte';
    END IF;

    INSERT INTO EMPRUNT (ouvrage_id, abonne_id, date_emprunt, date_retour)
    VALUES (1, 1, CURRENT_DATE, CURRENT_DATE + INTERVAL 14 DAY);

    COMMIT;
END //

DELIMITER ;
BEGIN;
SAVEPOINT sp1;
UPDATE OUVRAGE SET disponible = FALSE WHERE id = 1;
SAVEPOINT sp2;
INSERT INTO EMPRUNT(ouvrage_id, abonne_id, date_emprunt, date_retour)
VALUES (1, 1, CURRENT_DATE, CURRENT_DATE + INTERVAL 14 DAY);

ROLLBACK TO sp1; -- Annule l'insertion mais garde l'update
COMMIT;
ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED; 
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE; 
COMMIT;
BEGIN;
UPDATE OUVRAGE SET disponible = FALSE WHERE id = 1;
BEGIN;
UPDATE OUVRAGE SET disponible = FALSE WHERE id = 2;
INSERT INTO OUVRAGE (id, titre, disponible, auteur_id) VALUES 
(101, 'Titre 1', TRUE, 1),
(102, 'Titre 2', TRUE, 2),
(103, 'Titre 3', FALSE, 1);
UPDATE OUVRAGE SET disponible = FALSE 
WHERE id BETWEEN 1 AND 1000;

UPDATE OUVRAGE SET disponible = FALSE 
WHERE id BETWEEN 1001 AND 2000;

