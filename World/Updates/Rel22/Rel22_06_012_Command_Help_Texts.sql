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
    SET @cOldContent = '011';

    -- New Values
    SET @cNewVersion = '22';
    SET @cNewStructure = '06';
    SET @cNewContent = '012';
                            -- DESCRIPTION IS 30 Characters MAX
    SET @cNewDescription = 'Command_Help_Texts';

                        -- COMMENT is 150 Characters MAX
    SET @cNewComment = 'Help texts for all commands that had none, corrected texts, and rows of removed commands deleted';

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

-- Descriptions for the commands that had no help text.
DELETE FROM `command` WHERE `command_text` IN (
    'cometome', 'debug getitemstate', 'debug lootrecipient',
    'debug minion', 'debug play movie', 'debug send buyerror',
    'debug send channelnotify', 'debug send chatmmessage', 'debug send equiperror',
    'debug send opcode', 'debug send poi', 'debug send qinvalidmsg',
    'debug send qpartymsg', 'debug send sellerror', 'debug send spellfail',
    'debug setaurastate', 'debug spellcheck', 'debug uws',
    'gobject anim', 'gobject lootstate', 'gobject state',
    'list auras', 'list players', 'mmap',
    'mmap loadedtiles', 'mmap loc', 'mmap path',
    'mmap stats', 'mmap testarea', 'mmap testheight',
    'modify tp', 'npc changeentry', 'npc watch',
    'reload all_gossips', 'reload areatrigger_quest_end', 'reload areatrigger_tavern',
    'reload areatrigger_teleport', 'reload autobroadcast', 'reload command',
    'reload conditions', 'reload creature_ai_scripts', 'reload creature_ai_summons',
    'reload creature_ai_texts', 'reload creature_battleground', 'reload creature_loot_template',
    'reload creature_quest_end', 'reload creature_quest_start', 'reload creature_spells',
    'reload creature_template_classlevelstats', 'reload db_script_string', 'reload dbscripts_on_creature_death',
    'reload dbscripts_on_creature_spell', 'reload dbscripts_on_event', 'reload dbscripts_on_go_use',
    'reload dbscripts_on_gossip', 'reload dbscripts_on_quest_end', 'reload dbscripts_on_quest_start',
    'reload dbscripts_on_spell', 'reload disables', 'reload disenchant_loot_template',
    'reload fishing_loot_template', 'reload game_graveyard_zone', 'reload game_tele',
    'reload gameobject_battleground', 'reload gameobject_loot_template', 'reload gameobject_quest_end',
    'reload gameobject_quest_start', 'reload gossip_menu', 'reload gossip_menu_option',
    'reload item_enchantment_template', 'reload item_loot_template', 'reload item_required_target',
    'reload locales_command', 'reload locales_creature', 'reload locales_gameobject',
    'reload locales_gossip_menu_option', 'reload locales_item', 'reload locales_npc_text',
    'reload locales_page_text', 'reload locales_points_of_interest', 'reload locales_quest',
    'reload mail_loot_template', 'reload mangos_string', 'reload npc_text',
    'reload npc_trainer', 'reload npc_vendor', 'reload page_text',
    'reload pickpocketing_loot_template', 'reload points_of_interest', 'reload quest_template',
    'reload reference_loot_template', 'reload reputation_reward_rate', 'reload reputation_spillover_template',
    'reload reserved_name', 'reload script_binding', 'reload skill_fishing_base_level',
    'reload skinning_loot_template', 'reload spell_affect', 'reload spell_area',
    'reload spell_bonus_data', 'reload spell_chain', 'reload spell_elixir',
    'reload spell_learn_spell', 'reload spell_linked', 'reload spell_pet_auras',
    'reload spell_proc_event', 'reload spell_proc_item_enchant', 'reload spell_script_target',
    'reload spell_target_position', 'reload spell_threats', 'select clear',
    'select player', 'server resetallraid');
INSERT INTO `command` (`command_text`, `security`, `help_text`) VALUES
('cometome', 3, 'Syntax: .cometome\n\nMake the selected creature walk to you. It returns to its normal movement afterwards.'),
('debug getitemstate', 3, 'Syntax: .debug getitemstate unchanged|changed|new|removed|queue|all\n\nList the items of the selected player (or yours) that are in the given save state. Use queue to list the items waiting to be saved, or all to check the inventory for errors.'),
('debug lootrecipient', 2, 'Syntax: .debug lootrecipient\n\nShow which player or group owns the loot of the selected creature.'),
('debug minion', 2, 'Syntax: .debug minion\n\nShow the pets, guardians, totems and charmed units of the selected player (or yours), with the maps they are on.'),
('debug play movie', 1, 'Syntax: .debug play movie #movieid\n\nPlay movie #movieid for you. Has no effect in this version: the 1.12 client has no movies.'),
('debug send buyerror', 3, 'Syntax: .debug send buyerror #error\n\nSend yourself the vendor purchase error with number #error.'),
('debug send channelnotify', 3, 'Syntax: .debug send channelnotify #type\n\nSend yourself the chat channel notification with number #type (0..255).'),
('debug send chatmmessage', 3, 'Syntax: .debug send chatmmessage #type\n\nSend yourself a chat message of type #type (0..255).'),
('debug send equiperror', 3, 'Syntax: .debug send equiperror #error\n\nSend yourself the inventory error with number #error.'),
('debug send opcode', 3, 'Syntax: .debug send opcode\n\nSend the packet described in the server-side file opcode.txt to the selected player (or you).'),
('debug send poi', 3, 'Syntax: .debug send poi #icon #flags\n\nMark the position of the selected unit on your map, with icon #icon and flags #flags.'),
('debug send qinvalidmsg', 3, 'Syntax: .debug send qinvalidmsg #message\n\nSend yourself the reason with number #message why a quest cannot be taken.'),
('debug send qpartymsg', 3, 'Syntax: .debug send qpartymsg #message\n\nSend yourself the quest sharing result with number #message.'),
('debug send sellerror', 3, 'Syntax: .debug send sellerror #error\n\nSend yourself the vendor sale error with number #error.'),
('debug send spellfail', 3, 'Syntax: .debug send spellfail #reason [#arg1 [#arg2]]\n\nSend yourself the spell cast error with number #reason (0..255).'),
('debug setaurastate', 3, 'Syntax: .debug setaurastate #state\n\nSet aura state #state on the selected unit. A negative #state removes that state, 0 removes all of them.'),
('debug spellcheck', 4, 'Syntax: .debug spellcheck\n\nCompare the spell data the server code expects with the client data, using table `spell_check`. The result is in the server log.'),
('debug uws', 3, 'Syntax: .debug uws #worldstate #value\n\nSend yourself world state #worldstate with value #value. Nothing changes on the server.'),
('gobject anim', 2, 'Syntax: .gobject anim #guid #animation\n\nPlay custom animation #animation of the gameobject with guid #guid. A negative #animation plays the despawn animation.'),
('gobject lootstate', 2, 'Syntax: .gobject lootstate #guid [#state]\n\nShow the loot state of the gameobject with guid #guid, or set it to #state.'),
('gobject state', 2, 'Syntax: .gobject state #guid [#state]\n\nShow the state (open, closed) of the gameobject with guid #guid, or set it to #state.'),
('list auras', 3, 'Syntax: .list auras\n\nList all auras on the selected unit, with duration, stacks and caster.'),
('list players', 3, 'Syntax: .list players [#limit]\n\nList the online players with level, map and zone. #limit is the maximum number shown, 100 by default.'),
('mmap', 3, 'Syntax: .mmap [on|off]\n\nShow whether pathfinding is enabled on the server, or turn it on or off.'),
('mmap loadedtiles', 2, 'Syntax: .mmap loadedtiles\n\nList the pathfinding tiles that are loaded for your map.'),
('mmap loc', 2, 'Syntax: .mmap loc\n\nShow the pathfinding tile you are standing on.'),
('mmap path', 2, 'Syntax: .mmap path [go [straight]|straight|to_me]\n\nShow the path from you to the selected unit. Use go to walk along it, straight for a straight path, or to_me for the path from the unit to you. The points are visible in GM mode only.'),
('mmap stats', 2, 'Syntax: .mmap stats\n\nShow pathfinding statistics: loaded maps and tiles, and the mesh size of your map.'),
('mmap testarea', 2, 'Syntax: .mmap testarea [#radius]\n\nCalculate the paths to you from all creatures within #radius yards (40 by default) and show the time it took.'),
('mmap testheight', 2, 'Syntax: .mmap testheight [#radius]\n\nMark up to 100 random reachable points within #radius yards (at most 40) of the selected unit and show the time it took. Without #radius, the wander distance of the creature is used.'),
('modify tp', 1, 'Syntax: .modify tp #amount\n\nSet the free talent points of the selected player to #amount. They are recalculated at the next level up, login or quest reward.'),
('npc changeentry', 3, 'Syntax: .npc changeentry #entry\n\nTurn the selected creature into creature #entry until it respawns.'),
('npc watch', 2, 'Syntax: .npc watch\n\nShow live data of the selected creature: guid, position, grid, movement and combat state.'),
('reload all_gossips', 3, 'Syntax: .reload all_gossips\n\nReload `dbscripts_on_gossip`, `gossip_menu`, `gossip_menu_option` and `points_of_interest`.'),
('reload areatrigger_quest_end', 3, 'Syntax: .reload areatrigger_quest_end\n\nReload the area triggers that complete quests, from table `quest_relations`.'),
('reload areatrigger_tavern', 3, 'Syntax: .reload areatrigger_tavern\n\nReload the `areatrigger_tavern` table.'),
('reload areatrigger_teleport', 3, 'Syntax: .reload areatrigger_teleport\n\nReload the `areatrigger_teleport` table.'),
('reload autobroadcast', 3, 'Syntax: .reload autobroadcast\n\nReload the automatic server messages, from table `autobroadcast`.'),
('reload command', 3, 'Syntax: .reload command\n\nReload the `command` table.'),
('reload conditions', 3, 'Syntax: .reload conditions\n\nReload the `conditions` table.'),
('reload creature_ai_scripts', 3, 'Syntax: .reload creature_ai_scripts\n\nReload the `creature_ai_scripts` table.'),
('reload creature_ai_summons', 3, 'Syntax: .reload creature_ai_summons\n\nReload the `creature_ai_summons` table.'),
('reload creature_ai_texts', 3, 'Syntax: .reload creature_ai_texts\n\nReload the `creature_ai_texts` table.'),
('reload creature_battleground', 3, 'Syntax: .reload creature_battleground\n\nReload the `creature_battleground` table. This also reloads `gameobject_battleground`.'),
('reload creature_loot_template', 3, 'Syntax: .reload creature_loot_template\n\nReload the `creature_loot_template` table.'),
('reload creature_quest_end', 3, 'Syntax: .reload creature_quest_end\n\nReload the creatures that end quests, from table `quest_relations`.'),
('reload creature_quest_start', 3, 'Syntax: .reload creature_quest_start\n\nReload the creatures that start quests, from table `quest_relations`.'),
('reload creature_spells', 3, 'Syntax: .reload creature_spells\n\nReload the `creature_spells` table.'),
('reload creature_template_classlevelstats', 3, 'Syntax: .reload creature_template_classlevelstats\n\nReload the `creature_template_classlevelstats` table.'),
('reload db_script_string', 3, 'Syntax: .reload db_script_string\n\nReload the `db_script_string` table.'),
('reload dbscripts_on_creature_death', 3, 'Syntax: .reload dbscripts_on_creature_death\n\nReload the scripts that run when a creature dies, from table `db_scripts`.'),
('reload dbscripts_on_creature_spell', 3, 'Syntax: .reload dbscripts_on_creature_spell\n\nReload the scripts that run when a creature casts a spell from its spell list, from table `db_scripts`.'),
('reload dbscripts_on_event', 3, 'Syntax: .reload dbscripts_on_event\n\nReload the scripts that run on spell and gameobject events, from table `db_scripts`.'),
('reload dbscripts_on_go_use', 3, 'Syntax: .reload dbscripts_on_go_use\n\nReload the scripts that run when a gameobject is used, from table `db_scripts`.'),
('reload dbscripts_on_gossip', 3, 'Syntax: .reload dbscripts_on_gossip\n\nReload the scripts that run on gossip options, from table `db_scripts`.'),
('reload dbscripts_on_quest_end', 3, 'Syntax: .reload dbscripts_on_quest_end\n\nReload the scripts that run when a quest is turned in, from table `db_scripts`.'),
('reload dbscripts_on_quest_start', 3, 'Syntax: .reload dbscripts_on_quest_start\n\nReload the scripts that run when a quest is accepted, from table `db_scripts`.'),
('reload dbscripts_on_spell', 3, 'Syntax: .reload dbscripts_on_spell\n\nReload the scripts that run when a spell hits, from table `db_scripts`.'),
('reload disables', 3, 'Syntax: .reload disables\n\nReload the `disables` table (disabled spells, quests, maps and so on).'),
('reload disenchant_loot_template', 3, 'Syntax: .reload disenchant_loot_template\n\nReload the `disenchant_loot_template` table.'),
('reload fishing_loot_template', 3, 'Syntax: .reload fishing_loot_template\n\nReload the `fishing_loot_template` table.'),
('reload game_graveyard_zone', 3, 'Syntax: .reload game_graveyard_zone\n\nReload the `game_graveyard_zone` table.'),
('reload game_tele', 3, 'Syntax: .reload game_tele\n\nReload the `game_tele` table.'),
('reload gameobject_battleground', 3, 'Syntax: .reload gameobject_battleground\n\nReload the `gameobject_battleground` table. This also reloads `creature_battleground`.'),
('reload gameobject_loot_template', 3, 'Syntax: .reload gameobject_loot_template\n\nReload the `gameobject_loot_template` table.'),
('reload gameobject_quest_end', 3, 'Syntax: .reload gameobject_quest_end\n\nReload the gameobjects that end quests, from table `quest_relations`.'),
('reload gameobject_quest_start', 3, 'Syntax: .reload gameobject_quest_start\n\nReload the gameobjects that start quests, from table `quest_relations`.'),
('reload gossip_menu', 3, 'Syntax: .reload gossip_menu\n\nReload the `gossip_menu` table. This also reloads `gossip_menu_option`.'),
('reload gossip_menu_option', 3, 'Syntax: .reload gossip_menu_option\n\nReload the `gossip_menu_option` table. This also reloads `gossip_menu`.'),
('reload item_enchantment_template', 3, 'Syntax: .reload item_enchantment_template\n\nReload the `item_enchantment_template` table.'),
('reload item_loot_template', 3, 'Syntax: .reload item_loot_template\n\nReload the `item_loot_template` table.'),
('reload item_required_target', 3, 'Syntax: .reload item_required_target\n\nReload the `item_required_target` table.'),
('reload locales_command', 3, 'Syntax: .reload locales_command\n\nReload the `locales_command` table.'),
('reload locales_creature', 3, 'Syntax: .reload locales_creature\n\nReload the `locales_creature` table.'),
('reload locales_gameobject', 3, 'Syntax: .reload locales_gameobject\n\nReload the `locales_gameobject` table.'),
('reload locales_gossip_menu_option', 3, 'Syntax: .reload locales_gossip_menu_option\n\nReload the `locales_gossip_menu_option` table.'),
('reload locales_item', 3, 'Syntax: .reload locales_item\n\nReload the `locales_item` table.'),
('reload locales_npc_text', 3, 'Syntax: .reload locales_npc_text\n\nReload the `locales_npc_text` table.'),
('reload locales_page_text', 3, 'Syntax: .reload locales_page_text\n\nReload the `locales_page_text` table.'),
('reload locales_points_of_interest', 3, 'Syntax: .reload locales_points_of_interest\n\nReload the `locales_points_of_interest` table.'),
('reload locales_quest', 3, 'Syntax: .reload locales_quest\n\nReload the `locales_quest` table.'),
('reload mail_loot_template', 3, 'Syntax: .reload mail_loot_template\n\nReload the `mail_loot_template` table.'),
('reload mangos_string', 3, 'Syntax: .reload mangos_string\n\nReload the `mangos_string` table.'),
('reload npc_text', 3, 'Syntax: .reload npc_text\n\nReload the `npc_text` table.'),
('reload npc_trainer', 3, 'Syntax: .reload npc_trainer\n\nReload the trainer spell lists, from tables `npc_trainer_template` and `npc_trainer`.'),
('reload npc_vendor', 3, 'Syntax: .reload npc_vendor\n\nReload the vendor item lists, from tables `npc_vendor_template` and `npc_vendor`.'),
('reload page_text', 3, 'Syntax: .reload page_text\n\nReload the `page_text` table (the text of books, letters and signs).'),
('reload pickpocketing_loot_template', 3, 'Syntax: .reload pickpocketing_loot_template\n\nReload the `pickpocketing_loot_template` table.'),
('reload points_of_interest', 3, 'Syntax: .reload points_of_interest\n\nReload the `points_of_interest` table.'),
('reload quest_template', 3, 'Syntax: .reload quest_template\n\nReload the `quest_template` table.'),
('reload reference_loot_template', 3, 'Syntax: .reload reference_loot_template\n\nReload the `reference_loot_template` table.'),
('reload reputation_reward_rate', 3, 'Syntax: .reload reputation_reward_rate\n\nReload the `reputation_reward_rate` table.'),
('reload reputation_spillover_template', 3, 'Syntax: .reload reputation_spillover_template\n\nReload the `reputation_spillover_template` table.'),
('reload reserved_name', 3, 'Syntax: .reload reserved_name\n\nReload the `reserved_name` table.'),
('reload script_binding', 3, 'Syntax: .reload script_binding\n\nReload the `script_binding` table.'),
('reload skill_fishing_base_level', 3, 'Syntax: .reload skill_fishing_base_level\n\nReload the `skill_fishing_base_level` table.'),
('reload skinning_loot_template', 3, 'Syntax: .reload skinning_loot_template\n\nReload the `skinning_loot_template` table.'),
('reload spell_affect', 3, 'Syntax: .reload spell_affect\n\nReload the `spell_affect` table.'),
('reload spell_area', 3, 'Syntax: .reload spell_area\n\nReload the `spell_area` table.'),
('reload spell_bonus_data', 3, 'Syntax: .reload spell_bonus_data\n\nReload the `spell_bonus_data` table.'),
('reload spell_chain', 3, 'Syntax: .reload spell_chain\n\nReload the `spell_chain` table.'),
('reload spell_elixir', 3, 'Syntax: .reload spell_elixir\n\nReload the `spell_elixir` table.'),
('reload spell_learn_spell', 3, 'Syntax: .reload spell_learn_spell\n\nReload the `spell_learn_spell` table.'),
('reload spell_linked', 3, 'Syntax: .reload spell_linked\n\nReload the `spell_linked` table.'),
('reload spell_pet_auras', 3, 'Syntax: .reload spell_pet_auras\n\nReload the `spell_pet_auras` table.'),
('reload spell_proc_event', 3, 'Syntax: .reload spell_proc_event\n\nReload the `spell_proc_event` table.'),
('reload spell_proc_item_enchant', 3, 'Syntax: .reload spell_proc_item_enchant\n\nReload the `spell_proc_item_enchant` table.'),
('reload spell_script_target', 3, 'Syntax: .reload spell_script_target\n\nReload the `spell_script_target` table.'),
('reload spell_target_position', 3, 'Syntax: .reload spell_target_position\n\nReload the `spell_target_position` table.'),
('reload spell_threats', 3, 'Syntax: .reload spell_threats\n\nReload the `spell_threat` table.'),
('select clear', 3, 'Syntax: .select clear\n\nClear the player chosen with .select player. For the console only.'),
('select player', 3, 'Syntax: .select player $playername\n\nChoose the player that console commands act on, in place of a selected target.'),
('server resetallraid', 3, 'Syntax: .server resetallraid\n\nReset all raid instances of the server now. Players inside are teleported to their homebind.');

-- Wrong, incomplete or missing descriptions.
UPDATE `command` SET `help_text` = 'Syntax: .help [$command]\n\nShow how to use $command and list its sub-commands. Without $command, list all commands available to you.\n\nUse .help search $word to find commands with $word in their name or description.' WHERE `command_text` = 'help';
UPDATE `command` SET `help_text` = 'Syntax: .learn all_crafts\n\nLearn all professions and recipes.' WHERE `command_text` = 'learn all_crafts';
UPDATE `command` SET `help_text` = 'Syntax: .npc aiinfo\n\nShow npc AI and script information.' WHERE `command_text` = 'npc aiinfo';
UPDATE `command` SET `help_text` = 'Syntax: .instance unbind all|#mapid\n\nClear all instance binds of the selected player, or only the bind to map #mapid.' WHERE `command_text` = 'instance unbind';
UPDATE `command` SET `help_text` = 'Syntax: .wp add [#dbguid] [#pathid [#origin]]\n\nAdd a waypoint at your position to the path of the selected creature (or the creature with guid #dbguid), or after the selected waypoint.' WHERE `command_text` = 'wp add';
UPDATE `command` SET `help_text` = 'Syntax: .wp export [#dbguid] $filename\n\nWrite the waypoints of the selected creature (or the creature with guid #dbguid) as SQL to file $filename on the server.' WHERE `command_text` = 'wp export';
UPDATE `command` SET `help_text` = 'Syntax: .reset mail [cod|gm|all|from $playername]\n\nDelete mails of the selected player: cash on delivery mails, GM mails, both, or all mails from $playername. Without an option, only mails that were read are deleted.' WHERE `command_text` = 'reset mail';
UPDATE `command` SET `help_text` = 'Syntax: .modify hp #hp [#max]\n\nSet the health of the selected player (or yours) to #hp, and the maximum to #max. Without #max the maximum is kept.' WHERE `command_text` = 'modify hp';
UPDATE `command` SET `help_text` = 'Syntax: .modify mana #mana [#max]\n\nSet the mana of the selected player (or yours) to #mana, and the maximum to #max. Without #max the maximum is kept.' WHERE `command_text` = 'modify mana';
UPDATE `command` SET `help_text` = 'Syntax: .modify energy #energy [#max]\n\nSet the energy of the selected player (or yours) to #energy, and the maximum to #max. Without #max the maximum is kept.' WHERE `command_text` = 'modify energy';
UPDATE `command` SET `help_text` = 'Syntax: .modify rage #rage [#max]\n\nSet the rage of the selected player (or yours) to #rage, and the maximum to #max. Without #max the maximum is kept.' WHERE `command_text` = 'modify rage';
UPDATE `command` SET `help_text` = 'Syntax: .server idlerestart #delay [#exit_code]\n\nRestart the server after #delay seconds if no players are online. The exit code is #exit_code, or 2.' WHERE `command_text` = 'server idlerestart';
UPDATE `command` SET `help_text` = 'Syntax: .server restart #delay [#exit_code]\n\nRestart the server after #delay seconds. The exit code is #exit_code, or 2.' WHERE `command_text` = 'server restart';

-- Stray carriage returns in the middle of the line.
UPDATE `command` SET `help_text` = REPLACE(`help_text`, '\r', '') WHERE `command_text` = 'additem';

-- Spelling.
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'exist_code', 'exit_code') WHERE `help_text` LIKE '%exist_code%';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'exist code', 'exit code') WHERE `help_text` LIKE '%exist code%';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'inventroy', 'inventory') WHERE `help_text` LIKE '%inventroy%';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, '#spel_id', '#spell_id') WHERE `command_text` = 'cooldown';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'parametr ', 'parameter ') WHERE `help_text` LIKE '%parametr %';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'inluding', 'including') WHERE `help_text` LIKE '%inluding%';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'Searchs ', 'Searches ') WHERE `help_text` LIKE '%Searchs %';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'trigered', 'triggered') WHERE `help_text` LIKE '%trigered%';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'player linit', 'player limit') WHERE `help_text` LIKE '%player linit%';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'responce', 'response') WHERE `help_text` LIKE '%responce%';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'detail infor ', 'detail information ') WHERE `help_text` LIKE '%detail infor %';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'selecter player', 'selected player') WHERE `help_text` LIKE '%selecter player%';
UPDATE `command` SET `help_text` = REPLACE(`help_text`, 'Disible ', 'Disable ') WHERE `help_text` LIKE '%Disible %';

-- These commands do nothing and are not registered in the server.
DELETE FROM `command` WHERE `command_text` IN ('npc addweapon', 'npc name', 'npc subname');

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
