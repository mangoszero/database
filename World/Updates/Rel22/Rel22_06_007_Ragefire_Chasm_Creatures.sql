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
    SET @cOldContent = '006';

    -- New Values
    SET @cNewVersion = '22';
    SET @cNewStructure = '06';
    SET @cNewContent = '007';
                            -- DESCRIPTION IS 30 Characters MAX
    SET @cNewDescription = 'Ragefire_Chasm_Creatures';

                        -- COMMENT is 150 Characters MAX
    SET @cNewComment = 'Ragefire Chasm: Bazzalan''s poison, Oggleflint''s Cleave, shaman, elemental and Jergosh casts, linked packs and the Warlock''s flee, from VMaNGOS';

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

-- Ragefire Chasm creatures, brought in line with VMaNGOS (world DB release
-- db-f57cf82) and the abilities Wowhead Classic lists.

-- Bazzalan (11519): Poison Proc (3616), as in VMaNGOS and CMaNGOS. His melee
-- hits get a 15% chance to apply Poison (744), 12 nature damage every 3
-- seconds for 30 seconds. Poison is the one ability Wowhead Classic lists.
UPDATE `creature_template_addon` SET `auras` = '3616' WHERE `entry` = 11519;

-- Oggleflint (11517): Cleave 5532 (weapon damage +10, 2 targets, 6 second
-- cooldown), as in VMaNGOS and on Wowhead Classic, not 15584 (weapon
-- damage +30, 3 targets).
UPDATE `creature_spells` SET `spellId_1` = 5532 WHERE `entry` = 115170 AND `spellId_1` = 15584;

-- Ragefire Shaman (11319): Lightning Bolt between melee swings, first after
-- 2 to 7 seconds and then every 7 to 11 seconds, as in VMaNGOS. It was its
-- main ranged spell, cast every 2 seconds from range.
UPDATE `creature_spells` SET `castFlags_2` = 0, `delayInitialMin_2` = 2, `delayInitialMax_2` = 7, `delayRepeatMin_2` = 7, `delayRepeatMax_2` = 11
WHERE `entry` = 113190 AND `spellId_2` = 9532;

-- Molten Elemental (11321): the permanent Fire Shield 18268 (fire damage
-- around it every 5 seconds), as in VMaNGOS and CMaNGOS. EventAI cast the
-- 10 minute Fire Shield 18968 (every 3 seconds) and recast it when it was
-- gone; that was all its EventAI did.
UPDATE `creature_template_addon` SET `auras` = '18268' WHERE `entry` = 11321;
DELETE FROM `creature_ai_scripts` WHERE `creature_id` = 11321;
UPDATE `creature_template` SET `AIName` = '' WHERE `Entry` = 11321;

-- Jergosh the Invoker (11518): Immolate on his current target, first after
-- 3 to 4 seconds, and Curse of Weakness first after 5 to 12 seconds, both
-- on a 7 to 16 second timer and only on a target without them, as in
-- VMaNGOS. Immolate went on a random player, first after 14 seconds.
UPDATE `creature_spells` SET `castTarget_1` = 1, `delayInitialMin_1` = 3, `delayInitialMax_1` = 4, `delayRepeatMin_1` = 7, `delayRepeatMax_1` = 16,
    `delayInitialMin_2` = 5, `delayInitialMax_2` = 12
WHERE `entry` = 115180 AND `spellId_1` = 20800 AND `spellId_2` = 18267;

-- Packs that pull together, from VMaNGOS's creature_groups (aggro together).
-- Flag 3 = FLAG_AGGRO_ON_AGGRO | FLAG_TO_AGGRO_ON_AGGRO: pulling any member
-- pulls its master and the other members. Oggleflint brings a trogg and a
-- shaman, Jergosh two cultists. VMaNGOS's spawn 642 has no Zero spawn, so
-- that one member is left out.
DELETE FROM `creature_linking` WHERE `guid` IN (38049, 38050, 43579, 43581, 43583, 48643, 48645, 48649, 48654, 48656, 48660, 48665, 48666, 48667, 48678, 48688, 48689, 48690, 48691, 48692, 48693, 48699, 48701, 48708, 48709, 48712, 48714, 48715, 48716, 48719, 48720, 48722, 48724, 48725, 48732, 48737, 48739, 48741, 48745);
INSERT INTO `creature_linking` (`guid`, `master_guid`, `flag`) VALUES
(43579, 42629, 3),
(38049, 43580, 3),
(43581, 43580, 3),
(43583, 43582, 3),
(38050, 48637, 3),
(48643, 48644, 3),
(48645, 48644, 3),
(48649, 48652, 3),
(48656, 48652, 3),
(48654, 48653, 3),
(48660, 48657, 3),
(48666, 48657, 3),
(48665, 48671, 3),
(48667, 48671, 3),
(48678, 48677, 3),
(48689, 48687, 3),
(48688, 48694, 3),
(48691, 48695, 3),
(48690, 48696, 3),
(48699, 48700, 3),
(48701, 48702, 3),
(48692, 48705, 3),
(48693, 48705, 3),
(48709, 48710, 3),
(48708, 48711, 3),
(48712, 48713, 3),
(48715, 48717, 3),
(48722, 48717, 3),
(48714, 48718, 3),
(48716, 48718, 3),
(48719, 48721, 3),
(48720, 48721, 3),
(48724, 48723, 3),
(48732, 48728, 3),
(48725, 48731, 3),
(48737, 48740, 3),
(48741, 48740, 3),
(48739, 48744, 3),
(48745, 48744, 3);

-- Searing Blade Warlock (11324): flees at 15% health, as in VMaNGOS.
DELETE FROM `creature_ai_scripts` WHERE `id` = 1132401;
INSERT INTO `creature_ai_scripts` (`id`, `creature_id`, `event_type`, `event_inverse_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action1_type`, `action1_param1`, `action1_param2`, `action1_param3`, `action2_type`, `action2_param1`, `action2_param2`, `action2_param3`, `action3_type`, `action3_param1`, `action3_param2`, `action3_param3`, `comment`) VALUES
(1132401, 11324, 2, 0, 100, 0, 15, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Searing Blade Warlock - Flee at 15% HP');

-- Ragefire Trogg (11318): its flee row fires at 25% health; say so.
UPDATE `creature_ai_scripts` SET `comment` = 'Ragefire Trogg - Flee at 25% HP' WHERE `id` = 1131802;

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
