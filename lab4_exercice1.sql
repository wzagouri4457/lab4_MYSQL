DELIMITER //

CREATE PROCEDURE emprunter_ouvrage()
BEGIN
    DECLARE v_ouvrage_id INT DEFAULT 1;
    DECLARE v_abonne_id INT DEFAULT 1;
    DECLARE v_disponible BOOLEAN;
    DECLARE v_nb_emprunts INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Erreur : transaction annulée' AS message;
    END;

    START TRANSACTION;

    -- 1. Vérifier disponibilité
    SELECT disponible INTO v_disponible FROM OUVRAGE WHERE id = v_ouvrage_id;
    IF NOT v_disponible THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ouvrage non disponible';
    END IF;

    -- 2. Vérifier limite d'emprunts
    SELECT COUNT(*) INTO v_nb_emprunts FROM EMPRUNT
    WHERE abonne_id = v_abonne_id AND date_retour >= CURRENT_DATE;
    IF v_nb_emprunts >= 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Limite de 5 emprunts atteinte';
    END IF;

    -- 3. Mettre à jour disponibilité
    UPDATE OUVRAGE SET disponible = FALSE WHERE id = v_ouvrage_id;

    -- 4. Créer l'emprunt
    INSERT INTO EMPRUNT (ouvrage_id, abonne_id, date_emprunt, date_retour)
    VALUES (v_ouvrage_id, v_abonne_id, CURRENT_DATE, CURRENT_DATE + INTERVAL 14 DAY);

    COMMIT;
    SELECT CONCAT('Emprunt réussi pour l''ouvrage ', v_ouvrage_id) AS message;
END //

DELIMITER ;
SHOW PROCEDURE STATUS WHERE Db = 'bibliotheque';

