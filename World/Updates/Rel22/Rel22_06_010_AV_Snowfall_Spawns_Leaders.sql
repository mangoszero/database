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
    SET @cOldContent = '009';

    -- New Values
    SET @cNewVersion = '22';
    SET @cNewStructure = '06';
    SET @cNewContent = '010';
                            -- DESCRIPTION IS 30 Characters MAX
    SET @cNewDescription = 'AV_Snowfall_Spawns_Leaders';

                        -- COMMENT is 150 Characters MAX
    SET @cNewComment = 'Alterac Valley: Snowfall banner can be assaulted, stray static spawns removed or bound, bowmen shoot, the four leaders use SD3 scripts';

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

-- Alterac Valley (map 30).

-- Snowfall Graveyard could not be assaulted. The neutral Snowfall Banner
-- (180418) is a goober, and Spell::EffectOpenLock passes a click on a goober
-- to the battleground only when data16 (isBattlegroundObject) is set, as it
-- is on the Arathi Basin banners 180087-180091. The Opening cast went
-- through and the graveyard stayed neutral.
UPDATE `gameobject_template` SET `data16` = 1 WHERE `entry` = 180418;

-- Static spawns of creatures that the battleground spawns itself, through
-- creature_battleground events. They stood there from the start, whatever
-- the state of their node, mine or upgrade level, and some of them stood
-- twice. VMaNGOS spawns none of them statically. None of them has rows in
-- creature_addon, creature_movement, creature_linking,
-- game_event_creature(_data) or pool_creature.
-- Marshals and warmasters: events 52-59 spawn them in the generals' rooms.
-- Four of these stood at the Alliance bunkers, five a second time in the rooms.
DELETE FROM `creature` WHERE `guid` IN (54289, 54290, 54291, 54292, 54293, 54297, 54298, 54302, 54303);
-- Coldtooth Mine bosses Taskmaster Snivvle, Aggi Rumblestomp and Masha
-- Swiftcut: event 47 spawns the one of the mine's owner.
DELETE FROM `creature` WHERE `guid` IN (49817, 53039, 53040);
-- Stormpike Defenders, Frostwolf Guardians and the Seasoned, Veteran and
-- Champion Defenders: events 15-21, one set per upgrade level.
DELETE FROM `creature` WHERE `guid` IN (51911, 51912, 51913, 51914, 51915, 51916, 51917,
    51926, 51927, 51928, 51929, 51930, 51931, 51932, 51933, 51934, 51935,
    51936, 51937, 51938, 51939, 51940, 51941, 51942, 51943, 51944, 51945,
    53603, 53605, 53606, 53607, 53608, 53621, 53622);
-- Frostwolf Bowmen: events 11-14 (the towers).
DELETE FROM `creature` WHERE `guid` IN (53611, 53612, 53613);
-- Seasoned and Champion mine units, which no event spawns (VMaNGOS has none).
DELETE FROM `creature` WHERE `guid` IN (53655, 53656, 53657, 53658, 53660, 53661, 53662, 53663, 53664, 53665);
-- Coldtooth Mine: kobolds and both teams' miners at spots that none of the
-- mine's events (51) use. The events hold the full population of each owner.
DELETE FROM `creature` WHERE `guid` IN (48311, 49581, 49582, 49583, 49584, 49585, 49586, 49587, 49588,
    49589, 49590, 49591, 49592, 53041, 53042, 53044, 53045, 53217, 53218,
    53219, 53220, 53221, 53222, 53223);

-- Irondeep Mine: these troggs are the neutral population of 26 of the mine's
-- 107 spots (each team's population, events 50/0 and 50/1, has all 107; the
-- neutral one, 50/2, had 81). Without their event they stayed in the mine
-- after a team took it.
DELETE FROM `creature_battleground` WHERE `guid` IN (150720, 150722, 150739, 150741, 150861, 150866,
    150869, 150870, 150871, 150872, 150873, 150874, 150875, 150877, 150878,
    150884, 150892, 150896, 150898, 150900, 150901, 150903, 150904, 150905,
    150908, 150909);
INSERT INTO `creature_battleground` (`guid`, `event1`, `event2`) VALUES
(150720, 50, 2), (150722, 50, 2), (150739, 50, 2), (150741, 50, 2),         -- Irondeep Trogg
(150861, 50, 2), (150866, 50, 2), (150869, 50, 2), (150870, 50, 2),         -- Irondeep Shaman
(150871, 50, 2), (150872, 50, 2), (150873, 50, 2), (150874, 50, 2),
(150875, 50, 2), (150877, 50, 2), (150878, 50, 2), (150884, 50, 2),
(150892, 50, 2), (150896, 50, 2), (150898, 50, 2), (150900, 50, 2),
(150901, 50, 2), (150903, 50, 2), (150904, 50, 2), (150905, 50, 2),
(150908, 50, 2), (150909, 50, 2);

-- The marshals and warmasters join their general when he is attacked, and
-- Drek'Thar's wolves Drakan and Duros join him and come back when he resets.
-- As in CMaNGOS (classic-db), without its flag 16384, which MaNGOS Zero
-- does not have.
DELETE FROM `creature_linking_template` WHERE `map` = 30 AND `entry` IN (12121, 12122, 14762, 14763, 14764, 14765, 14772, 14773, 14776, 14777);
INSERT INTO `creature_linking_template` (`entry`, `map`, `master_entry`, `flag`, `search_range`) VALUES
(14762, 30, 11948, 1, 0),   -- Dun Baldar North Marshal -> Vanndar Stormpike
(14763, 30, 11948, 1, 0),   -- Dun Baldar South Marshal -> Vanndar Stormpike
(14764, 30, 11948, 1, 0),   -- Icewing Marshal -> Vanndar Stormpike
(14765, 30, 11948, 1, 0),   -- Stonehearth Marshal -> Vanndar Stormpike
(14772, 30, 11946, 1, 0),   -- East Frostwolf Warmaster -> Drek'Thar
(14773, 30, 11946, 1, 0),   -- Iceblood Warmaster -> Drek'Thar
(14776, 30, 11946, 1, 0),   -- Tower Point Warmaster -> Drek'Thar
(14777, 30, 11946, 1, 0),   -- West Frostwolf Warmaster -> Drek'Thar
(12121, 30, 11946, 5, 0),   -- Drakan -> Drek'Thar
(12122, 30, 11946, 5, 0);   -- Duros -> Drek'Thar

-- Stormpike and Frostwolf Bowmen never shot: their "Cast Shoot" event only
-- set the ranged weapon model. They cast Shoot (22121) on their target, as
-- in VMaNGOS.
UPDATE `creature_ai_scripts` SET `action2_type` = 11, `action2_param1` = 22121, `action2_param2` = 1
WHERE `id` IN (1335802, 1335902) AND `action2_type` = 0;

-- Vanndar Stormpike, Drek'Thar, Captain Balinda Stonehearth and Captain
-- Galvangar move from EventAI to the SD3 scripts in
-- scripts/battlegrounds/alterac_valley.cpp (spells, timers, leash and texts
-- as in VMaNGOS). The texts are their 1.12 broadcast texts.
DELETE FROM `script_texts` WHERE `entry` BETWEEN -1030023 AND -1030000;
INSERT INTO `script_texts` (`entry`, `content_default`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
(-1030000, 'Soldiers of Stormpike, your General is under attack! I require aid! Come! Come! Slay these mangy Frostwolf dogs.', 0, 1, 0, 0, 'vanndar SAY_VANNDAR_AGGRO'),
(-1030001, 'You\'ll never get me out of me bunker, heathens!', 0, 1, 0, 0, 'vanndar SAY_VANNDAR_LEASH'),
(-1030002, 'Why don\'t ya try again without yer cheap tactics, pansies! Or are you too chicken???', 0, 1, 0, 0, 'vanndar SAY_VANNDAR_EVADE'),
(-1030003, 'The Stormpike clan bows to no one, especially the horde!', 0, 1, 0, 0, 'vanndar SAY_VANNDAR_FIGHT_1'),
(-1030004, 'Your attacks are weak!  Go practice on some rabbits and come back when you\'re stronger.', 0, 1, 0, 0, 'vanndar SAY_VANNDAR_FIGHT_2'),
(-1030005, 'Is that the best you can do?', 0, 1, 0, 0, 'vanndar SAY_VANNDAR_FIGHT_3'),
(-1030006, 'It\'ll take more than you rabble to bring me down!', 0, 1, 0, 0, 'vanndar SAY_VANNDAR_FIGHT_4'),
(-1030007, 'We will not be swayed from our mission!', 0, 1, 0, 0, 'vanndar SAY_VANNDAR_FIGHT_5'),
(-1030008, 'We, the Alliance, will prevail!', 0, 1, 0, 0, 'vanndar SAY_VANNDAR_FIGHT_6'),
(-1030009, 'Stormpike filth! In my keep?! Slay them all!', 0, 1, 0, 0, 'drekthar SAY_DREKTHAR_AGGRO'),
(-1030010, 'You seek to draw the General of the Frostwolf legion out from his fortress? PREPOSTEROUS!', 0, 1, 0, 0, 'drekthar SAY_DREKTHAR_LEASH'),
(-1030011, 'Stormpike weaklings, face me in my fortress - if you dare!', 0, 1, 0, 0, 'drekthar SAY_DREKTHAR_EVADE'),
(-1030012, 'You cannot defeat the Frostwolf clan!', 0, 1, 0, 0, 'drekthar SAY_DREKTHAR_FIGHT_1'),
(-1030013, 'Your spirits are weak, and your blows are weaker!', 0, 1, 0, 0, 'drekthar SAY_DREKTHAR_FIGHT_2'),
(-1030014, 'Your attacks are slowed by the cold, I think!', 0, 1, 0, 0, 'drekthar SAY_DREKTHAR_FIGHT_3'),
(-1030015, 'If you will not leave Alterac Valley on your own, then the Frostwolves will force you out!', 0, 1, 0, 0, 'drekthar SAY_DREKTHAR_FIGHT_4'),
(-1030016, 'You are no match for the strength of the Horde!', 0, 1, 0, 0, 'drekthar SAY_DREKTHAR_FIGHT_5'),
(-1030017, 'Today, you will meet your ancestors!', 0, 1, 0, 0, 'drekthar SAY_DREKTHAR_FIGHT_6'),
(-1030018, 'Begone, uncouth scum!  The Alliance shall prevail in Alterac Valley!', 0, 1, 0, 0, 'balinda SAY_BALINDA_AGGRO'),
(-1030019, 'Take heart, Alliance!  Throw these villains from Alterac Valley!', 0, 1, 0, 0, 'balinda SAY_BALINDA_HALF_HEALTH'),
(-1030020, 'Filthy Frostwolf cowards! If you want a fight, you\'ll have to come to me!', 0, 1, 0, 0, 'balinda SAY_BALINDA_LEASH'),
(-1030021, 'Die!  Your kind has no place in Alterac Valley!', 0, 1, 0, 0, 'galvangar SAY_GALVANGAR_AGGRO'),
(-1030022, 'Now is the time to attack!  For the Horde!', 0, 1, 0, 0, 'galvangar SAY_GALVANGAR_HALF_HEALTH'),
(-1030023, 'I\'ll never fall for that, fool! If you want a battle, it will be on my terms and in my lair.', 0, 1, 0, 0, 'galvangar SAY_GALVANGAR_LEASH');

DELETE FROM `script_binding` WHERE `ScriptName` IN ('boss_vanndar_stormpike', 'boss_drekthar', 'boss_balinda_stonehearth', 'boss_galvangar');
INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
(0, 'boss_vanndar_stormpike', 11948, 0),
(0, 'boss_drekthar', 11946, 0),
(0, 'boss_balinda_stonehearth', 11949, 0),
(0, 'boss_galvangar', 11947, 0);

UPDATE `creature_template` SET `AIName` = '' WHERE `entry` IN (11946, 11947, 11948, 11949);
DELETE FROM `creature_ai_scripts` WHERE `creature_id` IN (11946, 11947, 11948, 11949);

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
