-- ----------------------------------------------------------------
-- This is an attempt to create a full transactional MaNGOS update
-- Now compatible with newer MySql Databases (v1.5)
-- ----------------------------------------------------------------
DROP PROCEDURE IF EXISTS `update_mangos`;

DELIMITER $$

CREATE DEFINER=`root`@`localhost` PROCEDURE `update_mangos`()
BEGIN
    DECLARE bRollback BOOL  DEFAULT FALSE ;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET `bRollback` = TRUE;

    -- Current Values (TODO - must be a better way to do this)
    SET @cCurVersion := (SELECT `version` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
    SET @cCurStructure := (SELECT `structure` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
    SET @cCurContent := (SELECT `content` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);

    -- Expected Values
    SET @cOldVersion = '22';
    SET @cOldStructure = '06';
    SET @cOldContent = '007';

    -- New Values
    SET @cNewVersion = '22';
    SET @cNewStructure = '06';
    SET @cNewContent = '008';
                            -- DESCRIPTION IS 30 Characters MAX
    SET @cNewDescription = 'Rogue_Poison_Quest_Zanzil';

                        -- COMMENT is 150 Characters MAX
    SET @cNewComment = 'Rogue poison quests: 2479 and 2607 no longer reapply Touch of Zanzil; Serge Hinott mixes the cure (emote states), from VMaNGOS';

    -- Evaluate all settings
    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
    SET @oldResult := (SELECT `description` FROM `db_version` WHERE `version`=@cOldVersion AND `structure`=@cOldStructure AND `content`=@cOldContent);
    SET @newResult := (SELECT `description` FROM `db_version` WHERE `version`=@cNewVersion AND `structure`=@cNewStructure AND `content`=@cNewContent);

    IF (@cCurResult = @oldResult) THEN    -- Does the current version match the expected version
        -- APPLY UPDATE
        START TRANSACTION;
        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -
        -- -- PLACE UPDATE SQL BELOW -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -

-- Rogue poison chains, Horde (quests 2478, 2479, 2480) and Alliance (2359,
-- 2607), brought in line with VMaNGOS. Touch of Zanzil itself is fixed in
-- the core (it must not act as a stealth aura); these are the database halves.

-- Hinott's Assistance (2479): accepting it applied Touch of Zanzil (9991)
-- again. The debuff comes from Gallywix's Lockbox in quest 2478, so the
-- quest must not cast it, as in VMaNGOS.
UPDATE `quest_template` SET `SrcSpell` = 0 WHERE `entry` = 2479 AND `SrcSpell` = 9991;

-- The Touch of Zanzil (2607), the same on the Alliance side: the debuff
-- comes from the Duskwood Chest in Klaven's Tower (quest 2359), so
-- accepting 2607 from Mathias Shaw must not cast it again, as in VMaNGOS.
UPDATE `quest_template` SET `SrcSpell` = 0 WHERE `entry` = 2607 AND `SrcSpell` = 9991;

-- Hinott's Assistance (2480): Serge Hinott (2391) now mixes the cure at
-- his workbenches (use and work emote states), says his line, walks back to
-- his spot and completes the quest. His quest-giver flag is off meanwhile,
-- so a second rogue cannot start the event over the first. Order, spots and
-- timings from VMaNGOS's sniffed start script. The old script only moved him
-- and left him away from his spot. VMaNGOS also spawns two Chemical Bomb
-- traps (130358, Chemical Peel 10253: damage and a transform) at 33 s; they
-- are left out: in this core an unowned trap makes every hostile unit in
-- 40 yd cast the spell itself, so the bombs set the town guards on each other.
DELETE FROM `db_scripts` WHERE `script_type` = 0 AND `id` = 2480;
INSERT INTO `db_scripts` (`script_type`, `id`, `delay`, `command`, `datalong`, `datalong2`, `buddy_entry`, `search_radius`, `data_flags`, `dataint`, `dataint2`, `dataint3`, `dataint4`, `x`, `y`, `z`, `o`, `comments`) VALUES
(0, 2480, 0, 29, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Remove quest giver flag'),
(0, 2480, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, -7.51821, -905.526, 57.5456, 0, 'Hinott''s Assistance: Serge Hinott - Move to the first workbench'),
(0, 2480, 2, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4.7822, 'Hinott''s Assistance: Serge Hinott - Face the workbench'),
(0, 2480, 3, 1, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Emote state STATE_USESTANDING_NOSHEATHE'),
(0, 2480, 6, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Clear emote state'),
(0, 2480, 6, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, -4.75248, -905.37, 57.5453, 0, 'Hinott''s Assistance: Serge Hinott - Move to the second workbench'),
(0, 2480, 8, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4.7473, 'Hinott''s Assistance: Serge Hinott - Face the workbench'),
(0, 2480, 10, 1, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Emote state STATE_USESTANDING_NOSHEATHE'),
(0, 2480, 13, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Clear emote state'),
(0, 2480, 18, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, -4.51855, -902.432, 57.5444, 0, 'Hinott''s Assistance: Serge Hinott - Move to the table'),
(0, 2480, 20, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.139626, 'Hinott''s Assistance: Serge Hinott - Face the table'),
(0, 2480, 23, 1, 69, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Emote state STATE_USESTANDING'),
(0, 2480, 26, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Clear emote state'),
(0, 2480, 31, 1, 173, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Emote state STATE_WORK_NOSHEATHE'),
(0, 2480, 32, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Clear emote state'),
(0, 2480, 36, 0, 0, 0, 0, 0, 0, 2000000026, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Say text'),
(0, 2480, 36, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Emote ONESHOT_TALK'),
(0, 2480, 39, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, -9.28586, -905.473, 57.5575, 0, 'Hinott''s Assistance: Serge Hinott - Move back to his spot'),
(0, 2480, 42, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.37881, 'Hinott''s Assistance: Serge Hinott - Face his spawn orientation'),
(0, 2480, 44, 7, 2480, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Complete quest 2480'),
(0, 2480, 45, 29, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Hinott''s Assistance: Serge Hinott - Add quest giver flag');

        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -
        -- -- PLACE UPDATE SQL ABOVE -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -

        -- If we get here ok, commit the changes
        IF bRollback = TRUE THEN
            ROLLBACK;
            SHOW ERRORS;
            SELECT '* UPDATE FAILED *' AS `===== Status =====`,@cCurResult AS `===== DB is on Version: =====`;
        ELSE
            COMMIT;
            -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -
            -- UPDATE THE DB VERSION
            -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -
            INSERT INTO `db_version` VALUES (@cNewVersion, @cNewStructure, @cNewContent, @cNewDescription, @cNewComment);
            SET @newResult := (SELECT `description` FROM `db_version` WHERE `version`=@cNewVersion AND `structure`=@cNewStructure AND `content`=@cNewContent);

            SELECT '* UPDATE COMPLETE *' AS `===== Status =====`,@newResult AS `===== DB is now on Version =====`;
        END IF;
    ELSE    -- Current version is not the expected version
        IF (@cCurResult = @newResult) THEN    -- Does the current version match the new version
            SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,@cCurResult AS `===== DB is already on Version =====`;
        ELSE    -- Current version is not one related to this update
            IF(@cCurResult IS NULL) THEN    -- Something has gone wrong
                SELECT '* UPDATE FAILED *' AS `===== Status =====`,'Unable to locate DB Version Information' AS `============= Error Message =============`;
            ELSE
                IF(@oldResult IS NULL) THEN    -- Something has gone wrong
                    SET @cCurVersion := (SELECT `version` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurStructure := (SELECT `STRUCTURE` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurContent := (SELECT `Content` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurOutput = CONCAT(@cCurVersion, '_', @cCurStructure, '_', @cCurContent, ' - ',@cCurResult);
                    SET @oldResult = CONCAT('Rel',@cOldVersion, '_', @cOldStructure, '_', @cOldContent, ' - ','IS NOT APPLIED');
                    SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,@oldResult AS `=== Expected ===`,@cCurOutput AS `===== Found Version =====`;
                ELSE
                    SET @cCurVersion := (SELECT `version` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurStructure := (SELECT `STRUCTURE` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurContent := (SELECT `Content` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurOutput = CONCAT(@cCurVersion, '_', @cCurStructure, '_', @cCurContent, ' - ',@cCurResult);
                    SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,@oldResult AS `=== Expected ===`,@cCurOutput AS `===== Found Version =====`;
                END IF;
            END IF;
        END IF;
    END IF;
END $$

DELIMITER ;

-- Execute the procedure
CALL update_mangos();

-- Drop the procedure
DROP PROCEDURE IF EXISTS `update_mangos`;
