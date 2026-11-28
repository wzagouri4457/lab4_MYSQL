DELIMITER //

CREATE PROCEDURE retourner_ouvrage()
BEGIN
    DECLARE v_ouvrage_id INT DEFAULT 1;
    DECLARE v_abonne_id INT DEFAULT 1;
    DECLARE v_date_retour DATE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Erreur lors du retour : transaction annulée' AS message;
    END;

    START TRANSACTION;

    -- 1. Trouver l'emprunt actif
    SELECT date_retour INTO v_date_retour FROM EMPRUNT
    WHERE ouvrage_id = v_ouvrage_id AND abonne_id = v_abonne_id
    AND date_retour >= CURRENT_DATE
    LIMIT 1;

    IF v_date_retour IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Aucun emprunt actif trouvé';
    END IF;

    -- 2. Gérer le retard (exemple : ajouter une note ou une amende)
    IF CURRENT_DATE > v_date_retour THEN
        SELECT CONCAT('Retour en retard de ', DATEDIFF(CURRENT_DATE, v_date_retour), ' jours') AS message;
        -- Ici, on pourrait insérer dans une table AMENDE
    END IF;

    -- 3. Supprimer l'emprunt (ou mettre à jour un statut)
    DELETE FROM EMPRUNT
    WHERE ouvrage_id = v_ouvrage_id AND abonne_id = v_abonne_id;

    -- 4. Remettre l'ouvrage en disponibilité
    UPDATE OUVRAGE SET disponible = TRUE WHERE id = v_ouvrage_id;

    COMMIT;
    SELECT CONCAT('Retour enregistré pour l''ouvrage ', v_ouvrage_id) AS message;
END //

DELIMITER ;