// Citadel Spawn
// Made with Survival Map Studio 1.0.0 for zm_sat_ztron4. Change the map in the studio and make it
// again instead of changing this file: it is written anew every time.
//
// Values are kept in fields, not in local variables: those can read back as undefined in the
// game. Fields of the game are written by their numbers. What happened in a match is noted in
// citadel_67\runtime.json beside the mods folder.
#using scripts\common\callbacks;
#using scripts\common\utility;
#using script_692b19b8e5f8f9e8;
#using script_1667bc66bcc6e6e2;
#using script_1f6b7243f8d72fef;
#using script_315d0ecfeb067b1c;
#using script_53d9b43dfecd95ed;
#using script_724b8f06df0c96b1;
#using script_8c8e132af264960;
#using scripts\mp\pack_a_punch;
#using script_7b92812967b04687;
#using script_45e1c753917c8703;
#using script_2b867a98ca762b0a;
#using script_657e27b4628aaf50;
#using script_27623f7ac600060c;
#using script_4ccf8f7e270f2426;
#using script_4b576523c81e6ee3;
#using script_4f24ca7a470a5fa8;
#using script_46fecad419c065b2;
#using script_54198e0a02e4a0cd;
#using script_4478f81b31480314;
#using script_7df061afe12b8318;
#using script_66cb9fe5d1bbff6;
#using script_162f01e3286930e2;
#using script_c1369b1abe9a0d1;
#using script_4c770a9a4ad7659c;
#using script_789c50e394f0bf40;
#using script_44cd18225e55c2ac;
#using scripts\mp\zm\systems\zmaispawnlists;
#using scripts\mp\zm\systems\agent_manager;
#using scripts\common\weapon;

#namespace zm_citadel_67;

autoexec sms_citadel_67_register()
{
    if ( sms_citadel_67_moved() )
    {
        level thread sms_citadel_67_say_moved();
        return;
    }
    if ( !sms_citadel_67_selected() || isdefined( level.sms_citadel_67_parts ) )
    {
        return;
    }
    level.sms_citadel_67_parts = [];
    level.sms_citadel_67_spawns = [];
    level.sms_citadel_67_failed = "";
    sms_citadel_67_exfil_early();
    level.sms_citadel_67_made = 0;
    sms_citadel_67_data();
    sms_citadel_67_arcade_checkpoint();
    level.sms_citadel_67_mayhem_egg = sms_citadel_67_in_cursed() && ( isdefined( level.sms_citadel_67_checkpoint )
        ? istrue( level.sms_citadel_67_checkpoint.mayhem_egg )
        : level.sms_citadel_67_selected_place == "sms_citadel_67_mayhem" );
    if ( level.sms_citadel_67_mayhem_egg )
    {
        // What the game's own Mayhem mode says at its start. Its relics then count as Tier III when the
        // first player comes in, with all that belongs to it: the tier on the screen, Ultra, the start.
        level.var_d73c5ded92f4f4bd = 1;
        level thread sms_citadel_67_arcade_lists();
        level thread sms_citadel_67_arcade_marked();
    }
    level thread sms_citadel_67_come_in();
    // What the match before this one noted.
    nengine_store_set( "citadel_67", "failed", "" );
    nengine_store_set( "citadel_67", "left_out", 0 );
    nengine_store_set( "citadel_67", "loose_left", 0 );
    nengine_store_set( "citadel_67", "save", "" );
    sms_citadel_67_note( "state", "chosen" );
    // No match was ever meant to be here. The game readies the Mystery Box only where one stands, or
    // where this is set; and it asks here for each zombie of a round.
    level.var_1144a33d375bb935 = 1;
    level.var_824b6ad533e38010 = &sms_citadel_67_comes;
    level.sms_citadel_67_rp_fx = loadfxasset( "vfx_jup_ob_gameplay_zm_rampage_inducer_despawn" );
    level thread sms_citadel_67_fizz_early();
    level thread sms_citadel_67_mixed();
    level thread sms_citadel_67_arcade_eggs();
    level thread sms_citadel_67_arcade_tier();
    // It is in the menu of Cursed Survival too.
    sms_citadel_67_note( "menus", 2 );
    if ( sms_citadel_67_in_cursed() )
    {
        level thread sms_citadel_67_rarities();
    }
    level callback::add( #"player_spawned", &sms_citadel_67_player_spawned );
    level thread sms_citadel_67_spawn_points();
    level thread sms_citadel_67_last_look();
    level thread sms_citadel_67_saves();
    level thread sms_citadel_67_arcade_save_requests();
}

// The menu entry writes which place is played into this setting.
function sms_citadel_67_selected()
{
    level.sms_citadel_67_selected_place = getdvar( @"hash_58c986d5afe9fa0e", "null" );
    return sms_citadel_67_on( "zm_sat_ztron4" ) && ( level.sms_citadel_67_selected_place == "sms_citadel_67" || level.sms_citadel_67_selected_place == "sms_citadel_67_continue"
        || level.sms_citadel_67_selected_place == "sms_citadel_67_mayhem"
    );
}

function sms_citadel_67_on( map )
{
    return getdvar( "mapname", "" ) == map || getdvar( "ui_mapname", "" ) == map;
}

function sms_citadel_67_in_cursed()
{
    return getdvar( @"hash_da1eb79d992f0e28", "" ) == "zm_rb_r_mod_survival" || getdvar( "g_gametype", "" ) == "zm_rb_r_mod_survival";
}

// The outline of what lies on the ground in the color of its rarity: Kronos sets this for Survival, and
// leaves it out for Cursed Survival, where everything is grey then.
function sms_citadel_67_rarities()
{
    level endon( #"game_ended" );
    setdvar( @"hash_f7c13201f7e94b73", 1 );
    wait 5;
    setdvar( @"hash_f7c13201f7e94b73", 1 );
}

// Made for another of the game's maps since the menu was shown last: the menu still starts the
// one it was on. It reads its files again after every match.
function sms_citadel_67_moved()
{
    return sms_citadel_67_on( "zm_sat_firefly" ) && getdvar( @"hash_dddf7dca1a52e591", "null" ) == "sms_citadel_67" || sms_citadel_67_on( "zm_sat_ruby" ) && getdvar( @"hash_58c986d5afe9fa0e", "null" ) == "sms_citadel_67" || sms_citadel_67_on( "zm_sat_mantis" ) && getdvar( @"hash_2adc89ffac1de1a6", "null" ) == "sms_citadel_67" || sms_citadel_67_on( "zm_sat_locust" ) && getdvar( @"hash_fcdbf400811969f0", "null" ) == "sms_citadel_67" || sms_citadel_67_on( "zm_sat_hornet" ) && getdvar( @"hash_ab460fa6a1b88d4a", "null" ) == "sms_citadel_67" || sms_citadel_67_on( "zm_sat_scarab" ) && getdvar( @"hash_dddf7dca1a52e591", "null" ) == "sms_citadel_67";
}

function sms_citadel_67_say_moved()
{
    level endon( #"game_ended" );
    for ( level.sms_citadel_67_mv = 0; level.sms_citadel_67_mv < 30; level.sms_citadel_67_mv++ )
    {
        wait 6;
        for ( level.sms_citadel_67_mv_i = 0; isdefined( level.players ) && level.sms_citadel_67_mv_i < level.players.size; level.sms_citadel_67_mv_i++ )
        {
            if ( isdefined( level.players[ level.sms_citadel_67_mv_i ] ) )
            {
                level.players[ level.sms_citadel_67_mv_i ] iprintlnbold( "Leave this match and start Citadel Spawn again: it is on another map now" );
            }
        }
    }
}

function sms_citadel_67_note( name, value )
{
    nengine_store_set( "citadel_67", name, value );
    nengine_store_save( "citadel_67", "runtime" );
}

function sms_citadel_67_fail( what )
{
    level.sms_citadel_67_failed = level.sms_citadel_67_failed == "" ? what : level.sms_citadel_67_failed + "; " + what;
    sms_citadel_67_note( "failed", level.sms_citadel_67_failed );
}

function sms_citadel_67_data()
{
    level.sms_citadel_67_zones = [ "zone_player_spawn" ];
    level.sms_citadel_67_box_at = [];
    level.sms_citadel_67_eggs = [];
    level.sms_citadel_67_entries = [];
    level.sms_citadel_67_spawns_off = [ ( -42640, 10673.1, 294.1 ), ( -42534.3, 11728.3, 523.4 ), ( -40570.5, 8901, 16 ), ( -41362, 11820.6, 543.6 ), ( -42488.6, 12303.2, 1056 ), ( -42095.6, 11584.3, 522.2 ), ( -42662.4, 12207.3, 1056 ), ( -42628.4, 12301.3, 1056 ), ( -43144.4, 10376.1, 281.9 ), ( -41679.5, 12593.5, 720 ), ( -41839.5, 12509.5, 720 ), ( -41444.5, 11886.6, 526.8 ), ( -41733.6, 12599.9, 720 ), ( -42138, 12120.6, 543.6 ), ( -43094.6, 10205.2, 299.7 ), ( -42720.9, 11047.8, 406.1 ), ( -42316.3, 11876.3, 521.4 ), ( -42566.4, 12389.3, 1056 ), ( -42685.2, 11029.8, 405.7 ), ( -41757.5, 12609.5, 720 ), ( -41150.8, 12604.8, 728 ), ( -42874.6, 10487.2, 281.7 ), ( -42468.6, 12215.2, 1056 ), ( -42542.6, 10227.2, 293.7 ), ( -41067, 12570, 724 ), ( -42217.6, 11418.3, 524.2 ), ( -42713.9, 8541.4, 24 ), ( -42420.6, 9080.2, 16 ) ];
    sms_citadel_67_come_in_at( [ ( -43144, 10376, 282 ), ( -43095, 10205, 300 ), ( -42875, 10487, 282 ), ( -42721, 11048, 406 ), ( -42714, 8541, 24 ), ( -42685, 11030, 406 ), ( -42662, 12207, 1056 ), ( -42640, 10673, 294 ), ( -42628, 12301, 1056 ), ( -42566, 12389, 1056 ), ( -42543, 10227, 294 ), ( -42534, 11728, 523 ), ( -42489, 12303, 1056 ), ( -42469, 12215, 1056 ), ( -42421, 9080, 16 ), ( -42316, 11876, 521 ), ( -42293, 9232, 105 ), ( -42240, 9873, 152 ), ( -42218, 9401, 152 ), ( -42218, 11418, 524 ), ( -42138, 12121, 544 ), ( -42096, 11584, 522 ), ( -41964, 9402, 24 ), ( -41889, 9851, 72 ), ( -41840, 12510, 720 ), ( -41827, 8878, 16 ), ( -41816, 8448, 16 ), ( -41783, 8825, 16 ), ( -41758, 12610, 720 ), ( -41734, 12600, 720 ) ] );
    sms_citadel_67_come_in_at( [ ( -41680, 12594, 720 ), ( -41542, 9463, 24 ), ( -41444, 11887, 527 ), ( -41362, 11821, 544 ), ( -41319, 9340, 16 ), ( -41182, 9730, -104 ), ( -41151, 12605, 728 ), ( -41144, 9579, -70 ), ( -41104, 8341, 17 ), ( -41090, 8993, 18 ), ( -41067, 12570, 724 ), ( -41061, 8525, 24 ), ( -40817, 7931, 16 ), ( -40659, 8415, 16 ), ( -40570, 8901, 16 ) ] );
    sms_citadel_67_spawn_at( ( -41472, 8057, 16 ), 90 );
    sms_citadel_67_spawn_at( ( -41419, 8016, 16 ), 90 );
    sms_citadel_67_box_spot( ( -42044, 8134, 16 ), 0, "Mystery Box" );
    sms_citadel_67_spawn_at( ( -41517, 8016, 16 ), 90 );
    sms_citadel_67_spawn_at( ( -41563, 8063, 16 ), 90 );
    level.sms_citadel_67_rp_at = spawnstruct();
    level.sms_citadel_67_rp_at.origin = ( -40912, 7915, 51.53 );
    level.sms_citadel_67_rp_at.angles = ( 0, 70, 0 );
    sms_citadel_67_part( "armor", ( -42207, 9291, 84.47 ), -0.06, "wallbuy_zm_t10_armor_rare", -1, "Rare armor" );
    sms_citadel_67_part( "fizz", ( -42288, 9915, 152.15 ), -90, "", -1, "Der Wunderfizz" );
    sms_citadel_67_part( "arsenal", ( -41456, 9732, 24 ), -90, "", -1, "Arsenal" );
    sms_citadel_67_part( "ammo", ( -40800, 8711, 16.69 ), -180, "", -1, "Ammo crate" );
    sms_citadel_67_part( "pap", ( -41139, 9775, -103.73 ), -90, "", -1, "Pack-a-Punch" );
    sms_citadel_67_part( "weapon", ( -42146, 8801.07, 77.16 ), 0.06, "sat_sh_husky_mp", -1, "Shotgun Echo 12" );
    sms_citadel_67_part( "weapon", ( -40712, 8929.41, 77.74 ), 179.94, "sat_dm_kara_mp", -1, "Marksman M34 Novaline" );
    sms_citadel_67_part( "weapon", ( -40872, 9161, 77.1 ), -89.94, "sat_sh_akita_mp", -1, "Shotgun Akita" );
    sms_citadel_67_part( "gum", ( -42110, 8547, 16 ), 0, "", -1, "GobbleGums" );
    sms_citadel_67_egg( ( -41128, 7960.71, 757 ), ( 0, 90, 0 ), ( 8, 220, -732 ), "Mr. Peeks egg" );
    level.sms_citadel_67_xf_at = spawnstruct();
    level.sms_citadel_67_xf_at.origin = ( -41416, 8448, 40 );
    level.sms_citadel_67_xf_at.angles = ( 0, 90, 0 );
    level.sms_citadel_67_xf_at.tilt = ( 0, 90, 0 );
    level.sms_citadel_67_xf_at.shape = [ ( 0.691, -0.017, 24.011 ), ( 41.475, 26.575, 48.151 ) ];
    sms_citadel_67_egg( ( -41295, 9684, 295.51 ), ( 0, -94, 0 ), ( -113, -506, -269 ), "Mr. Peeks egg" );
    sms_citadel_67_block( "wall", ( -42173.5, 9852.44, 155.8 ), ( 0, 0, 0 ), ( 21, 138, 40 ), 0, "", ( -42173.5, 9852.44, 155.8 ), "Invisible wall" );
    sms_citadel_67_block( "wall", ( -42190.08, 9799.5, 152.15 ), ( 0, -90, 0 ), ( 31, 51, 48 ), 0, "", ( -42190.08, 9799.5, 152.15 ), "Invisible wall" );
}

function sms_citadel_67_objects()
{
    level.sms_citadel_67_shape = [];
    level.sms_citadel_67_kinds = [];
    level.sms_citadel_67_shape[ "electrical_pole_docks_med_02" ] = [ ( 0.049, 0.266, 58.45 ), ( 5.499, 9.707, 117.3 ) ];
    level.sms_citadel_67_shape[ "sat_zm_ztron_props_barrier_wooden" ] = [ ( -0.899, 63.933, 30.542 ), ( 2.746, 133.872, 66.061 ) ];
    sms_citadel_67_await_shapes();
    sms_citadel_67_kind( "sat_zm_ztron_platform_spring", ( 1.03, -0.01, 4.02 ), ( 30.87, 63.59, 3.88 ) );
    sms_citadel_67_kind( "sat_zm_ztron_platform_dmg", ( 0, 0, 4 ), ( 32, 64, 4 ) );
    sms_citadel_67_kind( "decor_dock_platform_64x128_ztron", ( 0, 0, 4 ), ( 64, 32, 4 ) );
    sms_citadel_67_kind( "sat_zm_ztron_props_barrier_wooden", ( -0.9, 63.93, 30.54 ), ( 1.375, 66.935, 33.03 ) );
    sms_citadel_67_kind( "electrical_pole_docks_med_02", ( 0.05, 0.27, 58.45 ), ( 2.75, 4.855, 58.65 ) );
    sms_citadel_67_rows( "0,0,-4123200,969800,-7300,0,-8700,-9000;0,0,-4123200,974400,-7300,0,-9200,-9000;1,0,-4216300,873801,14400,9000,9000,9000;1,0,-4216299,873801,7999,9000,9000,9000;1,0,-4216298,886601,14400,9000,9000,9000;1,0,-4216301,886600,7999,9000,9000,9000" );
    sms_citadel_67_rows( "1,0,-4215500,873800,14400,9000,9000,9000;1,0,-4215500,873800,8000,9000,9000,9000;1,0,-4215499,886600,14400,9000,9000,9000;1,0,-4215500,886600,8000,9000,9000,9000;1,0,-4140800,777600,-10400;0,0,-4123300,777000,-7300,0,-8700,-9000" );
    sms_citadel_67_rows( "0,0,-4123300,781600,-7300,0,-9200,-9000;2,0,-4204400,983000,500;2,0,-4191600,983000,500;2,0,-4204400,989400,500;2,0,-4191600,989400,500;2,0,-4204400,983000,1300;2,0,-4191600,983000,1300;2,0,-4204400,989400,1300;2,0,-4191600,989400,1300" );
    sms_citadel_67_rows( "1,0,-4069399,899399,11199,9000,-9000,9000;1,0,-4069400,899399,4798,9000,-9000,9000;1,0,-4069401,886599,11199,9000,-9000,9000;1,0,-4069398,886600,4798,9000,-9000,9000;1,0,-4070198,899400,11199,9000,-9000,9000;1,0,-4070198,899400,4799,9000,-9000,9000" );
    sms_citadel_67_rows( "1,0,-4070200,886600,11199,9000,-9000,9000;1,0,-4070199,886600,4799,9000,-9000,9000;1,0,-4216300,873801,1600,9000,9000,9000;1,0,-4216299,873801,-4801,9000,9000,9000;1,0,-4216298,886601,1600,9000,9000,9000;1,0,-4216301,886600,-4801,9000,9000,9000" );
    sms_citadel_67_rows( "1,0,-4215500,873800,1600,9000,9000,9000;1,0,-4215500,873800,-4800,9000,9000,9000;1,0,-4215499,886600,1600,9000,9000,9000;1,0,-4215500,886600,-4800,9000,9000,9000;3,12,-4167900,829500,7800,0,-4300,0;4,4,-4112746,794254,53505,0,9000,0" );
}

function sms_citadel_67_spawn_at( origin, yaw )
{
    level.sms_citadel_67_sa = spawnstruct();
    level.sms_citadel_67_sa.origin = origin;
    level.sms_citadel_67_sa.angles = ( 0, yaw, 0 );
    level.sms_citadel_67_spawns[ level.sms_citadel_67_spawns.size ] = level.sms_citadel_67_sa;
}

function sms_citadel_67_part( kind, origin, yaw, key, cost, label )
{
    level.sms_citadel_67_pa = spawnstruct();
    level.sms_citadel_67_pa.kind = kind;
    level.sms_citadel_67_pa.origin = origin;
    level.sms_citadel_67_pa.yaw = yaw;
    level.sms_citadel_67_pa.key = key;
    level.sms_citadel_67_pa.cost = cost;
    level.sms_citadel_67_pa.label = label;
    level.sms_citadel_67_parts[ level.sms_citadel_67_parts.size ] = level.sms_citadel_67_pa;
}

function sms_citadel_67_block( kind, origin, angles, dims, cost, model, seen_at, label )
{
    level.sms_citadel_67_pa = spawnstruct();
    level.sms_citadel_67_pa.kind = kind;
    level.sms_citadel_67_pa.origin = origin;
    level.sms_citadel_67_pa.angles = angles;
    level.sms_citadel_67_pa.dims = dims;
    level.sms_citadel_67_pa.cost = cost;
    level.sms_citadel_67_pa.model = model;
    level.sms_citadel_67_pa.seen_at = seen_at;
    level.sms_citadel_67_pa.label = label;
    level.sms_citadel_67_parts[ level.sms_citadel_67_parts.size ] = level.sms_citadel_67_pa;
}

function sms_citadel_67_egg( origin, angles, way, label )
{
    level.sms_citadel_67_ea = spawnstruct();
    level.sms_citadel_67_ea.origin = origin;
    level.sms_citadel_67_ea.angles = angles;
    level.sms_citadel_67_ea.way = way;
    level.sms_citadel_67_eggs[ level.sms_citadel_67_eggs.size ] = level.sms_citadel_67_ea;
}

// Where the egg comes down: on the ground at the place that was chosen, or in front of him.
function sms_citadel_67_egg_ground( egg )
{
    level.sms_citadel_67_eg_chosen = distancesquared( egg.way, ( 0, 0, 0 ) ) > 1;
    for ( level.sms_citadel_67_eg = 96; level.sms_citadel_67_eg >= 0; level.sms_citadel_67_eg = level.sms_citadel_67_eg - 48 )
    {
        level.sms_citadel_67_eg_from = level.sms_citadel_67_eg_chosen ? egg.origin + egg.way + ( 0, 0, 24 ) : egg.origin + anglestoforward( ( 0, egg.angles[ 1 ], 0 ) ) * level.sms_citadel_67_eg + ( 0, 0, 16 );
        level.sms_citadel_67_eg_end = level.sms_citadel_67_eg_from - ( 0, 0, 3000 );
        level.sms_citadel_67_eg_hit = physicstrace( level.sms_citadel_67_eg_from, level.sms_citadel_67_eg_end );
        // Not into something solid: then nearer to him.
        if ( distancesquared( level.sms_citadel_67_eg_hit, level.sms_citadel_67_eg_end ) > 1 && distancesquared( level.sms_citadel_67_eg_hit, level.sms_citadel_67_eg_from ) > 1 )
        {
            egg.lands.origin = level.sms_citadel_67_eg_hit;
            return;
        }
    }
}

// He stands on what is under his feet: put a little into the ground or above it, he is brought onto it.
function sms_citadel_67_egg_stand( egg )
{
    level.sms_citadel_67_es_from = egg.origin + ( 0, 0, 24 );
    level.sms_citadel_67_es_end = egg.origin - ( 0, 0, 16 );
    level.sms_citadel_67_es_hit = physicstrace( level.sms_citadel_67_es_from, level.sms_citadel_67_es_end );
    if ( distancesquared( level.sms_citadel_67_es_hit, level.sms_citadel_67_es_end ) > 1 && distancesquared( level.sms_citadel_67_es_hit, level.sms_citadel_67_es_from ) > 1 )
    {
        egg.origin = egg.origin + ( 0, 0, level.sms_citadel_67_es_hit[ 2 ] - egg.origin[ 2 ] );
    }
}

function sms_citadel_67_arcade_model( model, origin, angles )
{
    level.sms_citadel_67_ae_model = spawn( "script_model", origin );
    if ( isdefined( level.sms_citadel_67_ae_model ) )
    {
        level.sms_citadel_67_ae_model.angles = angles;
        level.sms_citadel_67_ae_model setmodel( model );
    }
    return level.sms_citadel_67_ae_model;
}

function sms_citadel_67_arcade_player( player, origin, reach )
{
    return isdefined( player ) && isalive( player ) && istrue( player.sms_citadel_67_here ) && distancesquared( player.origin, origin ) < reach * reach;
}

// The tier of the match, as the game counted it. In Mayhem it is the third.
function sms_citadel_67_arcade_tier()
{
    level endon( #"game_ended" );
    if ( !sms_citadel_67_in_cursed() )
    {
        return;
    }
    while ( !istrue( level.sms_citadel_67_begun ) )
    {
        wait 0.25;
    }
    if ( level.sms_citadel_67_mayhem_egg && isdefined( level.var_7b4a8d359bf67f40 ) && level.var_7b4a8d359bf67f40 != 3 )
    {
        // It counted before it was told: once more.
        level.var_d73c5ded92f4f4bd = 1;
        level namespace_c4ffb30e278ebec8::function_c77b86d2155c15cc();
    }
    sms_citadel_67_note( "tier", level.var_7b4a8d359bf67f40 ?? 0 );
    sms_citadel_67_note( "best_rarity", level.var_eda995bb839c4aa ?? 0 );
}

// What Mayhem costs and what it gives, the same lists Kronos names for it on the other maps: the prices, what
// each upgrade costs, the ammo, what the Mystery Box has and how likely each rarity is, and its rules for the
// Wunderfizz. The game reads them once as the match is set up, so they are named before that. One that is not
// there stays as it was.
function sms_citadel_67_arcade_lists()
{
    level endon( #"game_ended" );
    level.var_6891dd100da9df37 = 1;
    level.sms_citadel_67_ml = 0;
    if ( isdefined( function_6071eb16b74b2e99( %"hash_4892c7f3a800e1e8" ) ) )
    {
        level.var_6a45d9ce4d5f5e82 = %"hash_4892c7f3a800e1e8";
        level.sms_citadel_67_ml++;
    }
    if ( isdefined( function_6071eb16b74b2e99( "magicbox:magicbox_sat_zm_rh" ) ) )
    {
        level.var_cfa81adfb2d8231c = "magicbox_sat_zm_rh";
        level.sms_citadel_67_ml++;
    }
    while ( !isdefined( level.var_7ebad24685cd9f8c ) )
    {
        waitframe();
    }
    level.sms_citadel_67_ml_late = ( isdefined( level.var_6a9a156c553a5fc2 ) ? 1 : 0 ) + ( isdefined( level.var_a8a90c8a6ff537ea ) ? 2 : 0 ) + ( isdefined( level.var_8da4a65dbf286b46 ) ? 4 : 0 );
    if ( isdefined( function_6071eb16b74b2e99( "pricelist:zm_sat_pricelist_rh_mod" ) ) )
    {
        level.var_7ebad24685cd9f8c.var_e5b0d2fc899912f7 = "zm_sat_pricelist_rh_mod";
        level.sms_citadel_67_ml++;
    }
    if ( isdefined( function_6071eb16b74b2e99( %"hash_32cf05ca6b147e9f" ) ) )
    {
        level.var_7ebad24685cd9f8c.var_74e6dd479b35cd46 = %"hash_32cf05ca6b147e9f";
        level.sms_citadel_67_ml++;
    }
    if ( isdefined( function_6071eb16b74b2e99( "ammocache:zm_sat_ammo_cache_mpm_mod" ) ) )
    {
        level.var_7ebad24685cd9f8c.var_e65cc233843a50c6 = "zm_sat_ammo_cache_mpm_mod";
        level.sms_citadel_67_ml++;
    }
    level.var_7ebad24685cd9f8c.var_2a42ba6a1a4e260d = 1;
    level.var_7ebad24685cd9f8c.var_d2a7b8fafa40d741 = 0;
    level.var_7ebad24685cd9f8c.var_7910192e66e7774c = 0;
    // How many of the five there are, and which the game had read before (none).
    sms_citadel_67_note( "mayhem_lists", level.sms_citadel_67_ml );
    sms_citadel_67_note( "mayhem_late", level.sms_citadel_67_ml_late );
}

// Kronos' menus show Mayhem and its tier by these two settings: that it is one, and on which map. That has
// to be the map the save's slot names, and only without one the map that runs. Its own script clears both as
// the match begins, and for each player who comes in, as this is no place of its menu.
function sms_citadel_67_arcade_marked()
{
    level endon( #"game_ended" );
    for ( level.sms_citadel_67_mk = 0; 1; level.sms_citadel_67_mk++ )
    {
        level.sms_citadel_67_mk_map = getdvar( @"hash_a29c4a22748b998f", "" );
        if ( level.sms_citadel_67_mk_map == "" )
        {
            level.sms_citadel_67_mk_map = getdvar( @"hash_687fb8f9b7a23245", "" );
        }
        if ( level.sms_citadel_67_mk_map == "" )
        {
            level.sms_citadel_67_mk_map = "zm_sat_ztron4";
        }
        if ( getdvar( @"hash_c275a6196ec42d5f", "" ) != "1" || getdvar( @"hash_7bc9dcdec9171781", "" ) != level.sms_citadel_67_mk_map )
        {
            setdvar( @"hash_c275a6196ec42d5f", 1 );
            setdvar( @"hash_7bc9dcdec9171781", level.sms_citadel_67_mk_map );
        }
        if ( level.sms_citadel_67_mk < 200 )
        {
            // The loading screen is still up.
            waitframe();
        }
        else
        {
            wait 1;
        }
    }
}

// The same for somebody who plays along on another computer.
function sms_citadel_67_arcade_marker()
{
    self notify( #"sms_citadel_67_marker" );
    self endon( #"sms_citadel_67_marker" );
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    wait 2;
    self function_cd03020d3996c818( @"hash_c275a6196ec42d5f", 1 );
    self function_cd03020d3996c818( @"hash_7bc9dcdec9171781", level.sms_citadel_67_mk_map );
}

// Dead Ops Arcade has no places for Mr. Peeks. The game's own event looks for them once, a few seconds
// into the match: ours have to be there by then. It must not begin a second time. Each time it begins it
// listens anew, and then all of it comes twice: two of him, and a second throw that takes the egg of the first away.
function sms_citadel_67_arcade_eggs()
{
    level endon( #"game_ended" );
    if ( !sms_citadel_67_in_cursed() )
    {
        return;
    }
    for ( level.sms_citadel_67_mrp_wait = 0; level.sms_citadel_67_mrp_wait < 2400 && ( !isdefined( level.var_7619345e0810ba9b ) || !isdefined( level.var_dfeae4b8b3d59217 ) ); level.sms_citadel_67_mrp_wait++ )
    {
        waitframe();
    }
    level.sms_citadel_67_mrp_profile = function_6071eb16b74b2e99( level.sms_citadel_67_mayhem_egg
        ? %"hash_1fa040df87f446e8" : %"hash_2d453bdcd3bb8569" );
    if ( !isdefined( level.var_7619345e0810ba9b ) || !isdefined( level.var_dfeae4b8b3d59217 ) || !isdefined( level.sms_citadel_67_mrp_profile ) )
    {
        sms_citadel_67_fail( "Mr. Peeks preparation" );
        return;
    }
    for ( level.sms_citadel_67_mrp_index = 0; level.sms_citadel_67_mrp_index < level.sms_citadel_67_eggs.size; level.sms_citadel_67_mrp_index++ )
    {
        level.sms_citadel_67_mrp_site = level.sms_citadel_67_eggs[ level.sms_citadel_67_mrp_index ];
        level.sms_citadel_67_mrp_site.target = "sms_citadel_67_egg_lands_" + level.sms_citadel_67_mrp_index;
        level.sms_citadel_67_mrp_site.lands = spawnstruct();
        level.sms_citadel_67_mrp_site.lands.origin = level.sms_citadel_67_mrp_site.origin + level.sms_citadel_67_mrp_site.way;
        level.sms_citadel_67_mrp_site.lands.angles = ( 0, 0, 0 );
        level.sms_citadel_67_mrp_site.lands.targetname = level.sms_citadel_67_mrp_site.target;
        level.var_7619345e0810ba9b[ "targetname" ][ level.sms_citadel_67_mrp_site.target ] = [ level.sms_citadel_67_mrp_site.lands ];
    }
    level.sms_citadel_67_mrp_until = gettime() + 140000;
    while ( !isdefined( level.var_966e7e1f42f9a195 ) )
    {
        sms_citadel_67_arcade_egg_places();
        waitframe();
        if ( isdefined( level.var_966e7e1f42f9a195 ) )
        {
            break;
        }
        // It looked and found none, or nothing of the game's begins it here: only then it is begun by us.
        if ( isdefined( level.var_103d11662a9d894b ) || gettime() > level.sms_citadel_67_mrp_until || istrue( level.sms_citadel_67_begun ) && !sms_citadel_67_arcade_egg_native() )
        {
            sms_citadel_67_arcade_egg_places();
            level namespace_332bce966c069a17::function_c185f1873d783577();
            level.sms_citadel_67_mrp_ours = 1;
            break;
        }
    }
    if ( !isdefined( level.var_966e7e1f42f9a195 ) )
    {
        sms_citadel_67_fail( "Mr. Peeks initialization" );
        return;
    }
    level.var_103d11662a9d894b = level.sms_citadel_67_eggs;
    level.var_966e7e1f42f9a195 = level.sms_citadel_67_mrp_profile;
    level thread sms_citadel_67_arcade_egg_watch();
    while ( !istrue( level.sms_citadel_67_begun ) )
    {
        waitframe();
    }
    foreach ( egg in level.sms_citadel_67_eggs )
    {
        sms_citadel_67_egg_ground( egg );
        sms_citadel_67_egg_stand( egg );
    }
    sms_citadel_67_note( "eggs", level.sms_citadel_67_eggs.size );
    sms_citadel_67_note( "egg_event", istrue( level.sms_citadel_67_mrp_ours ) ? "begun by the map" : "begun by the game" );
    sms_citadel_67_note( "egg", level.sms_citadel_67_mayhem_egg ? "native Mayhem event ready" : "native Cursed event ready" );
}

// Whether the game begins the event by itself in this match: its own two conditions.
function sms_citadel_67_arcade_egg_native()
{
    return istrue( level.var_8a98c33a6b47db4a ) || getdvarint( @"hash_70ef86ad43e08120", 0 ) != 0;
}

// Under the name of the place that is played, which the game may only know a moment later.
function sms_citadel_67_arcade_egg_places()
{
    level.sms_citadel_67_mrp_poi = namespace_332bce966c069a17::function_64c3a9143299dacb() ?? "null";
    if ( isdefined( level.sms_citadel_67_mrp_listed ) && level.sms_citadel_67_mrp_listed == level.sms_citadel_67_mrp_poi )
    {
        return;
    }
    level.sms_citadel_67_mrp_listed = level.sms_citadel_67_mrp_poi;
    level.var_7619345e0810ba9b[ "script_noteworthy" ][ level.sms_citadel_67_mrp_poi + "_mrp_event" ] = level.sms_citadel_67_eggs;
    level.var_7619345e0810ba9b[ "targetname" ][ "mrp_event" ] = level.sms_citadel_67_eggs;
}

// Each egg he had: the game's own one, thrown to where it lands, or one in its place if that is missing.
function sms_citadel_67_arcade_egg_watch()
{
    level endon( #"game_ended" );
    level callback::add( #"player_used_item", &sms_citadel_67_arcade_egg_used );
    while ( 1 )
    {
        waitframe();
        if ( !isdefined( level.var_91763476a6e378fe ) || !isdefined( level.var_4857036439a479b5 ) || !istrue( level.var_4857036439a479b5.var_88199b319e187762 ) )
        {
            continue;
        }
        level.sms_citadel_67_egg_drop = spawnstruct();
        level.sms_citadel_67_egg_drop.site = level.var_91763476a6e378fe.var_16307e3daae373a3;
        level.sms_citadel_67_egg_drop.bundle = level.var_4857036439a479b5.var_2df2337842ca6872;
        level.sms_citadel_67_egg_drop.tier = level.var_4857036439a479b5.var_b131e47fdc5c0ad6;
        level.sms_citadel_67_egg_drop.round = sms_citadel_67_round_now();
        level.sms_citadel_67_egg_drop.expires = gettime() + 1000 * level.sms_citadel_67_mrp_profile.var_81edaa37cf1d70dd;
        level waittill( #"mrp_event_finished" );
        // This also comes when his time is over, and when the next round takes him away.
        level.sms_citadel_67_egg_shot = gettime() < level.sms_citadel_67_egg_drop.expires - 250 && sms_citadel_67_round_now() == level.sms_citadel_67_egg_drop.round;
        for ( level.sms_citadel_67_egg_look = 0; level.sms_citadel_67_egg_look < 6; level.sms_citadel_67_egg_look++ )
        {
            if ( isdefined( level.var_4857036439a479b5 ) && isdefined( level.var_4857036439a479b5.var_ee6e77d4de743d14 ) )
            {
                // By this mark the game knows it when it is opened. It is opened by us instead: once, whoever takes it.
                level.sms_citadel_67_egg_drop.item = level.var_4857036439a479b5;
                level.sms_citadel_67_egg_drop.tier = level.sms_citadel_67_egg_drop.item.var_ee6e77d4de743d14;
                level.sms_citadel_67_egg_drop.item.var_ee6e77d4de743d14 = undefined;
                sms_citadel_67_note( "egg", "native egg thrown" );
                level thread sms_citadel_67_arcade_egg_open( level.sms_citadel_67_egg_drop );
                break;
            }
            waitframe();
        }
        if ( !isdefined( level.sms_citadel_67_egg_drop.item ) && level.sms_citadel_67_egg_shot && !isdefined( level.var_4857036439a479b5 ) && isdefined( level.sms_citadel_67_egg_drop.site.lands ) )
        {
            level thread sms_citadel_67_arcade_egg_collectible( level.sms_citadel_67_egg_drop );
        }
    }
}

function sms_citadel_67_arcade_egg_collectible( drop )
{
    level endon( #"game_ended" );
    drop.options = namespace_49c55e3e8683c53f::function_65c7b093a7001815( drop.site.lands.origin );
    // Use the marked landing spot for the collectible.
    drop.options.var_9161cf0784b6951d = 1;
    drop.item = namespace_49c55e3e8683c53f::function_61c2c0251e742ffd( drop.bundle, 1, drop.options );
    if ( !isdefined( drop.item ) )
    {
        sms_citadel_67_fail( "Mr. Peeks egg drop" );
        return;
    }
    sms_citadel_67_note( "egg", "native egg dropped" );
    sms_citadel_67_arcade_egg_open( drop );
}

// The game says which item was taken.
function sms_citadel_67_arcade_egg_used( params )
{
    if ( isdefined( params.var_71eaabfce07cbfa1 ) && isdefined( params.var_71eaabfce07cbfa1.sms_citadel_67_egg ) )
    {
        params.var_71eaabfce07cbfa1.sms_citadel_67_egg.used = 1;
    }
}

// It waits until somebody has it: picked up as the game does it, or walked over. Then what is in it comes, once.
function sms_citadel_67_arcade_egg_open( drop )
{
    level endon( #"game_ended" );
    drop.item.sms_citadel_67_egg = drop;
    drop.lies = gettime() + 600;
    drop.near = 0;
    while ( isdefined( drop.item ) && !istrue( drop.used ) )
    {
        drop.reward_at = drop.item.origin;
        drop.near = 0;
        foreach ( player in level.players )
        {
            if ( gettime() >= drop.lies && sms_citadel_67_arcade_player( player, drop.reward_at, 44 ) )
            {
                drop.used = 1;
            }
            else if ( sms_citadel_67_arcade_player( player, drop.reward_at, 300 ) )
            {
                drop.near = 1;
            }
        }
        waitframe();
    }
    // (Gone with nobody near it, nobody has it.)
    if ( !istrue( drop.used ) && !drop.near )
    {
        sms_citadel_67_note( "egg", "gone" );
        return;
    }
    sms_citadel_67_kill( drop.item );
    sms_citadel_67_arcade_egg_rewards( drop );
}

function sms_citadel_67_arcade_egg_rewards( drop )
{
    // Use the native profile for this mode and the rarity rolled by the bunny.
    // Running its loot table directly avoids the duplicate Arcade pickup handlers.
    if ( drop.tier < 1 || drop.tier > 3 )
    {
        sms_citadel_67_fail( "Mr. Peeks egg rarity" );
        return;
    }
    drop.tables = [ level.sms_citadel_67_mrp_profile.var_11414237c992bf41, level.sms_citadel_67_mrp_profile.var_11413f37c992b8a8, level.sms_citadel_67_mrp_profile.var_11414037c992badb ];
    drop.counts = [ 10, 22, 27 ];
    drop.reward = drop.tables[ drop.tier - 1 ];
    drop.rolls = drop.counts[ drop.tier - 1 ];
    if ( !isdefined( drop.reward.var_36ab00b9ea8953d4 ) )
    {
        sms_citadel_67_fail( "Mr. Peeks reward table" );
        return;
    }
    drop.options = namespace_49c55e3e8683c53f::function_65c7b093a7001815( drop.reward_at );
    namespace_49c55e3e8683c53f::function_577fe3f000fcb275( 0.1, drop.rolls, drop.reward.var_36ab00b9ea8953d4, drop.options );
    foreach ( bonus in drop.reward.var_e03185bbc6167b4b )
    {
        if ( bonus.var_e03185bbc6167b4b == #"map_wonder_weapon" && isdefined( level.var_8b6bf63f61fe01f9 ) )
        {
            sms_citadel_67_arcade_egg_wonder_weapon( drop.options );
        }
    }
    sms_citadel_67_note( "egg", "native egg opened" );
    drop.effect = function_d5fc43f4fe047ed6( level.sms_citadel_67_mrp_profile.var_21729d55eae214d4, drop.reward_at, ( 0, 0, 0 ) );
    if ( isdefined( drop.effect ) )
    {
        wait 5;
        if ( isdefined( drop.effect ) )
        {
            drop.effect function_7555d0f6ef1562a9( #"BASE", #"hidden", 0 );
        }
        wait 2;
        sms_citadel_67_kill( drop.effect );
    }
}

function sms_citadel_67_arcade_egg_wonder_weapon( options )
{
    level.sms_citadel_67_egg_weapons = [];
    level.sms_citadel_67_egg_weapon_pool = function_6071eb16b74b2e99( level.var_8b6bf63f61fe01f9 );
    foreach ( entry in level.sms_citadel_67_egg_weapon_pool.var_a07f3f0105a769a7 )
    {
        level.sms_citadel_67_egg_weapon = function_6071eb16b74b2e99( entry.var_f98825c1490f96d0 );
        if ( isdefined( level.sms_citadel_67_egg_weapon.var_b13646f5585d25f3 )
            && istrue( level.var_d06db1f300d5fe3b[ function_7f831c4a1e766b8e( level.sms_citadel_67_egg_weapon.var_b13646f5585d25f3 ) ].var_3e8739d232e1b023 ) )
        {
            level.sms_citadel_67_egg_weapons[ level.sms_citadel_67_egg_weapons.size ] = entry.var_f98825c1490f96d0;
        }
    }
    if ( level.sms_citadel_67_egg_weapons.size > 0 )
    {
        namespace_49c55e3e8683c53f::function_57b88e025e5fb03e( namespace_60b3bdcc70f79fc6::function_44f15f9de7e66c03( level.sms_citadel_67_egg_weapons ), undefined, options );
    }
}

// ---------------------------------------------------------------- the game's own things

function sms_citadel_67_structs( name, key )
{
    return namespace_60b3bdcc70f79fc6::function_4129ebc30c6186ec( name, key );
}

function sms_citadel_67_flag( name )
{
    return level namespace_60b3bdcc70f79fc6::function_f0bb112fe637e41c( name );
}

// Whether a place lies in one of the zones that are played in.
function sms_citadel_67_in_zone( at )
{
    level.sms_citadel_67_iz = namespace_63a203e154ffeca0::function_90e5c3e2272b0130( at + ( 0, 0, 32 ) );
    if ( !isdefined( level.sms_citadel_67_iz ) || !isdefined( level.sms_citadel_67_iz.var_92781bc7d418ab8a ) )
    {
        return 0;
    }
    return sms_citadel_67_is_zone( level.sms_citadel_67_iz.var_92781bc7d418ab8a );
}

function sms_citadel_67_is_zone( name )
{
    for ( level.sms_citadel_67_zi = 0; level.sms_citadel_67_zi < level.sms_citadel_67_zones.size; level.sms_citadel_67_zi++ )
    {
        if ( name == level.sms_citadel_67_zones[ level.sms_citadel_67_zi ] )
        {
            return 1;
        }
    }
    return 0;
}

// The way down to the ground ends on something. A miss gives the end of the way.
function sms_citadel_67_floor( at )
{
    return distancesquared( physicstrace( at + ( 0, 0, 40 ), at - ( 0, 0, 160 ) ), at - ( 0, 0, 160 ) ) > 1;
}

// A thing of the script or a scriptable, away for good.
function sms_citadel_67_kill( e )
{
    if ( !isdefined( e ) )
    {
        return;
    }
    if ( function_9922b1d39dd0034b( e ) )
    {
        e delete();
        return;
    }
    e function_7f6c18bb105e8057();
}

// ---------------------------------------------------------------- where players start

// The game finds spawn points by name in this table. Ours go in as soon as it is there; when
// the map's own groups are there too, ours become copies of one, moved.
function sms_citadel_67_spawn_points()
{
    level endon( #"game_ended" );
    for ( level.sms_citadel_67_sp_try = 0; level.sms_citadel_67_sp_try < 1200 && !isdefined( level.var_7619345e0810ba9b ); level.sms_citadel_67_sp_try++ )
    {
        waitframe();
    }
    if ( !isdefined( level.var_7619345e0810ba9b ) )
    {
        sms_citadel_67_fail( "spawn points: the map's list of places never came" );
        return;
    }
    sms_citadel_67_spawn_set( undefined, undefined );
    for ( level.sms_citadel_67_sp_try = 0; level.sms_citadel_67_sp_try < 600; level.sms_citadel_67_sp_try++ )
    {
        level.sms_citadel_67_sp_all = sms_citadel_67_structs( "player_respawn_point", "targetname" );
        for ( level.sms_citadel_67_sp_i = 0; isdefined( level.sms_citadel_67_sp_all ) && level.sms_citadel_67_sp_i < level.sms_citadel_67_sp_all.size; level.sms_citadel_67_sp_i++ )
        {
            level.sms_citadel_67_sp_one = level.sms_citadel_67_sp_all[ level.sms_citadel_67_sp_i ];
            if ( !isdefined( level.sms_citadel_67_sp_one ) || !isdefined( level.sms_citadel_67_sp_one.target ) )
            {
                continue;
            }
            level.sms_citadel_67_sp_name = level.sms_citadel_67_sp_one.var_92781bc7d418ab8a;
            if ( !isdefined( level.sms_citadel_67_sp_name ) )
            {
                level.sms_citadel_67_sp_name = level.sms_citadel_67_sp_one.var_8a1bbd1390cd5db6;
            }
            // One in a zone that is played in; after a while any will do.
            if ( level.sms_citadel_67_sp_try < 60 && ( !isdefined( level.sms_citadel_67_sp_name ) || !sms_citadel_67_is_zone( level.sms_citadel_67_sp_name ) ) )
            {
                continue;
            }
            level.sms_citadel_67_sp_points = sms_citadel_67_structs( level.sms_citadel_67_sp_one.target, "targetname" );
            if ( isdefined( level.sms_citadel_67_sp_points ) && level.sms_citadel_67_sp_points.size >= 4 )
            {
                sms_citadel_67_spawn_set( level.sms_citadel_67_sp_one, level.sms_citadel_67_sp_points );
                sms_citadel_67_note( "spawn_points", "made from the map's own" );
                return;
            }
        }
        waitframe();
    }
    sms_citadel_67_note( "spawn_points", "made without the map's own" );
}

// When the match is over the game looks at the map from a place of its own. That of Dead Ops Arcade
// is in its grey test area: here it is where the players began, at the height of their eyes.
function sms_citadel_67_last_look()
{
    level waittill( #"game_ended" );
    level.sms_citadel_67_ll = spawnstruct();
    level.sms_citadel_67_ll.origin = level.sms_citadel_67_spawns[ 0 ].origin + ( 0, 0, 62 );
    level.sms_citadel_67_ll.angles = ( 0, level.sms_citadel_67_spawns[ 0 ].angles[ 1 ], 0 );
    level.a_intermission_camera_overrides = [];
    level.a_intermission_camera_overrides[ 0 ] = level.sms_citadel_67_ll;
}

function sms_citadel_67_spawn_set( group, points )
{
    level.sms_citadel_67_ss_four = [];
    for ( level.sms_citadel_67_ss = 0; level.sms_citadel_67_ss < 4; level.sms_citadel_67_ss++ )
    {
        level.sms_citadel_67_ss_of = level.sms_citadel_67_spawns[ level.sms_citadel_67_ss % level.sms_citadel_67_spawns.size ];
        level.sms_citadel_67_ss_one = isdefined( points ) ? structcopy( points[ level.sms_citadel_67_ss ] ) : spawnstruct();
        // With fewer than four, the next ones stand beside the first.
        level.sms_citadel_67_ss_one.origin = level.sms_citadel_67_ss_of.origin + anglestoforward( ( 0, level.sms_citadel_67_ss_of.angles[ 1 ] + 90, 0 ) ) * int( level.sms_citadel_67_ss / level.sms_citadel_67_spawns.size ) * 44;
        level.sms_citadel_67_ss_one.angles = level.sms_citadel_67_ss_of.angles;
        level.sms_citadel_67_ss_one.targetname = "sms_citadel_67_spawn_point";
        level.sms_citadel_67_ss_one.var_5479a569b6dacec7 = level.sms_citadel_67_ss;
        level.sms_citadel_67_ss_four[ level.sms_citadel_67_ss ] = level.sms_citadel_67_ss_one;
    }
    level.sms_citadel_67_ss_root = isdefined( group ) ? structcopy( group ) : spawnstruct();
    level.sms_citadel_67_ss_root.origin = level.sms_citadel_67_ss_four[ 0 ].origin;
    level.sms_citadel_67_ss_root.angles = level.sms_citadel_67_ss_four[ 0 ].angles;
    level.sms_citadel_67_ss_root.targetname = "sms_citadel_67_spawn_set";
    level.sms_citadel_67_ss_root.target = "sms_citadel_67_spawn_point";
    if ( !isdefined( level.sms_citadel_67_ss_root.var_92781bc7d418ab8a ) && level.sms_citadel_67_zones.size > 0 )
    {
        level.sms_citadel_67_ss_root.var_92781bc7d418ab8a = level.sms_citadel_67_zones[ 0 ];
    }
    level.var_7619345e0810ba9b[ "targetname" ][ "sms_citadel_67_spawn_point" ] = level.sms_citadel_67_ss_four;
    level.var_7619345e0810ba9b[ "targetname" ][ "sms_citadel_67_spawn_set" ] = [ level.sms_citadel_67_ss_root ];
}

// Some zones of a map are marked: none of a round's zombies comes in there. With players nowhere
// else it would never be over. In the zones that are played in they do come.
function sms_citadel_67_come_in()
{
    level endon( #"game_ended" );
    while ( !isdefined( level.var_63a203e154ffeca0 ) )
    {
        waitframe();
    }
    // (The map says one after the other which they are while it starts.)
    for ( level.sms_citadel_67_ci = 0; level.sms_citadel_67_ci < 60; level.sms_citadel_67_ci++ )
    {
        for ( level.sms_citadel_67_ci_z = 0; level.sms_citadel_67_ci_z < level.sms_citadel_67_zones.size; level.sms_citadel_67_ci_z++ )
        {
            level.sms_citadel_67_ci_one = namespace_63a203e154ffeca0::get_zone_struct( level.sms_citadel_67_zones[ level.sms_citadel_67_ci_z ] );
            if ( isdefined( level.sms_citadel_67_ci_one ) && istrue( level.sms_citadel_67_ci_one.var_bf110b770f0797ff ) )
            {
                level.sms_citadel_67_ci_one.var_bf110b770f0797ff = 0;
                sms_citadel_67_note( "come_in", level.sms_citadel_67_zones[ level.sms_citadel_67_ci_z ] );
            }
        }
        wait 0.5;
    }
}

function sms_citadel_67_player_spawned( params )
{
    if ( !sms_citadel_67_selected() )
    {
        return;
    }
    self thread sms_citadel_67_arrive();
    if ( level.sms_citadel_67_mayhem_egg )
    {
        self thread sms_citadel_67_arcade_marker();
    }
    if ( !isdefined( self.sms_citadel_67_seen ) )
    {
        self.sms_citadel_67_seen = 1;
        if ( isdefined( level.sms_citadel_67_checkpoint ) )
        {
            self thread sms_citadel_67_arcade_checkpoint_player();
        }
        self thread sms_citadel_67_let_be();
        self thread sms_citadel_67_stay_inside();
    }
    if ( !isdefined( level.sms_citadel_67_started ) )
    {
        level.sms_citadel_67_started = 1;
        level thread sms_citadel_67_start();
    }
}

// The game's own watch fetches whoever is outside the map's zones: on Paradox Junction after six
// seconds, from a high platform too. Who is brought back here is for this map's own rule to say.
function sms_citadel_67_let_be()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    while ( 1 )
    {
        self.var_40ecaafdee9445f1 = 1;
        wait 1;
    }
}

// Where the game puts them on this map there is nothing at all. They are at their place at once, held
// there until there is ground. (Set free one step after the other: all at once, the picture may stay behind.)
function sms_citadel_67_arrive()
{
    self notify( #"sms_citadel_67_arrive" );
    self endon( #"sms_citadel_67_arrive" );
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    self.sms_citadel_67_here = 0;
    self.sms_citadel_67_ar_to = level.sms_citadel_67_spawns[ self getentitynumber() % level.sms_citadel_67_spawns.size ];
    if ( isdefined( self.sms_citadel_67_ar_hold ) )
    {
        self unlink();
        self freezecontrols( 0 );
        self.sms_citadel_67_ar_hold delete();
    }
    if ( !isdefined( self.sms_citadel_67_came ) || !sms_citadel_67_in_zone( self.origin ) )
    {
        self dontinterpolate();
        self setorigin( self.sms_citadel_67_ar_to.origin + ( 0, 0, 4 ) );
        self setplayerangles( self.sms_citadel_67_ar_to.angles );
        self.sms_citadel_67_ar_hold = spawn( "script_model", self.sms_citadel_67_ar_to.origin + ( 0, 0, 4 ) );
        self.sms_citadel_67_ar_hold setmodel( "tag_origin" );
        self playerlinkto( self.sms_citadel_67_ar_hold );
        self freezecontrols( 1 );
        self.sms_citadel_67_ar_ok = 0;
        for ( self.sms_citadel_67_ar_n = 0; self.sms_citadel_67_ar_n < 600 && self.sms_citadel_67_ar_ok < 10; self.sms_citadel_67_ar_n++ )
        {
            wait 0.1;
            self.sms_citadel_67_ar_ok = sms_citadel_67_flag( "StartGameTypeCallbackFinished" ) && sms_citadel_67_floor( self.sms_citadel_67_ar_to.origin ) ? self.sms_citadel_67_ar_ok + 1 : 0;
        }
        if ( self.sms_citadel_67_ar_ok < 10 && !isdefined( level.sms_citadel_67_no_floor ) )
        {
            level.sms_citadel_67_no_floor = 1;
            sms_citadel_67_fail( "the ground under the player spawns did not load" );
        }
        self unlink();
        wait 1;
        self freezecontrols( 0 );
        wait 1;
        self.sms_citadel_67_ar_hold delete();
        sms_citadel_67_note( "players", "brought to the player spawns" );
    }
    self.sms_citadel_67_came = 1;
    self.sms_citadel_67_here = 1;
    level.sms_citadel_67_begun = 1;
}

// Players who leave the playing area are told so, and brought back after a few seconds.
function sms_citadel_67_stay_inside()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    self.sms_citadel_67_out = 0;
    while ( 1 )
    {
        wait 0.5;
        if ( !isalive( self ) || !istrue( self.sms_citadel_67_here ) )
        {
            self.sms_citadel_67_out = 0;
            continue;
        }
        if ( sms_citadel_67_inside( self.origin ) )
        {
            self.sms_citadel_67_out = 0;
            if ( self isonground() )
            {
                self.sms_citadel_67_good = self.origin;
            }
            continue;
        }
        self.sms_citadel_67_out++;
        if ( self.sms_citadel_67_out == 4 )
        {
            self iprintlnbold( "Go back to the playing area" );
        }
        if ( self.sms_citadel_67_out >= 14 )
        {
            self.sms_citadel_67_out = 0;
            self dontinterpolate();
            self setorigin( ( isdefined( self.sms_citadel_67_good ) ? self.sms_citadel_67_good : self.sms_citadel_67_ar_to.origin ) + ( 0, 0, 4 ) );
        }
    }
}

function sms_citadel_67_inside( at )
{
    // High above the ground, on a platform of one's own, there is no zone at all: then the one below counts.
    for ( level.sms_citadel_67_ia = 0; level.sms_citadel_67_ia < 12; level.sms_citadel_67_ia++ )
    {
        if ( sms_citadel_67_in_zone( at - ( 0, 0, 200 * level.sms_citadel_67_ia ) ) )
        {
            return 1;
        }
        if ( isdefined( level.sms_citadel_67_iz ) && isdefined( level.sms_citadel_67_iz.var_92781bc7d418ab8a ) )
        {
            return 0;
        }
    }
    return 0;
}

// ---------------------------------------------------------------- the match

// Every service runs in a thread of its own: one that fails takes nothing else with it.
function sms_citadel_67_start()
{
    level endon( #"game_ended" );
    level namespace_60b3bdcc70f79fc6::function_fb7b1af19016b7f4( "StartGameTypeCallbackFinished" );
    sms_citadel_67_note( "state", "building" );
    level thread sms_citadel_67_zones_on();
    level thread sms_citadel_67_power_on();
    level thread sms_citadel_67_find_shapes();
    level thread sms_citadel_67_objects();
    level thread sms_citadel_67_boxes();
    level thread sms_citadel_67_rampage();
    level thread sms_citadel_67_exfil();
    if ( istrue( level.sms_citadel_67_checkpoint_missing ) )
    {
        sms_citadel_67_say( "No solo checkpoint for this mode. Starting a fresh match." );
    }
    if ( isdefined( level.sms_citadel_67_checkpoint ) && level.sms_citadel_67_checkpoint.round > 1 )
    {
        level thread sms_citadel_67_first_round();
    }
    // The map's own machines are set up by now.
    wait 2;
    sms_citadel_67_clear();
    sms_citadel_67_build();
    sms_citadel_67_note( "made", level.sms_citadel_67_made );
    sms_citadel_67_note( "things", getentarray().size );
    sms_citadel_67_note( "state", "running" );
}

// ---------------------------------------------------------------- Save & Quit
// The game notes a match at the end of each round and writes that down when "Save & Quit" is
// chosen: the round, the points, weapons and perks, the map's own doors. It has one file for each
// of its maps, whose name stands in a setting. This map writes into one of its own instead, so
// that no saved match of the game is lost. What only this map has (its doors, switches, items) is
// noted at the same moments, and kept beside it. After the game was closed, the name in Kronos'
// list says that there is a save: the map's menu entry (lua) shows it and starts it again.

function sms_citadel_67_can_save()
{
    return isdefined( level.var_2e516cf97e871b87 ) && isdefined( level.var_2e516cf97e871b87[ "save_and_end_game" ] ) && isdefined( level.var_2e516cf97e871b87[ "save_and_end_game" ][ 0 ] );
}

// The launcher's save of this map is the one of the game's own mode here, and it can go on with no
// other: this match is not saved, and never takes that one's place. (The game saves some rounds by
// itself, too. It has a switch for that, which is as it was in the next match.)
function sms_citadel_67_saves()
{
    level endon( #"game_ended" );
    setdvar( @"sms_citadel_67_save", "off" );
    sms_citadel_67_note( "save", "no" );
    for ( level.sms_citadel_67_sv = 0; level.sms_citadel_67_sv < 2400 && !namespace_60b3bdcc70f79fc6::function_6af4632c5734e07e( #"hash_ce6dbbcbb4e41fbf", #"force_disable_save_load" ); level.sms_citadel_67_sv++ )
    {
        waitframe();
    }
    if ( namespace_60b3bdcc70f79fc6::function_6af4632c5734e07e( #"hash_ce6dbbcbb4e41fbf", #"force_disable_save_load" ) )
    {
        level namespace_60b3bdcc70f79fc6::function_81557bcd4ddf6a05( #"hash_ce6dbbcbb4e41fbf", #"force_disable_save_load" );
    }
    for ( level.sms_citadel_67_sv = 0; level.sms_citadel_67_sv < 480 && !sms_citadel_67_can_save(); level.sms_citadel_67_sv++ )
    {
        wait 0.25;
    }
    if ( sms_citadel_67_can_save() )
    {
        level.var_2e516cf97e871b87[ "save_and_end_game" ][ 0 ] = &sms_citadel_67_saves_not;
    }
}

function sms_citadel_67_saves_not( value )
{
    sms_citadel_67_note( "save", "use the Studio checkpoint" );
}

// Studio's solo checkpoint uses the mod's own store. Native Arcade saves stay owned by Arcade.
// What the player has is written down by the game itself, the way it keeps somebody who loses the
// connection: guns with all that is on them, perks, equipment, field upgrade, GobbleGums, Essence,
// Salvage and the counts of the match. Of armor and self-revives it only reads its own save files,
// so those go in beside it, and each gun once more in short for one the game does not list.
function sms_citadel_67_arcade_checkpoint()
{
    setdvar( @"sms_citadel_67_checkpoint_request", "0" );
    setdvar( @"sms_citadel_67_checkpoint_done", "0" );
    if ( getdvar( @"hash_58c986d5afe9fa0e", "" ) != "sms_citadel_67_continue" )
    {
        return;
    }
    nengine_store_clear( "map_studio_arcade_saves" );
    if ( istrue( nengine_store_load( "map_studio_arcade_saves", "citadel_67" ) ) && nengine_store_get( "map_studio_arcade_saves", "schema" ) == 1 )
    {
        level.sms_citadel_67_ac_round = nengine_store_get( "map_studio_arcade_saves", "round" );
        level.sms_citadel_67_ac_score = nengine_store_get( "map_studio_arcade_saves", "essence" );
        level.sms_citadel_67_ac_mode = nengine_store_get( "map_studio_arcade_saves", "mode" );
        if ( isdefined( level.sms_citadel_67_ac_round ) && level.sms_citadel_67_ac_round >= 1 && level.sms_citadel_67_ac_round <= 999 && isdefined( level.sms_citadel_67_ac_score ) && level.sms_citadel_67_ac_score >= 0 && level.sms_citadel_67_ac_mode == getdvar( @"hash_da1eb79d992f0e28", "" ) )
        {
            level.sms_citadel_67_checkpoint = spawnstruct();
            level.sms_citadel_67_checkpoint.round = level.sms_citadel_67_ac_round;
            level.sms_citadel_67_checkpoint.essence = level.sms_citadel_67_ac_score;
            level.sms_citadel_67_checkpoint.mayhem_egg = istrue( nengine_store_get( "map_studio_arcade_saves", "mayhem_egg" ) );
            // (What is not in the store is 0 there, not undefined. One of before has no values, and says of its
            // guns only what they are.)
            level.sms_citadel_67_checkpoint.values = nengine_store_get( "map_studio_arcade_saves", "values" ) ?? 0;
            level.sms_citadel_67_checkpoint.guns = [];
            for ( level.sms_citadel_67_ac_i = 0; level.sms_citadel_67_ac_i < 4; level.sms_citadel_67_ac_i++ )
            {
                level.sms_citadel_67_ac_name = nengine_store_get( "map_studio_arcade_saves", "gun" + level.sms_citadel_67_ac_i );
                if ( isstring( level.sms_citadel_67_ac_name ) && level.sms_citadel_67_ac_name != "" )
                {
                    level.sms_citadel_67_ac_one = spawnstruct();
                    level.sms_citadel_67_ac_one.name = level.sms_citadel_67_ac_name;
                    if ( level.sms_citadel_67_checkpoint.values > 0 )
                    {
                        level.sms_citadel_67_ac_one.pap = nengine_store_get( "map_studio_arcade_saves", "pap" + level.sms_citadel_67_ac_i );
                        level.sms_citadel_67_ac_one.rarity = nengine_store_get( "map_studio_arcade_saves", "rarity" + level.sms_citadel_67_ac_i );
                        level.sms_citadel_67_ac_one.ammo_mod = nengine_store_get( "map_studio_arcade_saves", "mod" + level.sms_citadel_67_ac_i );
                        level.sms_citadel_67_ac_one.clip = nengine_store_get( "map_studio_arcade_saves", "clip" + level.sms_citadel_67_ac_i );
                        level.sms_citadel_67_ac_one.stock = nengine_store_get( "map_studio_arcade_saves", "stock" + level.sms_citadel_67_ac_i );
                    }
                    level.sms_citadel_67_checkpoint.guns[ level.sms_citadel_67_checkpoint.guns.size ] = level.sms_citadel_67_ac_one;
                }
            }
            level.sms_citadel_67_checkpoint.armor = nengine_store_get( "map_studio_arcade_saves", "armor" );
            level.sms_citadel_67_checkpoint.armor_health = nengine_store_get( "map_studio_arcade_saves", "armor_health" );
            level.sms_citadel_67_checkpoint.plates = nengine_store_get( "map_studio_arcade_saves", "plates" );
            level.sms_citadel_67_checkpoint.revives = nengine_store_get( "map_studio_arcade_saves", "revives" );
            level.sms_citadel_67_checkpoint.revives_used = nengine_store_get( "map_studio_arcade_saves", "revives_used" ) ?? 0;
            level.sms_citadel_67_checkpoint.revives_made = nengine_store_get( "map_studio_arcade_saves", "revives_made" ) ?? 0;
            level.sms_citadel_67_checkpoint.downs = nengine_store_get( "map_studio_arcade_saves", "downs" ) ?? 0;
            // A checkpoint of before has nothing of this: it goes on with its round, Essence and guns.
            level.sms_citadel_67_checkpoint.player = [];
            for ( level.sms_citadel_67_ac_i = 0; level.sms_citadel_67_ac_i < level.sms_citadel_67_checkpoint.values; level.sms_citadel_67_ac_i++ )
            {
                level.sms_citadel_67_ac_name = nengine_store_get( "map_studio_arcade_saves", "k" + level.sms_citadel_67_ac_i );
                level.sms_citadel_67_ac_value = nengine_store_get( "map_studio_arcade_saves", "v" + level.sms_citadel_67_ac_i );
                if ( isdefined( level.sms_citadel_67_ac_name ) && isdefined( level.sms_citadel_67_ac_value ) )
                {
                    sms_citadel_67_kept_in( strtok( level.sms_citadel_67_ac_name, "/" ), level.sms_citadel_67_ac_value );
                }
            }
            return;
        }
    }
    level.sms_citadel_67_checkpoint_missing = 1;
    // Nothing to go on with: its row goes from the list of saved games.
    sms_citadel_67_save_list( "" );
    sms_citadel_67_note( "checkpoint", "unavailable" );
}

// The game keeps a player as lists within lists. In the store each value stands with the way to it:
// "$" before a name, "#" before a number.
function sms_citadel_67_kept_out( node, way )
{
    foreach ( key, value in node )
    {
        if ( !isdefined( value ) )
        {
            continue;
        }
        if ( isarray( value ) )
        {
            sms_citadel_67_kept_out( value, way + ( isstring( key ) ? "$" : "#" ) + key + "/" );
            continue;
        }
        nengine_store_set( "map_studio_arcade_saves", "k" + level.sms_citadel_67_aw_values, way + ( isstring( key ) ? "$" : "#" ) + key );
        nengine_store_set( "map_studio_arcade_saves", "v" + level.sms_citadel_67_aw_values, value );
        level.sms_citadel_67_aw_values++;
    }
}

function sms_citadel_67_kept_in( way, value )
{
    level.sms_citadel_67_ki = [];
    level.sms_citadel_67_ki[ 0 ] = level.sms_citadel_67_checkpoint.player;
    for ( level.sms_citadel_67_ki_at = 1; level.sms_citadel_67_ki_at < way.size; level.sms_citadel_67_ki_at++ )
    {
        level.sms_citadel_67_ki[ level.sms_citadel_67_ki_at ] = level.sms_citadel_67_ki[ level.sms_citadel_67_ki_at - 1 ][ sms_citadel_67_kept_key( way[ level.sms_citadel_67_ki_at - 1 ] ) ] ?? [];
    }
    for ( level.sms_citadel_67_ki_at = way.size - 1; level.sms_citadel_67_ki_at >= 0; level.sms_citadel_67_ki_at-- )
    {
        level.sms_citadel_67_ki[ level.sms_citadel_67_ki_at ][ sms_citadel_67_kept_key( way[ level.sms_citadel_67_ki_at ] ) ] = level.sms_citadel_67_ki_at == way.size - 1 ? value : level.sms_citadel_67_ki[ level.sms_citadel_67_ki_at + 1 ];
    }
    level.sms_citadel_67_checkpoint.player = level.sms_citadel_67_ki[ 0 ];
}

function sms_citadel_67_kept_key( part )
{
    if ( getsubstr( part, 0, 1 ) == "#" )
    {
        return int( getsubstr( part, 1 ) );
    }
    return getsubstr( part, 1 );
}

function sms_citadel_67_arcade_checkpoint_player()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    level namespace_60b3bdcc70f79fc6::function_fb7b1af19016b7f4( "StartGameTypeCallbackFinished" );
    while ( !istrue( self.sms_citadel_67_here ) )
    {
        waitframe();
    }
    // The game gives its self-revives for one player last: nothing of ours is written over after that.
    for ( self.sms_citadel_67_load_wait = 0; self.sms_citadel_67_load_wait < 50 && !istrue( self.b_solo_self_revive ); self.sms_citadel_67_load_wait++ )
    {
        wait 0.1;
    }
    if ( !isalive( self ) )
    {
        return;
    }
    self.sms_citadel_67_ac_all = level.sms_citadel_67_checkpoint.player.size > 0;
    if ( self.sms_citadel_67_ac_all )
    {
        self sms_citadel_67_arcade_player_back();
    }
    self sms_citadel_67_arcade_guns_back();
    if ( !isalive( self ) )
    {
        return;
    }
    self thread sms_citadel_67_arcade_ammo_back();
    self utility::callsharedfunc( #"points", #"set_points", level.sms_citadel_67_checkpoint.essence );
    sms_citadel_67_note( "checkpoint", "resumed" );
    sms_citadel_67_note( "checkpoint_values", level.sms_citadel_67_checkpoint.values );
    self iprintlnbold( "Checkpoint loaded for round " + level.sms_citadel_67_checkpoint.round );
}

function sms_citadel_67_arcade_player_back()
{
    if ( !isdefined( level.zm_save_struct ) )
    {
        level.zm_save_struct = spawnstruct();
    }
    level.zm_save_struct.var_9dce553b2f94bc5c = level.sms_citadel_67_checkpoint.player;
    self namespace_536d6a48aca3a565::restore_player_state( 2, 90 );
    level.zm_save_struct.var_9dce553b2f94bc5c = [];
    if ( isdefined( level.sms_citadel_67_checkpoint.revives ) )
    {
        self.n_self_revives_used = level.sms_citadel_67_checkpoint.revives_used;
        self.num_self_revives_crafted = level.sms_citadel_67_checkpoint.revives_made;
        self.last_stand_count = level.sms_citadel_67_checkpoint.downs;
        self.n_solo_self_revives = ( self.n_solo_self_revives ?? 0 ) + level.sms_citadel_67_checkpoint.revives_made;
        self.n_coop_self_revives = ( self.n_coop_self_revives ?? 0 ) + level.sms_citadel_67_checkpoint.revives_made;
        self namespace_b80f99000c537b86::setselfrevivecount( level.sms_citadel_67_checkpoint.revives );
    }
    if ( isdefined( level.sms_citadel_67_checkpoint.armor ) && level.sms_citadel_67_checkpoint.armor > 0 )
    {
        // Golden armor has been given with the rest: it is as good as it gets.
        if ( !istrue( self.hasgoldenarmorplate ) )
        {
            self zm_armor::give_armor( level.sms_citadel_67_checkpoint.armor );
        }
        self namespace_3a1c89f7c70841b1::function_6a2b9bcb602048f( level.sms_citadel_67_checkpoint.armor_health ?? 0, undefined, 1 );
    }
    if ( isdefined( level.sms_citadel_67_checkpoint.plates ) )
    {
        self namespace_3a1c89f7c70841b1::external_setarmorplates( level.sms_citadel_67_checkpoint.plates );
    }
}

// When the black screen of the beginning goes, the game fills up everybody's guns, unless it goes on
// with a save of its own. Nobody can shoot before that: what the save says is put into them after it.
// (A checkpoint of before says nothing about ammo, and its guns stay full.)
function sms_citadel_67_arcade_ammo_back()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    if ( istrue( self.has_played_intro_animation ) )
    {
        return;
    }
    for ( self.sms_citadel_67_aa_wait = 0; self.sms_citadel_67_aa_wait < 1200 && !istrue( self.has_played_intro_animation ); self.sms_citadel_67_aa_wait++ )
    {
        waitframe();
    }
    waitframe();
    if ( !istrue( self.has_played_intro_animation ) || !isalive( self ) )
    {
        return;
    }
    self.sms_citadel_67_aa_n = 0;
    foreach ( gun in sms_citadel_67_carries( self ) )
    {
        foreach ( info in level.sms_citadel_67_checkpoint.guns )
        {
            if ( gun.basename == info.name && isdefined( info.clip ) && isdefined( info.stock ) )
            {
                self setweaponammoclip( gun, info.clip );
                self setweaponammostock( gun, info.stock );
                self.sms_citadel_67_aa_n++;
            }
        }
    }
    sms_citadel_67_note( "checkpoint_ammo", self.sms_citadel_67_aa_n );
}

// The guns that are not in the player's hands yet: all of them with a checkpoint of before.
function sms_citadel_67_arcade_guns_back()
{
    self.sms_citadel_67_ac_old = sms_citadel_67_carries( self );
    self.sms_citadel_67_ac_miss = [];
    foreach ( info in level.sms_citadel_67_checkpoint.guns )
    {
        self.sms_citadel_67_ac_has = 0;
        foreach ( gun in self.sms_citadel_67_ac_old )
        {
            if ( self.sms_citadel_67_ac_all && gun.basename == info.name )
            {
                self.sms_citadel_67_ac_has = 1;
            }
        }
        if ( self.sms_citadel_67_ac_has )
        {
            continue;
        }
        self.sms_citadel_67_ac_gun = weapon::buildweapon( info.name, getweapondefaultattachments( info.name ) );
        if ( isdefined( self.sms_citadel_67_ac_gun ) && !isnullweapon( self.sms_citadel_67_ac_gun ) && ( info.pap ?? 0 ) > 0 )
        {
            self.sms_citadel_67_ac_gun = self pack_a_punch::rebuild_pap_weapon( self.sms_citadel_67_ac_gun, info.pap );
        }
        if ( isdefined( self.sms_citadel_67_ac_gun ) && !isnullweapon( self.sms_citadel_67_ac_gun ) )
        {
            info.gun = self.sms_citadel_67_ac_gun;
            self.sms_citadel_67_ac_miss[ self.sms_citadel_67_ac_miss.size ] = self.sms_citadel_67_ac_gun;
        }
    }
    sms_citadel_67_note( "checkpoint_guns_by_hand", self.sms_citadel_67_ac_miss.size );
    if ( self.sms_citadel_67_ac_miss.size == 0 )
    {
        return;
    }
    self loadweaponsforplayer( self.sms_citadel_67_ac_miss, 1 );
    for ( self.sms_citadel_67_load_wait = 0; self.sms_citadel_67_load_wait < 50 && !self hasloadedviewweapons( self.sms_citadel_67_ac_miss ); self.sms_citadel_67_load_wait++ )
    {
        wait 0.1;
    }
    if ( !self hasloadedviewweapons( self.sms_citadel_67_ac_miss ) || !isalive( self ) )
    {
        return;
    }
    if ( !self.sms_citadel_67_ac_all )
    {
        foreach ( gun in self.sms_citadel_67_ac_old )
        {
            self takeweapon( gun );
        }
    }
    foreach ( info in level.sms_citadel_67_checkpoint.guns )
    {
        if ( isdefined( info.gun ) )
        {
            self sms_citadel_67_arcade_gun_back( info );
        }
    }
    if ( !self.sms_citadel_67_ac_all || self.sms_citadel_67_ac_old.size == 0 )
    {
        self switchtoweapon( self.sms_citadel_67_ac_miss[ 0 ] );
    }
}

function sms_citadel_67_arcade_gun_back( info )
{
    self giveweapon( info.gun, undefined, 0, -1, 0 );
    self assignweaponprimaryslot( info.gun );
    self givemaxammo( info.gun );
    if ( !isdefined( info.rarity ) )
    {
        return;
    }
    if ( isdefined( info.clip ) && isdefined( info.stock ) )
    {
        self setweaponammoclip( info.gun, info.clip );
        self setweaponammostock( info.gun, info.stock );
    }
    if ( ( info.pap ?? 0 ) > 0 )
    {
        self pack_a_punch::set_pap_level( info.gun, info.pap, 1 );
    }
    self namespace_91497aa03504c5ba::items_weapon_setplayerweaponrarity( info.gun, info.rarity, 1 );
    self namespace_91497aa03504c5ba::items_weapon_setplayerweaponpaplevel( info.gun, info.pap ?? 0, info.rarity );
    if ( isdefined( info.ammo_mod ) && info.ammo_mod != "" && info.ammo_mod != "none" )
    {
        self namespace_cb5c0a8769de6627::function_b166f92c763fbcba( info.gun, info.ammo_mod, 1 );
    }
}

function sms_citadel_67_arcade_save_requests()
{
    level endon( #"game_ended" );
    while ( 1 )
    {
        wait 0.2;
        level.sms_citadel_67_as_player = level.players.size == 1 ? level.players[ 0 ] : undefined;
        level.sms_citadel_67_as_can = isdefined( level.sms_citadel_67_as_player ) && isalive( level.sms_citadel_67_as_player ) && istrue( level.sms_citadel_67_as_player.sms_citadel_67_here ) && isdefined( level.sms_citadel_67_as_player.score ) && sms_citadel_67_round_now() > 0;
        level.sms_citadel_67_as_ready = level.sms_citadel_67_as_can ? "1" : "off";
        if ( getdvar( @"sms_citadel_67_save", "" ) != level.sms_citadel_67_as_ready )
        {
            setdvar( @"sms_citadel_67_save", level.sms_citadel_67_as_ready );
        }
        if ( getdvar( @"sms_citadel_67_checkpoint_request", "0" ) != "1" )
        {
            continue;
        }
        setdvar( @"sms_citadel_67_checkpoint_request", "0" );
        if ( !level.sms_citadel_67_as_can )
        {
            sms_citadel_67_say( "A checkpoint needs one living player in a started round." );
            continue;
        }
        if ( sms_citadel_67_arcade_checkpoint_write( level.sms_citadel_67_as_player ) )
        {
            setdvar( @"sms_citadel_67_checkpoint_done", "1" );
            return;
        }
        sms_citadel_67_say( "The checkpoint could not be written. The match will continue." );
    }
}

function sms_citadel_67_arcade_checkpoint_write( player )
{
    level.sms_citadel_67_aw_round = sms_citadel_67_round_now();
    if ( level.sms_citadel_67_aw_round < 1 || level.sms_citadel_67_aw_round > 999 )
    {
        return 0;
    }
    level.sms_citadel_67_aw_mode = getdvar( @"hash_da1eb79d992f0e28", "" );
    // First what the player has. That takes the game a moment, and all else is of the moment after it.
    if ( !isdefined( level.zm_save_struct ) )
    {
        level.zm_save_struct = spawnstruct();
    }
    level.sms_citadel_67_aw_others = level.zm_save_struct.var_9dce553b2f94bc5c ?? [];
    level.zm_save_struct.var_9dce553b2f94bc5c = [];
    player namespace_536d6a48aca3a565::save_player_state( 2, 90 );
    level.sms_citadel_67_aw_player = level.zm_save_struct.var_9dce553b2f94bc5c;
    level.zm_save_struct.var_9dce553b2f94bc5c = level.sms_citadel_67_aw_others;
    if ( !isdefined( player ) || !isalive( player ) || sms_citadel_67_round_now() < 1 )
    {
        return 0;
    }
    player.zm_save_overwrite_player_index = undefined;
    level.sms_citadel_67_aw_round = sms_citadel_67_round_now();
    // A match that goes on begins in round 1, and gets to its round when that has begun.
    if ( isdefined( level.sms_citadel_67_checkpoint ) && level.sms_citadel_67_checkpoint.round > level.sms_citadel_67_aw_round )
    {
        level.sms_citadel_67_aw_round = level.sms_citadel_67_checkpoint.round;
    }
    nengine_store_clear( "map_studio_arcade_saves" );
    nengine_store_load( "map_studio_arcade_saves", "citadel_67" );
    level.sms_citadel_67_aw_serial = ( nengine_store_get( "map_studio_arcade_saves", "serial" ) ?? 0 ) + 1;
    nengine_store_clear( "map_studio_arcade_saves" );
    nengine_store_set( "map_studio_arcade_saves", "schema", 1 );
    nengine_store_set( "map_studio_arcade_saves", "serial", level.sms_citadel_67_aw_serial );
    nengine_store_set( "map_studio_arcade_saves", "round", level.sms_citadel_67_aw_round );
    nengine_store_set( "map_studio_arcade_saves", "essence", int( player.score ) );
    nengine_store_set( "map_studio_arcade_saves", "mode", level.sms_citadel_67_aw_mode );
    nengine_store_set( "map_studio_arcade_saves", "mayhem_egg", istrue( level.sms_citadel_67_mayhem_egg ) );
    level.sms_citadel_67_aw_guns = sms_citadel_67_carries( player );
    for ( level.sms_citadel_67_aw_i = 0; level.sms_citadel_67_aw_i < min( level.sms_citadel_67_aw_guns.size, 4 ); level.sms_citadel_67_aw_i++ )
    {
        level.sms_citadel_67_aw_gun = level.sms_citadel_67_aw_guns[ level.sms_citadel_67_aw_i ];
        nengine_store_set( "map_studio_arcade_saves", "gun" + level.sms_citadel_67_aw_i, level.sms_citadel_67_aw_gun.basename );
        nengine_store_set( "map_studio_arcade_saves", "pap" + level.sms_citadel_67_aw_i, int( player pack_a_punch::function_4076e550fc9264d1( level.sms_citadel_67_aw_gun ) ?? 0 ) );
        nengine_store_set( "map_studio_arcade_saves", "rarity" + level.sms_citadel_67_aw_i, int( player namespace_91497aa03504c5ba::items_weapon_getplayerweaponrarity( level.sms_citadel_67_aw_gun ) ?? 0 ) );
        nengine_store_set( "map_studio_arcade_saves", "mod" + level.sms_citadel_67_aw_i, player namespace_cb5c0a8769de6627::function_2ab509d11ab43364( level.sms_citadel_67_aw_gun ) ?? "" );
        nengine_store_set( "map_studio_arcade_saves", "clip" + level.sms_citadel_67_aw_i, int( player getweaponammoclip( level.sms_citadel_67_aw_gun ) ) );
        nengine_store_set( "map_studio_arcade_saves", "stock" + level.sms_citadel_67_aw_i, int( player getweaponammostock( level.sms_citadel_67_aw_gun ) ) );
    }
    nengine_store_set( "map_studio_arcade_saves", "armor", int( player.var_da4a8128a869b164 ?? 0 ) );
    nengine_store_set( "map_studio_arcade_saves", "armor_health", int( player.var_f0c9e2c7c2b57263 ?? 0 ) );
    nengine_store_set( "map_studio_arcade_saves", "plates", int( player namespace_3a1c89f7c70841b1::getcurrentplatecount() ?? 0 ) );
    nengine_store_set( "map_studio_arcade_saves", "revives", int( player namespace_b80f99000c537b86::getselfrevivecount() ?? 0 ) );
    nengine_store_set( "map_studio_arcade_saves", "revives_used", int( player.n_self_revives_used ?? 0 ) );
    nengine_store_set( "map_studio_arcade_saves", "revives_made", int( player.num_self_revives_crafted ?? 0 ) );
    nengine_store_set( "map_studio_arcade_saves", "downs", int( player.last_stand_count ?? 0 ) );
    level.sms_citadel_67_aw_values = 0;
    sms_citadel_67_kept_out( level.sms_citadel_67_aw_player, "" );
    nengine_store_set( "map_studio_arcade_saves", "values", level.sms_citadel_67_aw_values );
    // Confirm it can be read back before ending the match or adding it to the list of saved games.
    nengine_store_save( "map_studio_arcade_saves", "citadel_67" );
    nengine_store_clear( "map_studio_arcade_saves" );
    if ( !istrue( nengine_store_load( "map_studio_arcade_saves", "citadel_67" ) ) || nengine_store_get( "map_studio_arcade_saves", "serial" ) != level.sms_citadel_67_aw_serial || nengine_store_get( "map_studio_arcade_saves", "values" ) != level.sms_citadel_67_aw_values )
    {
        return 0;
    }
    level.sms_citadel_67_aw_letter = level.sms_citadel_67_aw_mode == "zm_rb_r_mod_survival" ? "c" : "s";
    if ( istrue( level.sms_citadel_67_mayhem_egg ) )
    {
        level.sms_citadel_67_aw_letter = "m";
    }
    sms_citadel_67_save_list( level.sms_citadel_67_aw_letter + ".ztron4" );
    sms_citadel_67_note( "checkpoint", "saved" );
    sms_citadel_67_note( "checkpoint_values", level.sms_citadel_67_aw_values );
    return 1;
}

// Ours comes last, as Kronos cuts a full list from the front; all others stay as they are.
function sms_citadel_67_save_list( word )
{
    level.sms_citadel_67_sl = strtok( getdvar( "kronos_bo6_var", "" ), ";" );
    level.sms_citadel_67_sl_text = "";
    for ( level.sms_citadel_67_sl_i = 0; level.sms_citadel_67_sl_i < level.sms_citadel_67_sl.size; level.sms_citadel_67_sl_i++ )
    {
        level.sms_citadel_67_sl_one = strtok( level.sms_citadel_67_sl[ level.sms_citadel_67_sl_i ], "=" );
        if ( level.sms_citadel_67_sl_one.size < 1 || level.sms_citadel_67_sl_one[ 0 ] != "sms_citadel_67" )
        {
            level.sms_citadel_67_sl_text = level.sms_citadel_67_sl_text + level.sms_citadel_67_sl[ level.sms_citadel_67_sl_i ] + ";";
        }
    }
    setdvar( "kronos_bo6_var", word == "" ? level.sms_citadel_67_sl_text : level.sms_citadel_67_sl_text + "sms_citadel_67=" + word + ";" );
}

function sms_citadel_67_zones_on()
{
    level endon( #"game_ended" );
    while ( !isdefined( level.var_63a203e154ffeca0 ) )
    {
        waitframe();
    }
    for ( level.sms_citadel_67_zo = 0; level.sms_citadel_67_zo < level.sms_citadel_67_zones.size; level.sms_citadel_67_zo++ )
    {
        if ( isdefined( namespace_63a203e154ffeca0::get_zone_struct( level.sms_citadel_67_zones[ level.sms_citadel_67_zo ] ) ) )
        {
            namespace_63a203e154ffeca0::set_zone_enabled( level.sms_citadel_67_zones[ level.sms_citadel_67_zo ], 1 );
        }
        else
        {
            sms_citadel_67_fail( "no zone " + level.sms_citadel_67_zones[ level.sms_citadel_67_zo ] );
        }
    }
    // The zone it has lies far below all of its arenas. Those that are played in belong to it now.
    level.sms_citadel_67_gd = [];
    for ( level.sms_citadel_67_gd_i = 0; level.sms_citadel_67_gd_i < level.sms_citadel_67_spawns.size; level.sms_citadel_67_gd_i++ )
    {
        sms_citadel_67_belongs( level.sms_citadel_67_spawns[ level.sms_citadel_67_gd_i ].origin );
    }
    for ( level.sms_citadel_67_gd_i = 0; level.sms_citadel_67_gd_i < level.sms_citadel_67_parts.size; level.sms_citadel_67_gd_i++ )
    {
        sms_citadel_67_belongs( level.sms_citadel_67_parts[ level.sms_citadel_67_gd_i ].origin );
    }
    for ( level.sms_citadel_67_gd_i = 0; level.sms_citadel_67_gd_i < level.sms_citadel_67_box_at.size; level.sms_citadel_67_gd_i++ )
    {
        sms_citadel_67_belongs( level.sms_citadel_67_box_at[ level.sms_citadel_67_gd_i ].origin );
    }
    for ( level.sms_citadel_67_gd_i = 0; level.sms_citadel_67_gd_i < level.sms_citadel_67_entries.size; level.sms_citadel_67_gd_i++ )
    {
        sms_citadel_67_belongs( level.sms_citadel_67_entries[ level.sms_citadel_67_gd_i ].origin );
    }
    wait 0.5;
    sms_citadel_67_note( "ground", level.sms_citadel_67_gd.size );
    if ( !sms_citadel_67_in_zone( level.sms_citadel_67_spawns[ 0 ].origin ) )
    {
        sms_citadel_67_fail( "the ground does not count as a zone" );
    }
}

// All there is round a place, unless something near it has seen to that.
function sms_citadel_67_belongs( at )
{
    for ( level.sms_citadel_67_gd_k = 0; level.sms_citadel_67_gd_k < level.sms_citadel_67_gd.size; level.sms_citadel_67_gd_k++ )
    {
        if ( distancesquared( at, level.sms_citadel_67_gd[ level.sms_citadel_67_gd_k ].sms_citadel_67_round ) < 9000000 )
        {
            return;
        }
    }
    level.sms_citadel_67_gd_one = spawn( "trigger_radius", at - ( 0, 0, 3000 ), 0, 6000, 6000 );
    if ( !isdefined( level.sms_citadel_67_gd_one ) )
    {
        return;
    }
    level.sms_citadel_67_gd_one.sms_citadel_67_round = at;
    namespace_63a203e154ffeca0::function_984e2bf699c3c42a( level.sms_citadel_67_zones[ 0 ], level.sms_citadel_67_gd_one );
    level.sms_citadel_67_gd[ level.sms_citadel_67_gd.size ] = level.sms_citadel_67_gd_one;
}

function sms_citadel_67_power_on()
{
    if ( !sms_citadel_67_flag( "power_on" ) )
    {
        level namespace_60b3bdcc70f79fc6::function_36488e0e5a90d20f( "power_on" );
    }
}

function sms_citadel_67_first_round()
{
    level endon( #"game_ended" );
    for ( level.sms_citadel_67_fr = 0; level.sms_citadel_67_fr < 240 && !( isdefined( level.var_6781718da4f78d1c ) && isdefined( level.var_6781718da4f78d1c.state ) && level.var_6781718da4f78d1c.state == 1 ); level.sms_citadel_67_fr++ )
    {
        wait 0.5;
    }
    if ( !isdefined( level.var_6781718da4f78d1c ) || !isdefined( level.var_6781718da4f78d1c.state ) || level.var_6781718da4f78d1c.state != 1 )
    {
        sms_citadel_67_fail( "the first round could not be set" );
        return;
    }
    wait 1;
    // The round that has begun ends, and this one is next.
    if ( isdefined( level.sms_citadel_67_checkpoint ) )
    {
        level.var_dc917abcf5b8f749 = level.sms_citadel_67_checkpoint.round;
    }
    if ( isdefined( level.var_a009ab14ee0d3223 ) )
    {
        level.var_a009ab14ee0d3223.state = 2;
        return;
    }
    level.var_6781718da4f78d1c notify( #"hash_ebf555762278f138" );
}

// Whether one of the map's own machines is taken away: in the zones that are played in all are,
// unless they stay; the ones that are named always.
function sms_citadel_67_goes( s )
{
    if ( !isdefined( s ) || !isdefined( s.origin ) || istrue( s.sms_citadel_67_own ) )
    {
        return 0;
    }
    return sms_citadel_67_in_zone( s.origin );
}

function sms_citadel_67_clear()
{
    sms_citadel_67_clear_list( level.var_2ad433898c7f6057 );
    sms_citadel_67_clear_list( level.var_db52bcfd04d45a7a );
    sms_citadel_67_clear_list( level.var_52e94a468e66d601 );
    sms_citadel_67_clear_list( level.var_fa3dd255ec3da526 );
    sms_citadel_67_clear_list( level.var_e0910c7bd4aab6fc );
    sms_citadel_67_clear_list( level.var_caf65b937e9cbfaf );
    if ( isdefined( level.var_6c83d1b7ba6fafa5 ) )
    {
        sms_citadel_67_clear_list( level.var_6c83d1b7ba6fafa5.var_ea07e36d8fd28578 );
    }
}

function sms_citadel_67_clear_list( list )
{
    if ( !isdefined( list ) )
    {
        return;
    }
    for ( level.sms_citadel_67_cl = 0; level.sms_citadel_67_cl < list.size; level.sms_citadel_67_cl++ )
    {
        if ( sms_citadel_67_goes( list[ level.sms_citadel_67_cl ] ) )
        {
            level thread sms_citadel_67_take_away( list[ level.sms_citadel_67_cl ] );
            waitframe();
        }
    }
}

// Out of the game's lists first, so nothing reaches a machine that is gone.
function sms_citadel_67_take_away( s )
{
    level.var_2ad433898c7f6057 = sms_citadel_67_without( level.var_2ad433898c7f6057, s );
    level.var_db52bcfd04d45a7a = sms_citadel_67_without( level.var_db52bcfd04d45a7a, s );
    level.var_52e94a468e66d601 = sms_citadel_67_without( level.var_52e94a468e66d601, s );
    level.var_fa3dd255ec3da526 = sms_citadel_67_without( level.var_fa3dd255ec3da526, s );
    level.var_e0910c7bd4aab6fc = sms_citadel_67_without( level.var_e0910c7bd4aab6fc, s );
    level.var_caf65b937e9cbfaf = sms_citadel_67_without( level.var_caf65b937e9cbfaf, s );
    if ( isdefined( level.var_6c83d1b7ba6fafa5 ) )
    {
        level.var_6c83d1b7ba6fafa5.var_ea07e36d8fd28578 = sms_citadel_67_without( level.var_6c83d1b7ba6fafa5.var_ea07e36d8fd28578, s );
    }
    sms_citadel_67_free( s.var_b69810c6c14b1634 );
    sms_citadel_67_free( s.var_370acb837a3a86c3 );
    sms_citadel_67_free( s.var_ed56d91af64d44bc );
    sms_citadel_67_free( s.var_38ab0335efaa5fa5 );
    sms_citadel_67_free( s.var_7fac639c5e7fd54 );
    sms_citadel_67_free( s.var_31b963920e4331f3 );
    sms_citadel_67_free( s.var_f9b6c5834058f21c );
}

function sms_citadel_67_without( list, s )
{
    return isdefined( list ) ? function_95e538e1f602b947( list, s ) : undefined;
}

function sms_citadel_67_free( e )
{
    if ( !isdefined( e ) )
    {
        return;
    }
    sms_citadel_67_kill( e.var_d3e9ac2f3fe07320 );
    sms_citadel_67_kill( e.var_a3338cc37b82b7b3 );
    if ( isdefined( e.var_4cf63ec91b753a3c ) && e.var_4cf63ec91b753a3c != e )
    {
        sms_citadel_67_kill( e.var_4cf63ec91b753a3c );
    }
    sms_citadel_67_kill( e );
}

// One after the other; one that breaks off is noted and the next one begins.
function sms_citadel_67_build()
{
    sms_citadel_67_await_shapes();
    for ( level.sms_citadel_67_bu = 0; level.sms_citadel_67_bu < level.sms_citadel_67_parts.size; level.sms_citadel_67_bu++ )
    {
        level.sms_citadel_67_bu_one = level.sms_citadel_67_parts[ level.sms_citadel_67_bu ];
        level.sms_citadel_67_bu_one.done = 0;
        level.sms_citadel_67_bu_one.made = 0;
        level thread sms_citadel_67_build_one( level.sms_citadel_67_bu_one );
        for ( level.sms_citadel_67_bu_wait = 0; level.sms_citadel_67_bu_wait < 60 && !level.sms_citadel_67_bu_one.done; level.sms_citadel_67_bu_wait++ )
        {
            waitframe();
        }
        if ( istrue( level.sms_citadel_67_bu_one.made ) )
        {
            level.sms_citadel_67_made++;
        }
        else
        {
            sms_citadel_67_fail( level.sms_citadel_67_bu_one.label );
        }
    }
}

function sms_citadel_67_build_one( p )
{
    if ( p.kind == "door" || p.kind == "wall" )
    {
        sms_citadel_67_close( p );
        p.done = 1;
        return;
    }
    p.s = spawnstruct();
    p.s.origin = p.origin;
    p.s.angles = ( 0, p.yaw, 0 );
    p.s.sms_citadel_67_own = 1;
    if ( p.kind == "fizz" )
    {
        p.made = sms_citadel_67_fizz( p.s );
    }
    if ( p.kind == "pap" )
    {
        // Switched on from the start.
        p.s.var_e502d431f3ba8706 = 1;
        if ( isdefined( level.var_7ebad24685cd9f8c ) )
        {
            if ( istrue( level.var_d73c5ded92f4f4bd ) )
            {
                // In Mayhem the weapon goes into the machine and comes out of it, and nobody can use it again
                // before that is over. The game sets both together. With the first alone it stays locked for good.
                level.var_7ebad24685cd9f8c.var_2a42ba6a1a4e260d = 1;
            }
        }
        p.s namespace_167cc53cd3a6c3cc::function_168917014e423ee8();
        p.made = isdefined( p.s.var_370acb837a3a86c3 );
    }
    if ( p.kind == "arsenal" )
    {
        p.s.var_e502d431f3ba8706 = 1;
        p.s namespace_dc529560fdc5ad58::function_619c087f75c8b87b( spawnstruct() );
        p.made = isdefined( p.s.var_ed56d91af64d44bc );
    }
    if ( p.kind == "ammo" && isdefined( level.var_6c83d1b7ba6fafa5 ) )
    {
        namespace_a24e356acbeb4f99::function_48881059553792e5( p.s );
        p.made = isdefined( p.s.var_38ab0335efaa5fa5 );
        if ( p.made )
        {
            // Its model has no body, as that of the Mystery Box.
            p.body = sms_citadel_67_body( p.origin + ( 0, 0, 20 ), p.s.angles, ( 38, 53, 40 ), 0, 0, "asks" );
        }
    }
    if ( p.kind == "gum" && isdefined( level.var_e0910c7bd4aab6fc ) )
    {
        p.s namespace_adb04aeb7ba103ef::function_9a3e81eb8357ad32( p.s );
        p.made = isdefined( p.s.var_31b963920e4331f3 );
    }
    if ( p.kind == "weapon" || p.kind == "armor" )
    {
        p.made = sms_citadel_67_wall_buy( p );
    }
    p.done = 1;
}

// The Wunderfizz runs from the first round, without power.
function sms_citadel_67_fizz_early()
{
    level endon( #"game_ended" );
    for ( level.sms_citadel_67_fe = 0; level.sms_citadel_67_fe < 600 && !isdefined( level.var_7ebad24685cd9f8c ); level.sms_citadel_67_fe++ )
    {
        waitframe();
    }
    for ( level.sms_citadel_67_fe = 0; level.sms_citadel_67_fe < 60; level.sms_citadel_67_fe++ )
    {
        if ( !isdefined( level.var_1d3d915cc555bf38 ) )
        {
            level.var_1d3d915cc555bf38 = [];
        }
        level.var_1d3d915cc555bf38[ "specialty_choice" ] = 1;
        if ( isdefined( level.var_7ebad24685cd9f8c ) && isdefined( level.var_7ebad24685cd9f8c.var_7910192e66e7774c ) )
        {
            level.var_7ebad24685cd9f8c.var_7910192e66e7774c = 0;
        }
        wait 1;
    }
}

function sms_citadel_67_fizz( s )
{
    if ( !isdefined( level.var_e00171381ac7e63b ) || !isdefined( level.var_e00171381ac7e63b[ "specialty_wunderfizz" ] ) )
    {
        // Every other map says which machine it is.
        level.var_e00171381ac7e63b[ "specialty_wunderfizz" ] = spawnstruct();
        level.var_e00171381ac7e63b[ "specialty_wunderfizz" ].var_1677a2204cef6d98 = "sat_zm_machine_wunderfizz";
    }
    if ( !isdefined( level.var_7ebad24685cd9f8c ) )
    {
        return 0;
    }
    // On maps where it moves it would wait for a round; this one stays.
    level.sms_citadel_67_fz_move = level.var_7ebad24685cd9f8c.var_c0e626638c3cdd4c;
    level.sms_citadel_67_fz_power = level.var_49f0f335e954bf2a;
    level.var_7ebad24685cd9f8c.var_c0e626638c3cdd4c = undefined;
    level.var_49f0f335e954bf2a = 0;
    s namespace_34fc1661493f2405::function_e3d3bfcc06c89350( spawnstruct() );
    level.var_7ebad24685cd9f8c.var_c0e626638c3cdd4c = level.sms_citadel_67_fz_move;
    waitframe();
    level.var_49f0f335e954bf2a = level.sms_citadel_67_fz_power;
    return isdefined( s.var_b69810c6c14b1634 );
}

function sms_citadel_67_wall_buy( p )
{
    // The chalk faces to the right of its model.
    p.s.angles = ( 0, p.yaw + 90, 0 );
    p.s.var_94650194e2160349 = p.key;
    p.s.var_7a79ab9ba818f9d7 = "green";
    // As rare as the map sells it.
    p.like = sms_citadel_67_structs( p.key, "script_noteworthy" );
    if ( isdefined( p.like ) && p.like.size > 0 && isdefined( p.like[ 0 ].var_7a79ab9ba818f9d7 ) )
    {
        p.s.var_7a79ab9ba818f9d7 = p.like[ 0 ].var_7a79ab9ba818f9d7;
    }
    namespace_a2d5c07a0ea12ae::function_c2a9b9b2e4b90c0a( p.s );
    if ( !isdefined( p.s.var_f9b6c5834058f21c ) && p.kind == "armor" && p.key != "wallbuy_zm_t10_armor_rare" )
    {
        p.s.var_94650194e2160349 = "wallbuy_zm_t10_armor_rare";
        namespace_a2d5c07a0ea12ae::function_c2a9b9b2e4b90c0a( p.s );
    }
    if ( p.kind == "armor" && isdefined( p.s.var_f9b6c5834058f21c ) && sms_citadel_67_in_cursed() )
    {
        level thread sms_citadel_67_gold( p, p.s.var_f9b6c5834058f21c );
    }
    return isdefined( p.s.var_f9b6c5834058f21c );
}

// From Tier I on it sells Golden Armor to who has Level III. The game leaves its outline as it was: it is
// gold here as soon as that is what everybody gets or has, and the game's own again when somebody has less.
function sms_citadel_67_gold( p, buy )
{
    level endon( #"game_ended" );
    p.gold = 0;
    while ( isdefined( buy ) )
    {
        wait 0.25;
        if ( !isdefined( level.var_7b4a8d359bf67f40 ) || level.var_7b4a8d359bf67f40 < 1 )
        {
            continue;
        }
        if ( !isdefined( level.var_c3cbabc25cac9c8e ) && isdefined( level.var_e6ba7855184ccee ) && isdefined( level.var_e6ba7855184ccee.var_b4e9f711cc353b61 ) )
        {
            // Its name and price beside it.
            level.var_c3cbabc25cac9c8e = function_6071eb16b74b2e99( level.var_e6ba7855184ccee.var_b4e9f711cc353b61 );
        }
        p.gold_now = level.players.size > 0;
        foreach ( player in level.players )
        {
            if ( isdefined( player ) && !istrue( player.var_a1faa64d8c07872e ) && ( player.var_da4a8128a869b164 ?? 0 ) < 3 )
            {
                p.gold_now = 0;
            }
        }
        if ( !isdefined( buy ) || p.gold_now == p.gold )
        {
            continue;
        }
        p.gold = p.gold_now;
        p.gold_state = p.gold ? "orange" : "universal";
        if ( buy function_67c8eb8480801905( "wallbuy", p.gold_state ) )
        {
            buy setscriptablepartstate( "wallbuy", p.gold_state );
            sms_citadel_67_note( "armor_outline", p.gold ? "gold" : "as the game has it" );
        }
    }
}

// ---------------------------------------------------------------- doors and invisible walls

// What stops players stands in it (sms_citadel_67_fill), and zombies walk round it.
function sms_citadel_67_close( p )
{
    p.mid = p.origin + rotatevector( ( 0, 0, p.dims[ 2 ] / 2 ), p.angles );
    sms_citadel_67_fill( p );
    p.nav = sms_citadel_67_around( p.mid, p.dims / 2, p.angles );
    p.made = 1;
    if ( p.kind != "door" )
    {
        return;
    }
}

// Zombies walk round it. That reaches 24 below what it is for: on a slope some of the ground
// is lower than its foot, and there they walked through (seen in the game).
function sms_citadel_67_around( mid, half, angles )
{
    return function_6575994e0b3dcc16( mid - ( 0, 0, 12 ), half + ( 0, 0, 12 ), angles );
}

// ---------------------------------------------------------------- what stops players

// What players run into is made of the map's own invisible walls: copies of them, which take any
// size from a tenth to ten times when it is told before the copy is made (measured in the game, as
// is that a player walks along them, rides on them and is pushed by them as by any wall; put back
// by a script they trembled in front of it). A map has 65 to 215 of those. Many are no plain boxes
// or are for something else, so some are tried first, high up in the air: what stops a player flat
// from every side is a shape to build with.
function sms_citadel_67_find_shapes()
{
    level endon( #"game_ended" );
    level.sms_citadel_67_shapes = [];
    level.sms_citadel_67_fits = [];
    level.sms_citadel_67_fsh_at = sms_citadel_67_empty_air();
    if ( isdefined( level.sms_citadel_67_fsh_at ) )
    {
        // One that some of the maps have among their models.
        sms_citadel_67_try_shape( undefined, "player32x32x256", ( 16, 16, 128 ), ( 0, 0, 128 ) );
        level.sms_citadel_67_fsh_all = getentarray( "script_brushmodel", "classname" );
        level.sms_citadel_67_fsh_tried = 0;
        // First those of supply crates and doors, which are plain boxes, then those with whole numbers
        // for a size (many of them are), then those with a name, then the others.
        for ( level.sms_citadel_67_fsh = 0; level.sms_citadel_67_fsh < level.sms_citadel_67_fsh_all.size * 4 && level.sms_citadel_67_fsh_tried < 60 && level.sms_citadel_67_shapes.size < 10; level.sms_citadel_67_fsh++ )
        {
            level.sms_citadel_67_fsh_e = level.sms_citadel_67_fsh_all[ level.sms_citadel_67_fsh % level.sms_citadel_67_fsh_all.size ];
            if ( !isdefined( level.sms_citadel_67_fsh_e ) || !isdefined( level.sms_citadel_67_fsh_e.origin ) || isdefined( level.sms_citadel_67_fsh_e.angles ) && level.sms_citadel_67_fsh_e.angles != ( 0, 0, 0 ) )
            {
                continue;
            }
            level.sms_citadel_67_fsh_mid = level.sms_citadel_67_fsh_e getpointinbounds( 0, 0, 0 );
            // What the game says is one larger to every side than what stops.
            level.sms_citadel_67_fsh_half = level.sms_citadel_67_fsh_e getpointinbounds( 1, 1, 1 ) - level.sms_citadel_67_fsh_mid;
            level.sms_citadel_67_fsh_half = ( abs( level.sms_citadel_67_fsh_half[ 0 ] ) - 1, abs( level.sms_citadel_67_fsh_half[ 1 ] ) - 1, abs( level.sms_citadel_67_fsh_half[ 2 ] ) - 1 );
            level.sms_citadel_67_fsh_name = level.sms_citadel_67_fsh_e.targetname ?? "";
            level.sms_citadel_67_fsh_turn = issubstr( level.sms_citadel_67_fsh_name, "care_package" ) || issubstr( level.sms_citadel_67_fsh_name, "doorbuy_door" ) ? 0 : ( sms_citadel_67_whole( level.sms_citadel_67_fsh_half ) ? 1 : ( level.sms_citadel_67_fsh_name != "" ? 2 : 3 ) );
            if ( level.sms_citadel_67_fsh_turn == int( level.sms_citadel_67_fsh / level.sms_citadel_67_fsh_all.size ) && sms_citadel_67_new_shape( level.sms_citadel_67_fsh_half ) )
            {
                level.sms_citadel_67_fsh_tried++;
                sms_citadel_67_try_shape( level.sms_citadel_67_fsh_e, "", level.sms_citadel_67_fsh_half, level.sms_citadel_67_fsh_mid - level.sms_citadel_67_fsh_e.origin );
            }
        }
    }
    // Every map has this one, for players only: 42 wide, 59 high and ten-sided, so the last choice.
    sms_citadel_67_add_shape( undefined, "streak_t10_vm_sentry_turret_invis_base_zm", ( 20, 20, 29.4 ), ( 0, 0, 29.4 ), 0 );
    level.sms_citadel_67_shaped_up = 1;
    sms_citadel_67_note( "shapes", level.sms_citadel_67_shapes.size );
}

// Before anything is put up that stops players.
function sms_citadel_67_await_shapes()
{
    for ( self.sms_citadel_67_as_n = 0; self.sms_citadel_67_as_n < 300 && !istrue( level.sms_citadel_67_shaped_up ); self.sms_citadel_67_as_n++ )
    {
        waitframe();
    }
}

// Where nothing is for 600 to every side.
function sms_citadel_67_empty_air()
{
    if ( isdefined( level.sms_citadel_67_spawns ) && level.sms_citadel_67_spawns.size > 0 )
    {
        level.sms_citadel_67_air_from = level.sms_citadel_67_spawns[ 0 ].origin;
    }
    while ( !isdefined( level.sms_citadel_67_air_from ) )
    {
        waitframe();
        if ( isdefined( level.players ) && level.players.size > 0 )
        {
            level.sms_citadel_67_air_from = level.players[ 0 ].origin;
        }
    }
    for ( level.sms_citadel_67_air_i = 0; level.sms_citadel_67_air_i < 40; level.sms_citadel_67_air_i++ )
    {
        level.sms_citadel_67_air_at = level.sms_citadel_67_air_from + ( ( level.sms_citadel_67_air_i % 5 - 2 ) * 700, 0, 1200 + int( level.sms_citadel_67_air_i / 5 ) * 900 );
        if ( sms_citadel_67_far_off( level.sms_citadel_67_air_at, ( 600, 0, 0 ) ) && sms_citadel_67_far_off( level.sms_citadel_67_air_at, ( 0, 600, 0 ) ) && sms_citadel_67_far_off( level.sms_citadel_67_air_at, ( 0, 0, 600 ) ) && sms_citadel_67_far_off( level.sms_citadel_67_air_at, ( 420, 420, 0 ) ) && sms_citadel_67_far_off( level.sms_citadel_67_air_at, ( 420, -420, 0 ) ) )
        {
            return level.sms_citadel_67_air_at;
        }
    }
    return undefined;
}

function sms_citadel_67_far_off( at, by )
{
    return distancesquared( playerphysicstrace( at - by, at + by ), at + by ) < 1 && distancesquared( playerphysicstrace( at + by, at - by ), at - by ) < 1;
}

function sms_citadel_67_whole( half )
{
    return abs( half[ 0 ] - int( half[ 0 ] + 0.5 ) ) + abs( half[ 1 ] - int( half[ 1 ] + 0.5 ) ) + abs( half[ 2 ] - int( half[ 2 ] + 0.5 ) ) < 0.02;
}

// How long it is for its longest side: the middle side, the shortest one.
function sms_citadel_67_ratio( half )
{
    level.sms_citadel_67_rat_most = max( half[ 0 ], max( half[ 1 ], half[ 2 ] ) );
    level.sms_citadel_67_rat_least = min( half[ 0 ], min( half[ 1 ], half[ 2 ] ) );
    return ( ( half[ 0 ] + half[ 1 ] + half[ 2 ] - level.sms_citadel_67_rat_most - level.sms_citadel_67_rat_least ) / level.sms_citadel_67_rat_most, level.sms_citadel_67_rat_least / level.sms_citadel_67_rat_most, 0 );
}

// Neither too small nor too large to try, and not like one that is there: they take any size.
function sms_citadel_67_new_shape( half )
{
    if ( min( half[ 0 ], min( half[ 1 ], half[ 2 ] ) ) < 2 || max( half[ 0 ], max( half[ 1 ], half[ 2 ] ) ) > 520 )
    {
        return 0;
    }
    level.sms_citadel_67_nsh_r = sms_citadel_67_ratio( half );
    level.sms_citadel_67_nsh_like = 0;
    for ( level.sms_citadel_67_nsh = 0; level.sms_citadel_67_nsh < level.sms_citadel_67_shapes.size; level.sms_citadel_67_nsh++ )
    {
        level.sms_citadel_67_nsh_o = level.sms_citadel_67_shapes[ level.sms_citadel_67_nsh ].ratio;
        if ( abs( level.sms_citadel_67_nsh_o[ 0 ] - level.sms_citadel_67_nsh_r[ 0 ] ) < 0.15 && abs( level.sms_citadel_67_nsh_o[ 1 ] - level.sms_citadel_67_nsh_r[ 1 ] ) < 0.05 )
        {
            // One more where that one stops shots as well: this one may not.
            level.sms_citadel_67_nsh_like += level.sms_citadel_67_shapes[ level.sms_citadel_67_nsh ].shots ? 1 : 2;
        }
    }
    return level.sms_citadel_67_nsh_like < 2;
}

function sms_citadel_67_add_shape( brush, model, half, off, shots )
{
    level.sms_citadel_67_adh = spawnstruct();
    level.sms_citadel_67_adh.brush = brush;
    level.sms_citadel_67_adh.model = model;
    level.sms_citadel_67_adh.half = half;
    level.sms_citadel_67_adh.off = off;
    level.sms_citadel_67_adh.shots = shots;
    level.sms_citadel_67_adh.ratio = sms_citadel_67_ratio( half );
    level.sms_citadel_67_shapes[ level.sms_citadel_67_shapes.size ] = level.sms_citadel_67_adh;
}

// Puts one up in the empty air and comes at it from everywhere.
function sms_citadel_67_try_shape( brush, model, half, off )
{
    level.sms_citadel_67_tsh = sms_citadel_67_shape_there( brush, model, level.sms_citadel_67_fsh_at - off, ( 0, 0, 0 ), 1 );
    if ( !isdefined( level.sms_citadel_67_tsh ) )
    {
        return;
    }
    waitframe();
    waitframe();
    if ( sms_citadel_67_is_box( level.sms_citadel_67_fsh_at, half ) )
    {
        level.sms_citadel_67_tsh_far = level.sms_citadel_67_fsh_at + ( half[ 0 ] + 40, 0, 0 );
        level.sms_citadel_67_tsh_hit = physicstrace( level.sms_citadel_67_tsh_far, level.sms_citadel_67_fsh_at );
        // Whether shots stop there as well.
        sms_citadel_67_add_shape( brush, model, half, off, distancesquared( level.sms_citadel_67_tsh_hit, level.sms_citadel_67_fsh_at ) > 1 ? 1 : 0 );
    }
    level.sms_citadel_67_tsh delete();
}

function sms_citadel_67_shape_there( brush, model, at, angles, size )
{
    level.sms_citadel_67_shp = spawn( "script_model", at );
    if ( !isdefined( level.sms_citadel_67_shp ) )
    {
        return undefined;
    }
    level.sms_citadel_67_shp.angles = angles;
    if ( size != 1 )
    {
        // Told afterwards, nothing changes.
        level.sms_citadel_67_shp setscale( size );
    }
    if ( isdefined( brush ) )
    {
        level.sms_citadel_67_shp clonebrushmodeltoscriptmodel( brush );
        level.sms_citadel_67_shp solid();
    }
    else
    {
        level.sms_citadel_67_shp setmodel( model );
    }
    return level.sms_citadel_67_shp;
}

// Whether a player is stopped right where the box's sides are, near its edges too: from four sides
// and from above. They are 30 wide and 72 high.
function sms_citadel_67_is_box( mid, half )
{
    for ( level.sms_citadel_67_ibx = 0; level.sms_citadel_67_ibx < 45; level.sms_citadel_67_ibx++ )
    {
        level.sms_citadel_67_ibx_u = ( level.sms_citadel_67_ibx % 3 - 1 ) * 0.85;
        level.sms_citadel_67_ibx_v = ( int( level.sms_citadel_67_ibx / 3 ) % 3 - 1 ) * 0.85;
        level.sms_citadel_67_ibx_side = int( level.sms_citadel_67_ibx / 9 );
        if ( level.sms_citadel_67_ibx_side == 4 )
        {
            level.sms_citadel_67_ibx_at = mid + ( half[ 0 ] * level.sms_citadel_67_ibx_u, half[ 1 ] * level.sms_citadel_67_ibx_v, 0 );
            level.sms_citadel_67_ibx_hit = playerphysicstrace( level.sms_citadel_67_ibx_at + ( 0, 0, half[ 2 ] + 60 ), level.sms_citadel_67_ibx_at );
            if ( abs( level.sms_citadel_67_ibx_hit[ 2 ] - mid[ 2 ] - half[ 2 ] ) > 0.8 )
            {
                return 0;
            }
            continue;
        }
        level.sms_citadel_67_ibx_a = int( level.sms_citadel_67_ibx_side / 2 );
        level.sms_citadel_67_ibx_s = level.sms_citadel_67_ibx_side % 2 == 0 ? 1 : -1;
        level.sms_citadel_67_ibx_far = half[ level.sms_citadel_67_ibx_a ] + 15;
        level.sms_citadel_67_ibx_at = mid + ( level.sms_citadel_67_ibx_a == 0 ? ( 0, half[ 1 ] * level.sms_citadel_67_ibx_u, half[ 2 ] * level.sms_citadel_67_ibx_v - 36 ) : ( half[ 0 ] * level.sms_citadel_67_ibx_u, 0, half[ 2 ] * level.sms_citadel_67_ibx_v - 36 ) );
        level.sms_citadel_67_ibx_out = level.sms_citadel_67_ibx_a == 0 ? ( level.sms_citadel_67_ibx_s, 0, 0 ) : ( 0, level.sms_citadel_67_ibx_s, 0 );
        level.sms_citadel_67_ibx_hit = playerphysicstrace( level.sms_citadel_67_ibx_at + level.sms_citadel_67_ibx_out * ( level.sms_citadel_67_ibx_far + 60 ), level.sms_citadel_67_ibx_at );
        if ( abs( distance( level.sms_citadel_67_ibx_hit, level.sms_citadel_67_ibx_at ) - level.sms_citadel_67_ibx_far ) > 0.8 )
        {
            return 0;
        }
    }
    return 1;
}

// How a box is best filled: with which shape, how that is turned, at what size, and how many of
// them stand along each side. Few things, and what is seen (exact) is met where it is. An invisible
// wall lets shots through where the map has anything for that. clear: there is a prompt in it, so
// rather none that stops shots. goes: it moves; players sink into models that
// do (13 deep, seen in the game), not into copies of walls.
function sms_citadel_67_fit( dims, exact, clear, goes )
{
    level.sms_citadel_67_fit_key = "" + dims[ 0 ] + " " + dims[ 1 ] + " " + dims[ 2 ] + " " + ( exact ? 1 : 0 ) + ( clear ? 1 : 0 ) + ( goes ? 1 : 0 );
    if ( isdefined( level.sms_citadel_67_fits[ level.sms_citadel_67_fit_key ] ) && sms_citadel_67_still_there( level.sms_citadel_67_fits[ level.sms_citadel_67_fit_key ].shape ) )
    {
        return level.sms_citadel_67_fits[ level.sms_citadel_67_fit_key ];
    }
    // The six ways round, and which of its sides comes to lie along each of the box's.
    level.sms_citadel_67_fit_turns = [ ( 0, 0, 0 ), ( 0, 90, 0 ), ( 90, 0, 0 ), ( 90, 90, 0 ), ( 0, 0, 90 ), ( 0, 90, 90 ) ];
    level.sms_citadel_67_fit_sides = [ ( 0, 1, 2 ), ( 1, 0, 2 ), ( 2, 1, 0 ), ( 1, 2, 0 ), ( 0, 2, 1 ), ( 2, 0, 1 ) ];
    // By how much one may be too small: they are 30 wide and step over 18.
    level.sms_citadel_67_fit_less = ( min( dims[ 0 ] * 0.4, exact ? 3 : 8 ), min( dims[ 1 ] * 0.4, exact ? 3 : 8 ), min( dims[ 2 ] * 0.4, 12 ) );
    level.sms_citadel_67_fit = spawnstruct();
    level.sms_citadel_67_fit.many = 0;
    level.sms_citadel_67_fit_best = 100000;
    for ( level.sms_citadel_67_fit_i = 0; level.sms_citadel_67_fit_i < level.sms_citadel_67_shapes.size * 18; level.sms_citadel_67_fit_i++ )
    {
        level.sms_citadel_67_fit_s = level.sms_citadel_67_shapes[ int( level.sms_citadel_67_fit_i / 18 ) ];
        if ( !sms_citadel_67_still_there( level.sms_citadel_67_fit_s ) )
        {
            continue;
        }
        level.sms_citadel_67_fit_t = int( level.sms_citadel_67_fit_i / 3 ) % 6;
        level.sms_citadel_67_fit_o = level.sms_citadel_67_fit_sides[ level.sms_citadel_67_fit_t ];
        level.sms_citadel_67_fit_w = ( level.sms_citadel_67_fit_s.half[ int( level.sms_citadel_67_fit_o[ 0 ] ) ] * 2, level.sms_citadel_67_fit_s.half[ int( level.sms_citadel_67_fit_o[ 1 ] ) ] * 2, level.sms_citadel_67_fit_s.half[ int( level.sms_citadel_67_fit_o[ 2 ] ) ] * 2 );
        // As large as fits one of the sides.
        level.sms_citadel_67_fit_z = dims[ level.sms_citadel_67_fit_i % 3 ] / level.sms_citadel_67_fit_w[ level.sms_citadel_67_fit_i % 3 ];
        if ( level.sms_citadel_67_fit_z < 0.11 || level.sms_citadel_67_fit_z > 9 )
        {
            continue;
        }
        level.sms_citadel_67_fit_w = level.sms_citadel_67_fit_w * level.sms_citadel_67_fit_z;
        if ( level.sms_citadel_67_fit_w[ 0 ] > dims[ 0 ] + 1 || level.sms_citadel_67_fit_w[ 1 ] > dims[ 1 ] + 1 || level.sms_citadel_67_fit_w[ 2 ] > dims[ 2 ] + 1 )
        {
            continue;
        }
        level.sms_citadel_67_fit_n = ( sms_citadel_67_many( dims[ 0 ], level.sms_citadel_67_fit_w[ 0 ], level.sms_citadel_67_fit_less[ 0 ], 8 ), sms_citadel_67_many( dims[ 1 ], level.sms_citadel_67_fit_w[ 1 ], level.sms_citadel_67_fit_less[ 1 ], 8 ), sms_citadel_67_many( dims[ 2 ], level.sms_citadel_67_fit_w[ 2 ], level.sms_citadel_67_fit_less[ 2 ], 14 ) );
        level.sms_citadel_67_fit_all = level.sms_citadel_67_fit_n[ 0 ] * level.sms_citadel_67_fit_n[ 1 ] * level.sms_citadel_67_fit_n[ 2 ];
        if ( level.sms_citadel_67_fit_all > 80 )
        {
            continue;
        }
        level.sms_citadel_67_fit_off = ( level.sms_citadel_67_fit_n[ 0 ] == 1 ? dims[ 0 ] - level.sms_citadel_67_fit_w[ 0 ] : 0 ) + ( level.sms_citadel_67_fit_n[ 1 ] == 1 ? dims[ 1 ] - level.sms_citadel_67_fit_w[ 1 ] : 0 );
        level.sms_citadel_67_fit_cost = level.sms_citadel_67_fit_all * 20 + abs( level.sms_citadel_67_fit_off ) * ( exact ? 5 : 1 ) + ( level.sms_citadel_67_fit_n[ 2 ] == 1 ? abs( dims[ 2 ] - level.sms_citadel_67_fit_w[ 2 ] ) : 0 ) + ( level.sms_citadel_67_fit_s.shots ? ( exact ? ( clear ? 60 : 0 ) : 200 ) : 0 ) + ( isdefined( level.sms_citadel_67_fit_s.brush ) ? 0 : ( goes ? 400 : 0 ) + ( level.sms_citadel_67_fit_s.half[ 0 ] == 16 ? 0 : 1000 ) );
        if ( level.sms_citadel_67_fit_cost < level.sms_citadel_67_fit_best )
        {
            level.sms_citadel_67_fit_best = level.sms_citadel_67_fit_cost;
            level.sms_citadel_67_fit.shape = level.sms_citadel_67_fit_s;
            level.sms_citadel_67_fit.turn = level.sms_citadel_67_fit_turns[ level.sms_citadel_67_fit_t ];
            level.sms_citadel_67_fit.grown = level.sms_citadel_67_fit_z;
            level.sms_citadel_67_fit.wide = level.sms_citadel_67_fit_w;
            level.sms_citadel_67_fit.n = level.sms_citadel_67_fit_n;
            level.sms_citadel_67_fit.many = level.sms_citadel_67_fit_all;
        }
    }
    level.sms_citadel_67_fits[ level.sms_citadel_67_fit_key ] = level.sms_citadel_67_fit;
    return level.sms_citadel_67_fit;
}

// The game may have taken away the wall that is copied.
function sms_citadel_67_still_there( shape )
{
    return isdefined( shape ) && ( isdefined( shape.brush ) || shape.model != "" );
}

// How many of a width it takes along a side. Between two of them some may be left open: who walks
// along them, 30 wide and 72 high, comes half a unit into 8.
function sms_citadel_67_many( size, wide, less, open )
{
    return wide >= size - less ? 1 : int( ( size - wide ) / ( wide + open ) + 0.99 ) + 1;
}

// The middle of number i of n along a side, from edge to edge.
function sms_citadel_67_along( size, half, n, i )
{
    if ( n <= 1 || half * 2 >= size )
    {
        return 0;
    }
    return 0 - size / 2 + half + i * ( size - half * 2 ) / ( n - 1 );
}

// Closes a box for players: p.mid, p.angles, p.dims. Its top is where the box's is, they stand on it.
function sms_citadel_67_fill( p )
{
    p.copies = [];
    if ( !isdefined( level.sms_citadel_67_to_all ) )
    {
        level.sms_citadel_67_to_all = 0;
    }
    // None of the shapes is as thin as a wire.
    level.sms_citadel_67_fil_d = ( max( p.dims[ 0 ], 4.5 ), max( p.dims[ 1 ], 4.5 ), max( p.dims[ 2 ], 4.5 ) );
    level.sms_citadel_67_fil = istrue( level.sms_citadel_67_shaped_up ) ? sms_citadel_67_fit( level.sms_citadel_67_fil_d, p.kind != "wall", isdefined( p.use ) && p.use == "asks", isdefined( p.use ) && p.use == "goes" ) : undefined;
    p.many = isdefined( level.sms_citadel_67_fil ) ? level.sms_citadel_67_fil.many : 0;
    // With many more things than that a match ends with an error, and zombies need some.
    if ( p.many == 0 || getentarray().size + p.many > ( isdefined( p.use ) && p.use == "goes" ? 900 : 850 ) )
    {
        sms_citadel_67_hold( p );
        return;
    }
    level.sms_citadel_67_fil_turn = combineangles( p.angles, level.sms_citadel_67_fil.turn );
    level.sms_citadel_67_fil_off = rotatevector( level.sms_citadel_67_fil.shape.off * level.sms_citadel_67_fil.grown, level.sms_citadel_67_fil_turn );
    for ( level.sms_citadel_67_fil_k = 0; level.sms_citadel_67_fil_k < level.sms_citadel_67_fil.many; level.sms_citadel_67_fil_k++ )
    {
        level.sms_citadel_67_fil_n = level.sms_citadel_67_fil.n;
        level.sms_citadel_67_fil_w = level.sms_citadel_67_fil.wide;
        level.sms_citadel_67_fil_c = ( sms_citadel_67_along( level.sms_citadel_67_fil_d[ 0 ], level.sms_citadel_67_fil_w[ 0 ] / 2, level.sms_citadel_67_fil_n[ 0 ], level.sms_citadel_67_fil_k % level.sms_citadel_67_fil_n[ 0 ] ), sms_citadel_67_along( level.sms_citadel_67_fil_d[ 1 ], level.sms_citadel_67_fil_w[ 1 ] / 2, level.sms_citadel_67_fil_n[ 1 ], int( level.sms_citadel_67_fil_k / level.sms_citadel_67_fil_n[ 0 ] ) % level.sms_citadel_67_fil_n[ 1 ] ), level.sms_citadel_67_fil_n[ 2 ] == 1 ? ( level.sms_citadel_67_fil_d[ 2 ] - level.sms_citadel_67_fil_w[ 2 ] ) / 2 : sms_citadel_67_along( level.sms_citadel_67_fil_d[ 2 ], level.sms_citadel_67_fil_w[ 2 ] / 2, level.sms_citadel_67_fil_n[ 2 ], int( level.sms_citadel_67_fil_k / ( level.sms_citadel_67_fil_n[ 0 ] * level.sms_citadel_67_fil_n[ 1 ] ) ) ) );
        level.sms_citadel_67_fil_e = sms_citadel_67_shape_there( level.sms_citadel_67_fil.shape.brush, level.sms_citadel_67_fil.shape.model, p.mid + rotatevector( level.sms_citadel_67_fil_c, p.angles ) - level.sms_citadel_67_fil_off, level.sms_citadel_67_fil_turn, level.sms_citadel_67_fil.grown );
        if ( !isdefined( level.sms_citadel_67_fil_e ) )
        {
            sms_citadel_67_unfill( p );
            sms_citadel_67_hold( p );
            return;
        }
        p.copies[ p.copies.size ] = level.sms_citadel_67_fil_e;
        level.sms_citadel_67_to_all++;
    }
    level.sms_citadel_67_filled = level.sms_citadel_67_filled ?? [];
    level.sms_citadel_67_filled[ level.sms_citadel_67_filled.size ] = p;
}

function sms_citadel_67_unfill( p )
{
    for ( level.sms_citadel_67_unf = 0; isdefined( p.copies ) && level.sms_citadel_67_unf < p.copies.size; level.sms_citadel_67_unf++ )
    {
        if ( isdefined( p.copies[ level.sms_citadel_67_unf ] ) )
        {
            p.copies[ level.sms_citadel_67_unf ] delete();
        }
        level.sms_citadel_67_to_all--;
    }
    if ( isdefined( p.copies ) && p.copies.size > 0 )
    {
        level.sms_citadel_67_filled = sms_citadel_67_without( level.sms_citadel_67_filled, p );
    }
    p.copies = [];
}

// How far the nearest player is from it.
function sms_citadel_67_away( p )
{
    level.sms_citadel_67_aw = 100000;
    for ( level.sms_citadel_67_aw_i = 0; level.sms_citadel_67_aw_i < level.players.size; level.sms_citadel_67_aw_i++ )
    {
        if ( isdefined( level.players[ level.sms_citadel_67_aw_i ] ) )
        {
            level.sms_citadel_67_aw = min( level.sms_citadel_67_aw, distance( level.players[ level.sms_citadel_67_aw_i ].origin, p.mid ) );
        }
    }
    return level.sms_citadel_67_aw - length( p.dims ) / 2;
}

// More bodies than there is room for: those that somebody comes near to are made of walls, for
// those that are far from everybody.
function sms_citadel_67_swap_loop()
{
    level endon( #"game_ended" );
    while ( 1 )
    {
        wait 0.3;
        level.sms_citadel_67_swp_p = undefined;
        level.sms_citadel_67_swp_near = 900;
        for ( level.sms_citadel_67_swp = 0; level.sms_citadel_67_swp < level.sms_citadel_67_shut.size; level.sms_citadel_67_swp++ )
        {
            level.sms_citadel_67_swp_d = sms_citadel_67_away( level.sms_citadel_67_shut[ level.sms_citadel_67_swp ] );
            if ( level.sms_citadel_67_shut[ level.sms_citadel_67_swp ].many > 0 && level.sms_citadel_67_swp_d < level.sms_citadel_67_swp_near && ( level.sms_citadel_67_shut[ level.sms_citadel_67_swp ].use ?? "" ) != "goes" )
            {
                level.sms_citadel_67_swp_near = level.sms_citadel_67_swp_d;
                level.sms_citadel_67_swp_p = level.sms_citadel_67_shut[ level.sms_citadel_67_swp ];
            }
        }
        while ( isdefined( level.sms_citadel_67_swp_p ) && getentarray().size + level.sms_citadel_67_swp_p.many > 850 )
        {
            level.sms_citadel_67_swp_o = undefined;
            level.sms_citadel_67_swp_far = level.sms_citadel_67_swp_near + 400;
            for ( level.sms_citadel_67_swp = 0; isdefined( level.sms_citadel_67_filled ) && level.sms_citadel_67_swp < level.sms_citadel_67_filled.size; level.sms_citadel_67_swp++ )
            {
                level.sms_citadel_67_swp_d = isdefined( level.sms_citadel_67_filled[ level.sms_citadel_67_swp ].use ) ? 0 : sms_citadel_67_away( level.sms_citadel_67_filled[ level.sms_citadel_67_swp ] );
                if ( level.sms_citadel_67_swp_d > level.sms_citadel_67_swp_far )
                {
                    level.sms_citadel_67_swp_far = level.sms_citadel_67_swp_d;
                    level.sms_citadel_67_swp_o = level.sms_citadel_67_filled[ level.sms_citadel_67_swp ];
                }
            }
            if ( !isdefined( level.sms_citadel_67_swp_o ) )
            {
                level.sms_citadel_67_swp_p = undefined;
                break;
            }
            sms_citadel_67_unfill( level.sms_citadel_67_swp_o );
            sms_citadel_67_hold( level.sms_citadel_67_swp_o );
            // What was taken away is only gone then.
            waitframe();
        }
        if ( isdefined( level.sms_citadel_67_swp_p ) && sms_citadel_67_is_held( level.sms_citadel_67_swp_p ) )
        {
            level.sms_citadel_67_shut = sms_citadel_67_without( level.sms_citadel_67_shut, level.sms_citadel_67_swp_p );
            sms_citadel_67_fill( level.sms_citadel_67_swp_p );
        }
    }
}

// It may have been bought or taken away meanwhile.
function sms_citadel_67_is_held( p )
{
    for ( level.sms_citadel_67_ih = 0; level.sms_citadel_67_ih < level.sms_citadel_67_shut.size; level.sms_citadel_67_ih++ )
    {
        if ( level.sms_citadel_67_shut[ level.sms_citadel_67_ih ] == p )
        {
            return 1;
        }
    }
    return 0;
}

// Where no more things fit into the match a script keeps players out: it puts them back to the side
// they came from.
function sms_citadel_67_hold( p )
{
    p.out = [];
    p.out[ 0 ] = rotatevector( ( 1, 0, 0 ), p.angles );
    p.out[ 1 ] = rotatevector( ( 0, 1, 0 ), p.angles );
    p.out[ 2 ] = rotatevector( ( 0, 0, 1 ), p.angles );
    // A player is 30 wide and 72 high.
    p.reach = ( p.dims[ 0 ] / 2 + 15, p.dims[ 1 ] / 2 + 15, p.dims[ 2 ] / 2 + 36 );
    p.far = 2 * ( p.reach[ 0 ] * p.reach[ 0 ] + p.reach[ 1 ] * p.reach[ 1 ] + p.reach[ 2 ] * p.reach[ 2 ] ) + 20000;
    if ( !isdefined( level.sms_citadel_67_shut ) )
    {
        level.sms_citadel_67_shut = [];
        level.sms_citadel_67_held_most = 0;
        level thread sms_citadel_67_hold_loop();
        level thread sms_citadel_67_swap_loop();
    }
    level.sms_citadel_67_shut[ level.sms_citadel_67_shut.size ] = p;
    if ( level.sms_citadel_67_shut.size > level.sms_citadel_67_held_most )
    {
        level.sms_citadel_67_held_most = level.sms_citadel_67_shut.size;
        sms_citadel_67_note( "held", level.sms_citadel_67_held_most );
    }
}

function sms_citadel_67_hold_loop()
{
    level endon( #"game_ended" );
    while ( 1 )
    {
        waitframe();
        for ( level.sms_citadel_67_ho_i = 0; level.sms_citadel_67_shut.size > 0 && level.sms_citadel_67_ho_i < level.players.size; level.sms_citadel_67_ho_i++ )
        {
            level.sms_citadel_67_ho_pl = level.players[ level.sms_citadel_67_ho_i ];
            if ( !isdefined( level.sms_citadel_67_ho_pl ) || !isalive( level.sms_citadel_67_ho_pl ) )
            {
                continue;
            }
            // Where they stood a moment ago tells the side. Whoever was brought here has none: nobody
            // gets that far on foot in a frame.
            level.sms_citadel_67_ho_was = level.sms_citadel_67_ho_pl.sms_citadel_67_stood;
            if ( !isdefined( level.sms_citadel_67_ho_was ) || distancesquared( level.sms_citadel_67_ho_was, level.sms_citadel_67_ho_pl.origin ) > 6400 )
            {
                level.sms_citadel_67_ho_was = level.sms_citadel_67_ho_pl.origin;
            }
            for ( level.sms_citadel_67_ho_k = 0; level.sms_citadel_67_ho_k < level.sms_citadel_67_shut.size; level.sms_citadel_67_ho_k++ )
            {
                if ( distancesquared( level.sms_citadel_67_ho_pl.origin, level.sms_citadel_67_shut[ level.sms_citadel_67_ho_k ].mid ) < level.sms_citadel_67_shut[ level.sms_citadel_67_ho_k ].far )
                {
                    sms_citadel_67_hold_one( level.sms_citadel_67_ho_pl, level.sms_citadel_67_shut[ level.sms_citadel_67_ho_k ], level.sms_citadel_67_ho_was );
                }
            }
            level.sms_citadel_67_ho_pl.sms_citadel_67_stood = level.sms_citadel_67_ho_pl.origin;
        }
    }
}

function sms_citadel_67_hold_one( player, p, was )
{
    level.sms_citadel_67_ho_n = sms_citadel_67_seen_from( p, player.origin );
    level.sms_citadel_67_ho_o = sms_citadel_67_seen_from( p, was );
    if ( abs( level.sms_citadel_67_ho_n[ 1 ] ) >= p.reach[ 1 ] || abs( level.sms_citadel_67_ho_n[ 2 ] ) >= p.reach[ 2 ] )
    {
        return;
    }
    // Past it already, or not there yet: fine, unless they went through since the last look.
    if ( abs( level.sms_citadel_67_ho_n[ 0 ] ) >= p.reach[ 0 ] && ( level.sms_citadel_67_ho_n[ 0 ] * level.sms_citadel_67_ho_o[ 0 ] >= 0 || abs( level.sms_citadel_67_ho_o[ 1 ] ) >= p.reach[ 1 ] || abs( level.sms_citadel_67_ho_o[ 2 ] ) >= p.reach[ 2 ] ) )
    {
        return;
    }
    level.sms_citadel_67_ho_a = 0;
    if ( abs( level.sms_citadel_67_ho_o[ 0 ] ) < p.reach[ 0 ] - 1 )
    {
        if ( abs( level.sms_citadel_67_ho_o[ 1 ] ) >= p.reach[ 1 ] - 1 )
        {
            level.sms_citadel_67_ho_a = 1;
        }
        else if ( abs( level.sms_citadel_67_ho_o[ 2 ] ) >= p.reach[ 2 ] - 1 && level.sms_citadel_67_ho_o[ 2 ] < 0 )
        {
            level.sms_citadel_67_ho_a = 2;
        }
        else if ( p.reach[ 1 ] - abs( level.sms_citadel_67_ho_n[ 1 ] ) < p.reach[ 0 ] - abs( level.sms_citadel_67_ho_n[ 0 ] ) )
        {
            // It closed on them, or they came down on it (held up there they could neither walk nor
            // jump): out the short way.
            level.sms_citadel_67_ho_a = 1;
        }
    }
    level.sms_citadel_67_ho_s = level.sms_citadel_67_ho_o[ level.sms_citadel_67_ho_a ] < 0 ? -1 : 1;
    level.sms_citadel_67_ho_out = p.out[ level.sms_citadel_67_ho_a ];
    level.sms_citadel_67_ho_v = player getvelocity();
    level.sms_citadel_67_ho_in = sms_citadel_67_dot( level.sms_citadel_67_ho_v, level.sms_citadel_67_ho_out ) * level.sms_citadel_67_ho_s;
    player setorigin( player.origin + level.sms_citadel_67_ho_out * ( level.sms_citadel_67_ho_s * ( p.reach[ level.sms_citadel_67_ho_a ] + 0.1 ) - level.sms_citadel_67_ho_n[ level.sms_citadel_67_ho_a ] ) );
    if ( level.sms_citadel_67_ho_in < 0 )
    {
        // Only what goes into it is taken off: along it they walk on.
        player setvelocity( level.sms_citadel_67_ho_v - level.sms_citadel_67_ho_out * ( level.sms_citadel_67_ho_in * level.sms_citadel_67_ho_s ) );
    }
}

// A player's middle as the box has it: before or behind, beside, above.
function sms_citadel_67_seen_from( p, at )
{
    level.sms_citadel_67_sf = at + ( 0, 0, 36 ) - p.mid;
    return ( sms_citadel_67_dot( level.sms_citadel_67_sf, p.out[ 0 ] ), sms_citadel_67_dot( level.sms_citadel_67_sf, p.out[ 1 ] ), sms_citadel_67_dot( level.sms_citadel_67_sf, p.out[ 2 ] ) );
}

function sms_citadel_67_dot( a, b )
{
    return a[ 0 ] * b[ 0 ] + a[ 1 ] * b[ 1 ] + a[ 2 ] * b[ 2 ];
}

// ---------------------------------------------------------------- death barriers and ways through

// A body for what players would walk through. Zombies walk round it (around) unless something else
// sees to that. use: "asks" for one with a prompt in it, "goes" for one that moves.
function sms_citadel_67_body( mid, angles, size, own, around, use )
{
    if ( around )
    {
        sms_citadel_67_around( mid, size / 2, angles );
    }
    if ( own )
    {
        return undefined;
    }
    level.sms_citadel_67_by = spawnstruct();
    level.sms_citadel_67_by.kind = "prop";
    level.sms_citadel_67_by.mid = mid;
    level.sms_citadel_67_by.angles = angles;
    level.sms_citadel_67_by.dims = size;
    level.sms_citadel_67_by.use = use;
    sms_citadel_67_fill( level.sms_citadel_67_by );
    return level.sms_citadel_67_by;
}

// The body of a model that is there by now; was: how high a player came to stand before; more: how
// much larger than the model it is.
function sms_citadel_67_bodies( at, angles, shape, was, half, more )
{
    level.sms_citadel_67_pr_own = abs( sms_citadel_67_probe( at, angles, shape ) - was ) > 1;
    for ( level.sms_citadel_67_pr_k = 0; level.sms_citadel_67_pr_k < shape.size; level.sms_citadel_67_pr_k += 2 )
    {
        sms_citadel_67_body( at + rotatevector( shape[ level.sms_citadel_67_pr_k ], angles ), angles, shape[ level.sms_citadel_67_pr_k + 1 ] + ( isdefined( more ) ? more : ( 0, 0, 0 ) ), level.sms_citadel_67_pr_own, half[ 0 ] > 0, isdefined( more ) ? "asks" : undefined );
    }
}

// How high a player comes to stand who is let down on each of the boxes, all added up. A model
// with a body of its own changes it; most have none, and players walk through them.
function sms_citadel_67_probe( at, angles, shape )
{
    level.sms_citadel_67_pb_sum = 0;
    for ( level.sms_citadel_67_pb = 0; level.sms_citadel_67_pb < shape.size; level.sms_citadel_67_pb += 2 )
    {
        level.sms_citadel_67_pb_mid = at + rotatevector( shape[ level.sms_citadel_67_pb ], angles );
        level.sms_citadel_67_pb_sum += playerphysicstrace( level.sms_citadel_67_pb_mid + ( 0, 0, length( shape[ level.sms_citadel_67_pb + 1 ] ) / 2 + 4 ), level.sms_citadel_67_pb_mid )[ 2 ];
    }
    return level.sms_citadel_67_pb_sum;
}

// The Mystery Box's: 9 more to the front and the back. Any closer than 47 its prompt is out of
// sight for who looks straight ahead.
function sms_citadel_67_box_body( origin, yaw )
{
    return sms_citadel_67_body( origin + ( 0, 0, 22 ), ( 0, yaw, 0 ), ( 64, 116, 54 ), 0, 0, "asks" );
}

// ---------------------------------------------------------------- props and copied walls

// A match only shows so many things, wherever on the map they are, and ends with an error at some
// more (both looked at in the game). So there is an end to props before that, and room is kept for
// zombies, drops and what the parts still put up.
function sms_citadel_67_room_for_one()
{
    if ( !isdefined( level.sms_citadel_67_room ) )
    {
        level.sms_citadel_67_room = 775 - getentarray().size;
        level.sms_citadel_67_too_many = 0;
        level.sms_citadel_67_room_to = isdefined( level.sms_citadel_67_to_all ) ? level.sms_citadel_67_to_all : 0;
    }
    // What was put up since for standing on takes room too.
    if ( isdefined( level.sms_citadel_67_to_all ) && level.sms_citadel_67_to_all > level.sms_citadel_67_room_to )
    {
        level.sms_citadel_67_room = level.sms_citadel_67_room - level.sms_citadel_67_to_all + level.sms_citadel_67_room_to;
        level.sms_citadel_67_room_to = level.sms_citadel_67_to_all;
    }
    if ( level.sms_citadel_67_room <= 0 )
    {
        level.sms_citadel_67_too_many++;
        sms_citadel_67_note( "left_out", level.sms_citadel_67_too_many );
        return 0;
    }
    level.sms_citadel_67_room--;
    return 1;
}

// flags: 1 not solid, 2 down to the ground, 4 it gets a body. Zombies walk around what is solid.
function sms_citadel_67_prop( model, origin, angles, flags, middle, half )
{
    if ( !sms_citadel_67_room_for_one() )
    {
        return;
    }
    level.sms_citadel_67_pr_at = sms_citadel_67_ground( origin, flags );
    level.sms_citadel_67_pr_e = spawn( "script_model", level.sms_citadel_67_pr_at );
    if ( !isdefined( level.sms_citadel_67_pr_e ) )
    {
        sms_citadel_67_fail( model );
        return;
    }
    level.sms_citadel_67_pr_e.angles = angles;
    level.sms_citadel_67_pr_s = flags >= 4 ? level.sms_citadel_67_shape[ sms_citadel_67_shaped( model ) ] : undefined;
    level.sms_citadel_67_pr_was = isdefined( level.sms_citadel_67_pr_s ) ? sms_citadel_67_probe( level.sms_citadel_67_pr_at, angles, level.sms_citadel_67_pr_s ) : 0;
    level.sms_citadel_67_pr_e setmodel( model );
    if ( flags % 2 == 1 )
    {
        level.sms_citadel_67_pr_e notsolid();
    }
    else if ( isdefined( level.sms_citadel_67_pr_s ) )
    {
        sms_citadel_67_bodies( level.sms_citadel_67_pr_at, angles, level.sms_citadel_67_pr_s, level.sms_citadel_67_pr_was, half );
    }
    else if ( half[ 0 ] > 0 )
    {
        sms_citadel_67_around( level.sms_citadel_67_pr_at + rotatevector( middle, angles ), half, angles );
    }
    level.sms_citadel_67_made++;
}

// What the body of such a prop goes by.
function sms_citadel_67_shaped( model )
{
    return model;
}

// What props have in common: the model, its box's middle and half its size. One that is larger or
// smaller than its model: so many times, and what its body goes by.
function sms_citadel_67_kind( model, middle, half, times, shape )
{
    level.sms_citadel_67_ki = spawnstruct();
    level.sms_citadel_67_ki.model = model;
    level.sms_citadel_67_ki.middle = middle;
    level.sms_citadel_67_ki.half = half;
    level.sms_citadel_67_ki.times = times;
    level.sms_citadel_67_ki.shape = shape;
    level.sms_citadel_67_kinds[ level.sms_citadel_67_kinds.size ] = level.sms_citadel_67_ki;
}

// Several props, each: which kind, how (sms_citadel_67_prop; 8 zombies walk around it), where, and how it is
// turned if it is, in hundredths.
function sms_citadel_67_rows( text )
{
    level.sms_citadel_67_rw = strtok( text, ";" );
    for ( level.sms_citadel_67_rw_i = 0; level.sms_citadel_67_rw_i < level.sms_citadel_67_rw.size; level.sms_citadel_67_rw_i++ )
    {
        level.sms_citadel_67_rw_p = strtok( level.sms_citadel_67_rw[ level.sms_citadel_67_rw_i ], "," );
        level.sms_citadel_67_rw_k = level.sms_citadel_67_kinds[ int( level.sms_citadel_67_rw_p[ 0 ] ) ];
        level.sms_citadel_67_rw_how = int( level.sms_citadel_67_rw_p[ 1 ] );
        level.sms_citadel_67_rw_at = ( int( level.sms_citadel_67_rw_p[ 2 ] ) / 100.0, int( level.sms_citadel_67_rw_p[ 3 ] ) / 100.0, int( level.sms_citadel_67_rw_p[ 4 ] ) / 100.0 );
        level.sms_citadel_67_rw_turn = ( 0, 0, 0 );
        if ( level.sms_citadel_67_rw_p.size > 5 )
        {
            level.sms_citadel_67_rw_turn = ( int( level.sms_citadel_67_rw_p[ 5 ] ) / 100.0, int( level.sms_citadel_67_rw_p[ 6 ] ) / 100.0, int( level.sms_citadel_67_rw_p[ 7 ] ) / 100.0 );
        }
        level.sms_citadel_67_rw_half = level.sms_citadel_67_rw_how >= 8 ? level.sms_citadel_67_rw_k.half : ( 0, 0, 0 );
        sms_citadel_67_prop( level.sms_citadel_67_rw_k.model, level.sms_citadel_67_rw_at, level.sms_citadel_67_rw_turn, level.sms_citadel_67_rw_how % 8, level.sms_citadel_67_rw_k.middle, level.sms_citadel_67_rw_half );
        level.sms_citadel_67_rw_n = isdefined( level.sms_citadel_67_rw_n ) ? level.sms_citadel_67_rw_n + 1 : 1;
        if ( level.sms_citadel_67_rw_n % 20 == 0 )
        {
            waitframe();
        }
    }
}

// Where a prop comes to stand.
function sms_citadel_67_ground( origin, flags )
{
    if ( flags % 4 >= 2 )
    {
        level.sms_citadel_67_pr_hit = physicstrace( origin + ( 0, 0, 64 ), origin - ( 0, 0, 4096 ) );
        // What stops it above the ground may be the body of another prop, or it began inside of one.
        for ( level.sms_citadel_67_pr_b = 0; isdefined( level.sms_citadel_67_pr_hit ) && level.sms_citadel_67_pr_hit[ 2 ] > origin[ 2 ] + 4 && isdefined( level.sms_citadel_67_filled ) && level.sms_citadel_67_pr_b < level.sms_citadel_67_filled.size; level.sms_citadel_67_pr_b++ )
        {
            level.sms_citadel_67_pr_f = level.sms_citadel_67_filled[ level.sms_citadel_67_pr_b ];
            level.sms_citadel_67_pr_d = level.sms_citadel_67_pr_hit - level.sms_citadel_67_pr_f.mid;
            if ( abs( sms_citadel_67_dot( level.sms_citadel_67_pr_d, rotatevector( ( 1, 0, 0 ), level.sms_citadel_67_pr_f.angles ) ) ) < level.sms_citadel_67_pr_f.dims[ 0 ] / 2 + 3 && abs( sms_citadel_67_dot( level.sms_citadel_67_pr_d, rotatevector( ( 0, 1, 0 ), level.sms_citadel_67_pr_f.angles ) ) ) < level.sms_citadel_67_pr_f.dims[ 1 ] / 2 + 3 && abs( sms_citadel_67_dot( level.sms_citadel_67_pr_d, rotatevector( ( 0, 0, 1 ), level.sms_citadel_67_pr_f.angles ) ) ) < level.sms_citadel_67_pr_f.dims[ 2 ] / 2 + 3 )
            {
                return origin;
            }
        }
        if ( isdefined( level.sms_citadel_67_pr_hit ) && distancesquared( level.sms_citadel_67_pr_hit, origin - ( 0, 0, 4096 ) ) > 1 )
        {
            return level.sms_citadel_67_pr_hit;
        }
    }
    return origin;
}

// A copy of the map's own invisible wall nearest to a place.
function sms_citadel_67_wall( from, origin, angles )
{
    if ( !sms_citadel_67_room_for_one() )
    {
        return;
    }
    if ( !isdefined( level.sms_citadel_67_wa_all ) )
    {
        level.sms_citadel_67_wa_all = getentarray( "script_brushmodel", "classname" );
    }
    level.sms_citadel_67_wa_brush = undefined;
    level.sms_citadel_67_wa_best = 256;
    for ( level.sms_citadel_67_wa = 0; level.sms_citadel_67_wa < level.sms_citadel_67_wa_all.size; level.sms_citadel_67_wa++ )
    {
        if ( isdefined( level.sms_citadel_67_wa_all[ level.sms_citadel_67_wa ] ) && distancesquared( level.sms_citadel_67_wa_all[ level.sms_citadel_67_wa ].origin, from ) <= level.sms_citadel_67_wa_best )
        {
            level.sms_citadel_67_wa_best = distancesquared( level.sms_citadel_67_wa_all[ level.sms_citadel_67_wa ].origin, from );
            level.sms_citadel_67_wa_brush = level.sms_citadel_67_wa_all[ level.sms_citadel_67_wa ];
        }
    }
    level.sms_citadel_67_wa_e = isdefined( level.sms_citadel_67_wa_brush ) ? spawn( "script_model", origin ) : undefined;
    if ( !isdefined( level.sms_citadel_67_wa_e ) )
    {
        sms_citadel_67_fail( "a copied wall" );
        return;
    }
    level.sms_citadel_67_wa_e.angles = angles;
    level.sms_citadel_67_wa_e clonebrushmodeltoscriptmodel( level.sms_citadel_67_wa_brush );
    level.sms_citadel_67_wa_e solid();
    level.sms_citadel_67_wa_e disconnectpaths();
    level.sms_citadel_67_made++;
}

// ---------------------------------------------------------------- the Mystery Box

function sms_citadel_67_boxes()
{
    level endon( #"game_ended" );
    // There is none on this map that would be waited for: only what the game says comes out how often.
    for ( level.sms_citadel_67_bx_wait = 0; level.sms_citadel_67_bx_wait < 100 && ( !isdefined( level.var_1bbb5557537e2c0c ) || !isdefined( level.var_e0e84452fe117b5f ) || !isdefined( level.var_8da4a65dbf286b46 ) ); level.sms_citadel_67_bx_wait++ )
    {
        wait 0.1;
    }
    sms_citadel_67_box_odds();
    if ( !isdefined( level.var_1bbb5557537e2c0c ) || !isdefined( level.var_e0e84452fe117b5f ) )
    {
        sms_citadel_67_fail( "the game's Mystery Box did not start" );
        return;
    }
    level.sms_citadel_67_bx_own = [];
    level.sms_citadel_67_bx_map = level.var_1bbb5557537e2c0c;
    for ( level.sms_citadel_67_bx = 0; level.sms_citadel_67_bx < level.sms_citadel_67_box_at.size; level.sms_citadel_67_bx++ )
    {
        sms_citadel_67_make_box( level.sms_citadel_67_box_at[ level.sms_citadel_67_bx ] );
    }
    sms_citadel_67_note( "made", level.sms_citadel_67_made );
    for ( level.sms_citadel_67_bx = 0; level.sms_citadel_67_bx < level.sms_citadel_67_bx_own.size; level.sms_citadel_67_bx++ )
    {
        level.sms_citadel_67_bx_own[ level.sms_citadel_67_bx ].sms_citadel_67_own = 1;
        level.sms_citadel_67_bx_own[ level.sms_citadel_67_bx ].var_93e4a0a8514ca47e = "sms_citadel_67_box";
    }
    sms_citadel_67_only_our_boxes();
    sms_citadel_67_open_a_box();
    sms_citadel_67_box_bodies();
    level.sms_citadel_67_bx_shut = 0;
    while ( 1 )
    {
        wait 2;
        sms_citadel_67_only_our_boxes();
        sms_citadel_67_box_bodies();
        // None is open for a moment while it moves. For longer: something else shut it.
        level.sms_citadel_67_bx_shut = sms_citadel_67_box_is_open( level.sms_citadel_67_bx_own ) ? 0 : level.sms_citadel_67_bx_shut + 1;
        if ( level.sms_citadel_67_bx_shut >= 5 )
        {
            level.sms_citadel_67_bx_shut = 0;
            sms_citadel_67_open_a_box();
        }
    }
}

// One of several is open, and it moves; a single one stays. The game may have opened one of the
// map's own that stay.
function sms_citadel_67_open_a_box()
{
    if ( level.sms_citadel_67_bx_own.size > 0 && !sms_citadel_67_box_is_open( level.sms_citadel_67_bx_own ) )
    {
        level.sms_citadel_67_bx_open = level.sms_citadel_67_bx_own[ randomint( level.sms_citadel_67_bx_own.size ) ];
        level.sms_citadel_67_bx_open.var_f14b2b4820b635e7 = 1;
        level.sms_citadel_67_bx_open thread namespace_705d991e4db4f3c6::function_d032ba44d110e870( 1, 0 );
    }
}

function sms_citadel_67_box_is_open( list )
{
    for ( level.sms_citadel_67_bo = 0; level.sms_citadel_67_bo < list.size; level.sms_citadel_67_bo++ )
    {
        if ( isdefined( list[ level.sms_citadel_67_bo ] ) && istrue( list[ level.sms_citadel_67_bo ].var_f14b2b4820b635e7 ) )
        {
            return 1;
        }
    }
    return 0;
}

// How likely each kind of thing is. Without that every go would give one of the three that are no guns.
function sms_citadel_67_box_odds()
{
    if ( isdefined( level.var_8da4a65dbf286b46 ) )
    {
        return;
    }
    level.sms_citadel_67_od_of = level namespace_705d991e4db4f3c6::function_f4142ab06209d880();
    level.sms_citadel_67_od = isdefined( level.var_6a45d9ce4d5f5e82 ) ? level.var_6a45d9ce4d5f5e82 : isdefined( level.sms_citadel_67_od_of ) ? level.sms_citadel_67_od_of.var_56dfb8e8df924697 : undefined;
    if ( isdefined( level.sms_citadel_67_od ) )
    {
        level.var_8da4a65dbf286b46 = function_6071eb16b74b2e99( level.sms_citadel_67_od );
    }
    if ( !isdefined( level.var_8da4a65dbf286b46 ) )
    {
        sms_citadel_67_fail( "what comes out of the Mystery Box" );
        return;
    }
    // Which rarities come out: each has a share of what they are together.
    level.sms_citadel_67_od_sum = 0;
    level.sms_citadel_67_od_n = 0;
    if ( !isdefined( level.var_3d89727cba6243b2 ) )
    {
        level.var_3d89727cba6243b2 = [];
    }
    foreach ( kind in level.var_8da4a65dbf286b46.var_239c1da44e409f )
    {
        level.sms_citadel_67_od_sum = level.sms_citadel_67_od_sum + kind.var_3e117ae0128f626;
        level.var_3d89727cba6243b2[ kind.var_8e192748e01eca2e ] = level.sms_citadel_67_od_sum;
        level.sms_citadel_67_od_n++;
    }
    sms_citadel_67_note( "box_odds", level.sms_citadel_67_od_n );
}

// The game's lists hold our boxes and no others, and the others are shut.
function sms_citadel_67_only_our_boxes()
{
    for ( level.sms_citadel_67_ob = 0; level.sms_citadel_67_ob < level.sms_citadel_67_bx_map.size; level.sms_citadel_67_ob++ )
    {
        level.sms_citadel_67_ob_one = level.sms_citadel_67_bx_map[ level.sms_citadel_67_ob ];
        if ( isdefined( level.sms_citadel_67_ob_one ) && !istrue( level.sms_citadel_67_ob_one.sms_citadel_67_own ) && ( istrue( level.sms_citadel_67_ob_one.var_f14b2b4820b635e7 ) || istrue( level.sms_citadel_67_ob_one.var_9870f882980ab31b ) ) )
        {
            if ( isdefined( level.sms_citadel_67_ob_one.var_97c6497c84d770a ) )
            {
                level.sms_citadel_67_ob_one thread namespace_705d991e4db4f3c6::function_3fc5ec87d3083d53( 1, 1 );
            }
            level.sms_citadel_67_ob_one.var_f14b2b4820b635e7 = 0;
        }
    }
    if ( level.var_1bbb5557537e2c0c.size != level.sms_citadel_67_bx_own.size || level.sms_citadel_67_bx_own.size > 0 && level.var_1bbb5557537e2c0c[ 0 ] != level.sms_citadel_67_bx_own[ 0 ] )
    {
        level.var_1bbb5557537e2c0c = level.sms_citadel_67_bx_own;
    }
    level.var_e0e84452fe117b5f[ "sms_citadel_67_box" ] = level.sms_citadel_67_bx_own;
    level.var_5542fc8f8eafa0c0 = level.sms_citadel_67_bx_own.size <= 1;
}

function sms_citadel_67_box_spot( origin, yaw, label )
{
    level.sms_citadel_67_bs = spawnstruct();
    level.sms_citadel_67_bs.origin = origin;
    level.sms_citadel_67_bs.yaw = yaw;
    level.sms_citadel_67_bs.label = label;
    level.sms_citadel_67_box_at[ level.sms_citadel_67_box_at.size ] = level.sms_citadel_67_bs;
}

function sms_citadel_67_make_box( at )
{
    level.sms_citadel_67_mb = spawnstruct();
    level.sms_citadel_67_mb.origin = at.origin;
    // Its long side lies across the way it faces.
    level.sms_citadel_67_mb.angles = ( 0, at.yaw - 90, 0 );
    level.sms_citadel_67_mb.targetname = "sms_citadel_67_box";
    // (The studio's switch for all maps sets the other one.)
    if ( ( istrue( at.wood ) || istrue( level.map_studio_wood ) ) && !sms_citadel_67_wood( level.sms_citadel_67_mb ) )
    {
        sms_citadel_67_note( "wood", "not there" );
    }
    level.sms_citadel_67_mb namespace_705d991e4db4f3c6::function_ab59e6993557d5b6();
    if ( isdefined( level.sms_citadel_67_mb.sms_citadel_67_asks ) )
    {
        level.sms_citadel_67_mb.var_86a7a0016a5e7d3d = level.sms_citadel_67_mb.sms_citadel_67_asks;
    }
    if ( isdefined( level.sms_citadel_67_mb.var_97c6497c84d770a ) )
    {
        level.sms_citadel_67_mb_ready = 0;
        level thread sms_citadel_67_box_ready( level.sms_citadel_67_mb.var_97c6497c84d770a );
        for ( level.sms_citadel_67_mb_wait = 0; level.sms_citadel_67_mb_wait < 200 && !level.sms_citadel_67_mb_ready && isdefined( level.sms_citadel_67_mb.var_97c6497c84d770a ); level.sms_citadel_67_mb_wait++ )
        {
            waitframe();
        }
        if ( level.sms_citadel_67_mb_ready )
        {
            level.sms_citadel_67_bx_own[ level.sms_citadel_67_bx_own.size ] = level.sms_citadel_67_mb;
            sms_citadel_67_around( at.origin + ( 0, 0, 24 ), ( 18, 52, 24 ), ( 0, at.yaw, 0 ) );
            // Where the maps have theirs, the map itself is what players run into.
            sms_citadel_67_await_shapes();
            level.sms_citadel_67_mb.sms_citadel_67_body = sms_citadel_67_box_body( at.origin, at.yaw );
            level.sms_citadel_67_made++;
            return;
        }
    }
    sms_citadel_67_fail( at.label );
}

// The old box of wood that Paradox Junction has in its past. Its settings are among what every map
// loads, and by them the game builds, opens, moves and sells it. Its model stands 15.4 below its
// origin (seen in the game with the mod "Classic Mystery Box").
function sms_citadel_67_wood( site )
{
    level.sms_citadel_67_wo = function_6071eb16b74b2e99( %"hash_5e653430272ca3c1" );
    if ( !isdefined( level.sms_citadel_67_wo ) || !isdefined( level.sms_citadel_67_wo.var_f7e924c4c519b653 ) )
    {
        // Not loaded: then it is the usual one.
        return 0;
    }
    // What is asked at it stays as the map has it.
    level.sms_citadel_67_wo = function_6071eb16b74b2e99( site namespace_705d991e4db4f3c6::function_961d9e40f011adae() );
    site.sms_citadel_67_asks = isdefined( level.sms_citadel_67_wo ) ? level.sms_citadel_67_wo.var_29067727e2acffa7 : undefined;
    site.origin += ( 0, 0, 15.4 );
    site.var_b6a23cbbca5942d8 = %"hash_5e653430272ca3c1";
    site.var_b950f2b583690e36 = "past";
    site.sms_citadel_67_look = "past";
    return 1;
}

// Where the box is not, only its plinth stands: 18 high instead of 49.
function sms_citadel_67_box_bodies()
{
    for ( level.sms_citadel_67_bb = 0; level.sms_citadel_67_bb < level.sms_citadel_67_bx_own.size; level.sms_citadel_67_bb++ )
    {
        level.sms_citadel_67_bb_p = level.sms_citadel_67_bx_own[ level.sms_citadel_67_bb ].sms_citadel_67_body;
        level.sms_citadel_67_bb_more = isdefined( level.sms_citadel_67_bb_p ) ? ( istrue( level.sms_citadel_67_bx_own[ level.sms_citadel_67_bb ].var_f14b2b4820b635e7 ) ? 54 : 23 ) - level.sms_citadel_67_bb_p.dims[ 2 ] : 0;
        if ( level.sms_citadel_67_bb_more == 0 )
        {
            continue;
        }
        level.sms_citadel_67_bb_p.mid += ( 0, 0, level.sms_citadel_67_bb_more / 2 );
        if ( isdefined( level.sms_citadel_67_bb_p.reach ) )
        {
            level.sms_citadel_67_bb_p.reach += ( 0, 0, level.sms_citadel_67_bb_more / 2 );
        }
        level.sms_citadel_67_bb_p.dims += ( 0, 0, level.sms_citadel_67_bb_more );
        // Whoever stands on it comes up with it.
        for ( level.sms_citadel_67_bb_k = 0; level.sms_citadel_67_bb_k < level.sms_citadel_67_bb_p.copies.size; level.sms_citadel_67_bb_k++ )
        {
            level.sms_citadel_67_bb_p.copies[ level.sms_citadel_67_bb_k ].origin += ( 0, 0, level.sms_citadel_67_bb_more );
        }
    }
}

function sms_citadel_67_box_ready( model )
{
    model endon( #"death" );
    model namespace_60b3bdcc70f79fc6::function_6b379db333813c3e( "minimap_floor_setup_complete" );
    level.sms_citadel_67_mb_ready = 1;
}

// ---------------------------------------------------------------- the Rampage Inducer

function sms_citadel_67_rampage()
{
    level endon( #"game_ended" );
    // (This map has none of its own that would have to be waited for.)
    level.sms_citadel_67_rp_new = undefined;
    level thread sms_citadel_67_rampage_model();
    for ( level.sms_citadel_67_rp_wait = 0; level.sms_citadel_67_rp_wait < 40 && !isdefined( level.sms_citadel_67_rp_new ); level.sms_citadel_67_rp_wait++ )
    {
        waitframe();
    }
    if ( !isdefined( level.sms_citadel_67_rp_new ) )
    {
        sms_citadel_67_fail( "Rampage Inducer" );
        return;
    }
    namespace_60b3bdcc70f79fc6::function_81557bcd4ddf6a05( #"hash_e69dbe0110e4d52e", #"hash_10d5e3bb8a551724", level.sms_citadel_67_rp_new, "minimap" );
    if ( isdefined( level.var_f7b4ed545fb97f9b ) && isdefined( level.var_f7b4ed545fb97f9b.var_9dc14f3b2f869aa5 ) )
    {
        // The map's own, brought here.
        level.sms_citadel_67_rp_old = level.var_f7b4ed545fb97f9b.var_9dc14f3b2f869aa5;
        level.var_f7b4ed545fb97f9b.var_9dc14f3b2f869aa5 = level.sms_citadel_67_rp_new;
        level.var_f7b4ed545fb97f9b.origin = level.sms_citadel_67_rp_at.origin;
        level.var_f7b4ed545fb97f9b.angles = level.sms_citadel_67_rp_at.angles;
        if ( isdefined( level.var_f7b4ed545fb97f9b.var_4cf63ec91b753a3c ) )
        {
            level.var_f7b4ed545fb97f9b.var_4cf63ec91b753a3c.origin = level.sms_citadel_67_rp_at.origin + ( 0, 0, 30 );
        }
        level.sms_citadel_67_made++;
        level.sms_citadel_67_rp_old freescriptable();
        return;
    }
    sms_citadel_67_rampage_build();
}

function sms_citadel_67_rampage_model()
{
    level.sms_citadel_67_rp_new = namespace_60b3bdcc70f79fc6::function_6eda3c3ebfd99e03( "t10_zm_essence_container_orange", level.sms_citadel_67_rp_at.origin, level.sms_citadel_67_rp_at.angles );
}

function sms_citadel_67_rampage_build()
{
    level.sms_citadel_67_rp = spawnstruct();
    level.sms_citadel_67_rp.origin = level.sms_citadel_67_rp_at.origin;
    level.sms_citadel_67_rp.angles = level.sms_citadel_67_rp_at.angles;
    level.sms_citadel_67_rp.var_9dc14f3b2f869aa5 = level.sms_citadel_67_rp_new;
    level.sms_citadel_67_rp.var_68f8b6d59d9f3560 = 20;
    level.sms_citadel_67_rp.var_e06b5c72f9591a0f = 0;
    level.sms_citadel_67_rp.var_f59d84f4db67443f = 0;
    level.var_f7b4ed545fb97f9b = level.sms_citadel_67_rp;
    if ( isdefined( level.sms_citadel_67_rp_fx ) )
    {
        if ( !isdefined( level.var_d1e5f36ab9f106 ) )
        {
            level.var_d1e5f36ab9f106 = [];
        }
        level.var_d1e5f36ab9f106[ "rampage_inducer_despawn" ] = level.sms_citadel_67_rp_fx;
    }
    level namespace_42ffbe510c7bd5b1::function_3e93ae4f7823fe81( "on_round_end", &namespace_9f30f5390242b251::function_449e7ed200f89e8c );
    level namespace_42ffbe510c7bd5b1::function_3e93ae4f7823fe81( "on_zombie_ai_spawned", &namespace_9f30f5390242b251::function_691eb243fc280e3e );
    level namespace_42ffbe510c7bd5b1::function_3e93ae4f7823fe81( "zm_exfil_started", &namespace_9f30f5390242b251::function_38475f8325dfebdd );
    namespace_74b2d1dbce2fe39a::function_3c363613c60958f5( "rampage_inducer_voting" );
    level.sms_citadel_67_rp.var_4cf63ec91b753a3c = namespace_7fc982453bce8e6a::function_8120aea9aaf48bfa( level.sms_citadel_67_rp.origin + ( 0, 0, 30 ), 64, &namespace_9f30f5390242b251::function_9d23b0b3118638f2, undefined, undefined, undefined, undefined, "HINT_BUTTON" );
    if ( !isdefined( level.sms_citadel_67_rp.var_4cf63ec91b753a3c ) )
    {
        level.var_f7b4ed545fb97f9b = undefined;
        level.sms_citadel_67_rp_new freescriptable();
        sms_citadel_67_fail( "Rampage Inducer" );
        return;
    }
    level.sms_citadel_67_rp.var_4cf63ec91b753a3c.var_762f5d19a53f7c0 = 0;
    level.sms_citadel_67_rp.var_4cf63ec91b753a3c.var_3604ebf28ebcdb39 = 1;
    level.sms_citadel_67_rp.var_4cf63ec91b753a3c.var_95479fa017b7b979 = 1;
    level.sms_citadel_67_rp.var_4cf63ec91b753a3c setusefov( 130 );
    // Without this the game shows only the key, and nothing of what it does.
    level.sms_citadel_67_rp.var_4cf63ec91b753a3c namespace_7fc982453bce8e6a::function_316e9b54139e4683( &sms_citadel_67_rampage_hint );
    level.sms_citadel_67_rp.var_c5d6516d6e3e76f0 = namespace_e12fcbb77696544e::function_d0b5beb373cec66();
    level.sms_citadel_67_made++;
}

// The words at it, as the game puts them there on its own maps: what it is, what it does, and whether
// it is switched on or off. (The game's own function for them is closed to other scripts.)
function sms_citadel_67_rampage_hint( ask, player )
{
    level.sms_citadel_67_rh = spawnstruct();
    level.sms_citadel_67_rh.string = &"";
    level.sms_citadel_67_rh.type = "HINT_NOBUTTON";
    if ( !isdefined( level.sms_citadel_67_rp ) || istrue( ask.var_127b6f020192431e ) || !istrue( ask.var_3604ebf28ebcdb39 ) || !istrue( ask.var_95479fa017b7b979 ) || isdefined( player ) && istrue( player.var_ec668615f8672454 ) )
    {
        return level.sms_citadel_67_rh;
    }
    level.sms_citadel_67_rh.type = "HINT_BUTTON";
    level.sms_citadel_67_rh.icon = "ui_icon_zm_ping_rampage_indicator";
    level.sms_citadel_67_rh.title = &"hash_32c9d1747578c724";
    level.sms_citadel_67_rh.description = &"hash_7549a5e5057c0845";
    level.sms_citadel_67_rh.string = istrue( level.sms_citadel_67_rp.var_e06b5c72f9591a0f ) ? &"hash_3f4057a758b9830c" : &"hash_58764d432a199cb3";
    level.sms_citadel_67_rh.var_a5310c00a7e1f58a = level.sms_citadel_67_rh.string;
    return level.sms_citadel_67_rh;
}

// ---------------------------------------------------------------- the exfil

// The game sets its exfil up only where the map says it has places for one. This map has none: it
// is told so, with a list of places nobody is on, and gets the studio's own as soon as it is ready.
function sms_citadel_67_exfil_early()
{
    if ( !isdefined( level.var_d59cf14644e9665e ) )
    {
        level.var_d59cf14644e9665e = spawnstruct();
        level.var_d59cf14644e9665e.target = "sms_citadel_67_exfil_places";
    }
}

// The others that come with its boss ask the map for a place. They come in as all zombies do here.
function sms_citadel_67_exfil_comes( kind )
{
    sms_citadel_67_choose_entry();
    return level.sms_citadel_67_zo_at;
}

// And whoever of them gets nowhere comes in anew, as everybody does here.
function sms_citadel_67_exfil_others()
{
    level endon( #"game_ended" );
    while ( 1 )
    {
        wait 1;
        for ( level.sms_citadel_67_xfo = 0; isdefined( level.var_d59cf14644e9665e.var_d0905d62662e6f10 ) && level.sms_citadel_67_xfo < level.var_d59cf14644e9665e.var_d0905d62662e6f10.size; level.sms_citadel_67_xfo++ )
        {
            level.sms_citadel_67_xfo_one = level.var_d59cf14644e9665e.var_d0905d62662e6f10[ level.sms_citadel_67_xfo ];
            if ( isdefined( level.sms_citadel_67_xfo_one ) && isalive( level.sms_citadel_67_xfo_one ) && !istrue( level.sms_citadel_67_xfo_one.sms_citadel_67_in ) )
            {
                level.sms_citadel_67_xfo_one.sms_citadel_67_in = 1;
                level.sms_citadel_67_xfo_one.sms_citadel_67_helps = 1;
                level.sms_citadel_67_xfo_one.var_e42c0c42d370388 = 1;
                level.sms_citadel_67_xfo_one thread sms_citadel_67_gets_there();
            }
        }
    }
}

// With as many zombies about as there may be, the game puts its boss, and each of those others, in the
// place of one of them. It may take none of those that came in here (sms_citadel_67_comes), and would wait for ever:
// so it is given the one furthest away. That one does not come back.
function sms_citadel_67_exfil_gives_way()
{
    level endon( #"game_ended" );
    while ( 1 )
    {
        wait 0.25;
        if ( level.sms_citadel_67_xf.var_b78ab1d96704e340 != "active" )
        {
            continue;
        }
        level.sms_citadel_67_xg = getaiarray( isdefined( level.zombie_team ) ? level.zombie_team : "team_two_hundred" );
        if ( level.sms_citadel_67_xg.size < level.var_a009ab14ee0d3223.zombiemaxactive )
        {
            continue;
        }
        level.sms_citadel_67_xg_one = undefined;
        level.sms_citadel_67_xg_far = -1;
        for ( level.sms_citadel_67_xg_i = 0; level.sms_citadel_67_xg_i < level.sms_citadel_67_xg.size; level.sms_citadel_67_xg_i++ )
        {
            level.sms_citadel_67_xg_z = level.sms_citadel_67_xg[ level.sms_citadel_67_xg_i ];
            if ( isdefined( level.sms_citadel_67_xg_z ) && isalive( level.sms_citadel_67_xg_z ) && !istrue( level.sms_citadel_67_xg_z.sms_citadel_67_helps ) && isdefined( level.sms_citadel_67_xg_z.var_e4312c2c1a4a2190 ) && level.sms_citadel_67_xg_z.var_e4312c2c1a4a2190 == "normal" && sms_citadel_67_from_players( level.sms_citadel_67_xg_z.origin ) > level.sms_citadel_67_xg_far )
            {
                level.sms_citadel_67_xg_far = sms_citadel_67_from_players( level.sms_citadel_67_xg_z.origin );
                level.sms_citadel_67_xg_one = level.sms_citadel_67_xg_z;
            }
        }
        if ( !isdefined( level.sms_citadel_67_xg_one ) )
        {
            continue;
        }
        level.sms_citadel_67_xg_one.b_cleanup_no_respawn = 1;
        level.sms_citadel_67_xg_one.var_e42c0c42d370388 = 0;
        for ( level.sms_citadel_67_xg_i = 0; level.sms_citadel_67_xg_i < 10 && isdefined( level.sms_citadel_67_xg_one ) && isalive( level.sms_citadel_67_xg_one ); level.sms_citadel_67_xg_i++ )
        {
            wait 0.1;
        }
        // Not needed after all.
        if ( isdefined( level.sms_citadel_67_xg_one ) && isalive( level.sms_citadel_67_xg_one ) )
        {
            level.sms_citadel_67_xg_one.var_e42c0c42d370388 = 1;
            level.sms_citadel_67_xg_one.b_cleanup_no_respawn = 0;
        }
    }
}

function sms_citadel_67_exfil()
{
    level endon( #"game_ended" );
    level.sms_citadel_67_xf_from = undefined;
    for ( level.sms_citadel_67_xf_wait = 0; level.sms_citadel_67_xf_wait < 600 && !isdefined( level.sms_citadel_67_xf_from ); level.sms_citadel_67_xf_wait++ )
    {
        sms_citadel_67_exfil_source();
        wait 0.1;
    }
    if ( !isdefined( level.sms_citadel_67_xf_from ) )
    {
        sms_citadel_67_fail( "Exfil: this map has none to go by" );
        return;
    }
    // Never in the middle of one.
    while ( isdefined( level.var_d59cf14644e9665e.var_d867cc41c15a2fd1 ) || sms_citadel_67_flag( "exfil_window_active" ) )
    {
        wait 1;
    }
    level.sms_citadel_67_xf = spawnstruct();
    level.sms_citadel_67_xf.origin = level.sms_citadel_67_xf_at.origin;
    level.sms_citadel_67_xf.angles = level.sms_citadel_67_xf_at.angles;
    level.sms_citadel_67_xf.var_94650194e2160349 = level.sms_citadel_67_xf_from.var_94650194e2160349;
    level.sms_citadel_67_xf.var_e866b658199d3d44 = isdefined( level.sms_citadel_67_xf_from.var_e866b658199d3d44 ) ? level.sms_citadel_67_xf_from.var_e866b658199d3d44 : 10000;
    level.sms_citadel_67_xf.var_5542f497e2de8809 = isdefined( level.sms_citadel_67_xf_from.var_5542f497e2de8809 ) ? level.sms_citadel_67_xf_from.var_5542f497e2de8809 : 1250;
    level.sms_citadel_67_xf.var_b78ab1d96704e340 = "disable";
    // The switch sits on it as on the map's own.
    level.sms_citadel_67_xf_turn = level.sms_citadel_67_xf.angles[ 1 ] - level.sms_citadel_67_xf_from.angles[ 1 ];
    level.sms_citadel_67_xf.var_b03fab8f4be015ad = spawnstruct();
    level.sms_citadel_67_xf.var_b03fab8f4be015ad.origin = level.sms_citadel_67_xf.origin + rotatevector( level.sms_citadel_67_xf_from.var_b03fab8f4be015ad.origin - level.sms_citadel_67_xf_from.origin, ( 0, level.sms_citadel_67_xf_turn, 0 ) );
    level.sms_citadel_67_xf.var_b03fab8f4be015ad.angles = ( isdefined( level.sms_citadel_67_xf_from.var_b03fab8f4be015ad.angles ) ? level.sms_citadel_67_xf_from.var_b03fab8f4be015ad.angles : ( 0, 0, 0 ) ) + ( 0, level.sms_citadel_67_xf_turn, 0 );
    level.sms_citadel_67_xf.var_5fc9666ddf44b5a0 = level.sms_citadel_67_xf_from.var_5fc9666ddf44b5a0;
    sms_citadel_67_exfil_landing();
    level.sms_citadel_67_xf.var_815c0da84aabce29 = spawnstruct();
    level.sms_citadel_67_xf.var_815c0da84aabce29.origin = level.sms_citadel_67_xl_best;
    level.sms_citadel_67_xf.var_815c0da84aabce29.angles = level.sms_citadel_67_xf.angles;
    // Where a call of the booth would take somebody to.
    level.sms_citadel_67_xf_back = [];
    for ( level.sms_citadel_67_xf_i = 0; level.sms_citadel_67_xf_i < 4; level.sms_citadel_67_xf_i++ )
    {
        level.sms_citadel_67_xf_back[ level.sms_citadel_67_xf_i ] = spawnstruct();
        level.sms_citadel_67_xf_back[ level.sms_citadel_67_xf_i ].origin = level.sms_citadel_67_xl_best + ( level.sms_citadel_67_xf_i * 40 - 60, 0, 0 );
        level.sms_citadel_67_xf_back[ level.sms_citadel_67_xf_i ].angles = level.sms_citadel_67_xf.angles + ( 0, 180, 0 );
        level.sms_citadel_67_xf_back[ level.sms_citadel_67_xf_i ].targetname = "sms_citadel_67_exfil_back";
    }
    level.var_7619345e0810ba9b[ "targetname" ][ "sms_citadel_67_exfil_back" ] = level.sms_citadel_67_xf_back;
    level.sms_citadel_67_xf.var_e78d1323ef173b = spawnstruct();
    level.sms_citadel_67_xf.var_e78d1323ef173b.origin = level.sms_citadel_67_xf.origin + anglestoforward( level.sms_citadel_67_xf.angles ) * 150;
    level.sms_citadel_67_xf.var_e78d1323ef173b.angles = level.sms_citadel_67_xf.angles;
    // The praying statue of the arcade in place of the booth: it has the phone's part, and the game's
    // Exfil does without the rest. Without it there is the booth.
    level.sms_citadel_67_xf_seen = sms_citadel_67_arcade_model( "ztron_slayer_portal", level.sms_citadel_67_xf.origin, level.sms_citadel_67_xf_at.tilt );
    if ( isdefined( level.sms_citadel_67_xf_seen ) )
    {
        level.sms_citadel_67_xf_seen notsolid();
        level thread sms_citadel_67_exfil_statue();
    }
    else
    {
        level.sms_citadel_67_xf.var_6434f4d7be44b03d = spawnscriptable( level.var_d59cf14644e9665e.var_60451de0b132b4cd, level.sms_citadel_67_xf.origin, level.sms_citadel_67_xf.angles );
    }
    level.sms_citadel_67_xf.var_4cf63ec91b753a3c = spawnscriptable( "zm_sat_exfil_scriptable_interact", level.sms_citadel_67_xf.var_b03fab8f4be015ad.origin );
    level.sms_citadel_67_xf_there = isdefined( level.sms_citadel_67_xf_seen ) || isdefined( level.sms_citadel_67_xf.var_6434f4d7be44b03d );
    if ( !level.sms_citadel_67_xf_there || !isdefined( level.sms_citadel_67_xf.var_4cf63ec91b753a3c ) )
    {
        sms_citadel_67_kill( level.sms_citadel_67_xf_seen );
        sms_citadel_67_kill( level.sms_citadel_67_xf.var_6434f4d7be44b03d );
        sms_citadel_67_kill( level.sms_citadel_67_xf.var_4cf63ec91b753a3c );
        sms_citadel_67_fail( "Exfil" );
        return;
    }
    level.sms_citadel_67_xf.var_4cf63ec91b753a3c.var_63b713bfea7c9e7c = level.sms_citadel_67_xf;
    namespace_7fc982453bce8e6a::function_2558ae94964fd952( level.sms_citadel_67_xf.var_4cf63ec91b753a3c, &namespace_6538eb3d75c4239b::function_cc7cbc67cac45bf1, undefined, undefined, &namespace_6538eb3d75c4239b::function_ac8d0e7bd667ef23 );
    level.sms_citadel_67_xf.var_4cf63ec91b753a3c namespace_7fc982453bce8e6a::function_e4a4753e6eac02d7();
    level.sms_citadel_67_xf namespace_6538eb3d75c4239b::function_bb6c83c5d8558eb1( 0, 0, 0 );
    // The map's own places for it go.
    level.sms_citadel_67_xf_old = level.var_d59cf14644e9665e.var_c7cfc464905e7bcd;
    for ( level.sms_citadel_67_xf_i = 0; level.sms_citadel_67_xf_i < level.sms_citadel_67_xf_old.size; level.sms_citadel_67_xf_i++ )
    {
        if ( isdefined( level.sms_citadel_67_xf_old[ level.sms_citadel_67_xf_i ] ) )
        {
            level.sms_citadel_67_xf_old[ level.sms_citadel_67_xf_i ] namespace_6538eb3d75c4239b::function_bb6c83c5d8558eb1( 0, 0, 0 );
        }
    }
    level.var_d59cf14644e9665e.var_c7cfc464905e7bcd = [ level.sms_citadel_67_xf ];
    // Who has to be beaten before anybody gets out.
    level.var_d59cf14644e9665e.var_69dff7c1809931cc = [ "zombie_amalgam_hvt" ];
    level.override_spawn_loc_func = &sms_citadel_67_exfil_comes;
    level thread sms_citadel_67_exfil_others();
    level thread sms_citadel_67_exfil_gives_way();
    level.sms_citadel_67_made++;
    level thread sms_citadel_67_exfil_ends();
}

// The body of the statue, and the light the booth would have at it once the way out is open.
function sms_citadel_67_exfil_statue()
{
    level endon( #"game_ended" );
    sms_citadel_67_await_shapes();
    for ( level.sms_citadel_67_xt_i = 0; isdefined( level.sms_citadel_67_xf_at.shape ) && level.sms_citadel_67_xt_i < level.sms_citadel_67_xf_at.shape.size; level.sms_citadel_67_xt_i += 2 )
    {
        sms_citadel_67_body( level.sms_citadel_67_xf.origin + rotatevector( level.sms_citadel_67_xf_at.shape[ level.sms_citadel_67_xt_i ], level.sms_citadel_67_xf_at.tilt ), level.sms_citadel_67_xf_at.tilt, level.sms_citadel_67_xf_at.shape[ level.sms_citadel_67_xt_i + 1 ], 0, 1, "asks" );
    }
    while ( isdefined( level.sms_citadel_67_xf_seen ) )
    {
        wait 1;
        if ( level.sms_citadel_67_xf.var_b78ab1d96704e340 == "exit" && isdefined( level.var_d1e5f36ab9f106 ) && isdefined( level.var_d1e5f36ab9f106[ "exfil_hvt_spawn_portal_vfx" ] ) )
        {
            playfx( level.var_d1e5f36ab9f106[ "exfil_hvt_spawn_portal_vfx" ], level.sms_citadel_67_xf.origin + ( 0, 0, 30 ) );
        }
    }
}

// Whoever left through the portal looks at the exfil's picture from then on and cannot even leave
// the match: the game leaves its end to its servers, and Kronos ends it in the places it knows
// only. So it is ended here, as the game ends one, once nobody plays any more.
function sms_citadel_67_exfil_ends()
{
    level endon( #"game_ended" );
    // Something else ends it already.
    level endon( #"hash_d08e8fedeb7ed0e5" );
    for ( level.sms_citadel_67_xe_n = 0; level.sms_citadel_67_xe_n < 12; level.sms_citadel_67_xe_n++ )
    {
        wait 0.5;
        if ( !sms_citadel_67_all_out() )
        {
            level.sms_citadel_67_xe_n = -1;
        }
    }
    sms_citadel_67_note( "ended", "everybody is out" );
    // In a thread of its own: it says first that the match ends, and that ends this one.
    level thread namespace_2c0a06b7d96890b6::function_61515efa4249e355( getdvar( @"hash_aea3ac32a07685ba", "allies" ), game[ "end_reason" ][ "objective_completed" ] );
}

// Somebody got out, and everybody else did as well or is dead.
function sms_citadel_67_all_out()
{
    level.sms_citadel_67_ao_out = 0;
    for ( level.sms_citadel_67_ao_i = 0; level.sms_citadel_67_ao_i < level.players.size; level.sms_citadel_67_ao_i++ )
    {
        level.sms_citadel_67_ao_one = level.players[ level.sms_citadel_67_ao_i ];
        if ( isdefined( level.sms_citadel_67_ao_one ) && istrue( level.sms_citadel_67_ao_one.var_1a98782093ca2c08 ) && istrue( level.sms_citadel_67_ao_one.var_472e2d036e427d3b ) )
        {
            level.sms_citadel_67_ao_out = 1;
        }
        else if ( isdefined( level.sms_citadel_67_ao_one ) && isalive( level.sms_citadel_67_ao_one ) )
        {
            return 0;
        }
    }
    return level.sms_citadel_67_ao_out;
}

// Where the boss comes down: it does so up to 250 away from here. In front of the booth, if there is
// room; otherwise where most of it can be walked on.
function sms_citadel_67_exfil_landing()
{
    level.sms_citadel_67_xl_best = level.sms_citadel_67_xf.origin + anglestoforward( level.sms_citadel_67_xf.angles ) * 300;
    level.sms_citadel_67_xl_most = sms_citadel_67_exfil_room( level.sms_citadel_67_xl_best );
    for ( level.sms_citadel_67_xl_far = 300; level.sms_citadel_67_xl_far < 700 && level.sms_citadel_67_xl_most < 8; level.sms_citadel_67_xl_far += 150 )
    {
        for ( level.sms_citadel_67_xl_turn = 0; level.sms_citadel_67_xl_turn < 360 && level.sms_citadel_67_xl_most < 8; level.sms_citadel_67_xl_turn += 30 )
        {
            level.sms_citadel_67_xl_at = getclosestpointonnavmesh( level.sms_citadel_67_xf.origin + anglestoforward( level.sms_citadel_67_xf.angles + ( 0, level.sms_citadel_67_xl_turn, 0 ) ) * level.sms_citadel_67_xl_far );
            if ( isdefined( level.sms_citadel_67_xl_at ) && abs( level.sms_citadel_67_xl_at[ 2 ] - level.sms_citadel_67_xf.origin[ 2 ] ) < 120 )
            {
                level.sms_citadel_67_xl_now = sms_citadel_67_exfil_room( level.sms_citadel_67_xl_at );
                if ( level.sms_citadel_67_xl_now > level.sms_citadel_67_xl_most )
                {
                    level.sms_citadel_67_xl_most = level.sms_citadel_67_xl_now;
                    level.sms_citadel_67_xl_best = level.sms_citadel_67_xl_at;
                }
            }
        }
        waitframe();
    }
    sms_citadel_67_note( "exfil_room", level.sms_citadel_67_xl_most );
}

// How many of eight places round this one can be walked on.
function sms_citadel_67_exfil_room( at )
{
    level.sms_citadel_67_xr = 0;
    for ( level.sms_citadel_67_xr_i = 0; level.sms_citadel_67_xr_i < 8; level.sms_citadel_67_xr_i++ )
    {
        level.sms_citadel_67_xr_at = at + anglestoforward( ( 0, level.sms_citadel_67_xr_i * 45, 0 ) ) * 200;
        level.sms_citadel_67_xr_on = getclosestpointonnavmesh( level.sms_citadel_67_xr_at );
        if ( isdefined( level.sms_citadel_67_xr_on ) && distance( level.sms_citadel_67_xr_on, level.sms_citadel_67_xr_at ) < 70 )
        {
            level.sms_citadel_67_xr++;
        }
    }
    return level.sms_citadel_67_xr;
}

// As a booth of the other maps has it: where its phone is, and where it takes one to.
function sms_citadel_67_exfil_source()
{
    if ( !isdefined( level.var_d59cf14644e9665e ) || !isdefined( level.var_d59cf14644e9665e.var_c7cfc464905e7bcd ) || !isdefined( level.var_d59cf14644e9665e.var_60451de0b132b4cd ) || !isdefined( level.var_7619345e0810ba9b ) )
    {
        return;
    }
    level.sms_citadel_67_xs_one = spawnstruct();
    level.sms_citadel_67_xs_one.origin = ( 0, 0, 0 );
    level.sms_citadel_67_xs_one.angles = ( 0, 0, 0 );
    level.sms_citadel_67_xs_one.var_b03fab8f4be015ad = spawnstruct();
    // (In its middle, so that it is reached from every side.)
    level.sms_citadel_67_xs_one.var_b03fab8f4be015ad.origin = ( 0, 0, 30 );
    level.sms_citadel_67_xs_one.var_5fc9666ddf44b5a0 = spawnstruct();
    level.sms_citadel_67_xs_one.var_5fc9666ddf44b5a0.target = "sms_citadel_67_exfil_back";
    level.sms_citadel_67_xf_from = level.sms_citadel_67_xs_one;
}

// ---------------------------------------------------------------- where zombies come in

// The game asks for each zombie of a round here. Nobody comes before somebody plays.
function sms_citadel_67_comes( kind )
{
    if ( !istrue( level.sms_citadel_67_begun ) )
    {
        return undefined;
    }
    sms_citadel_67_choose_entry();
    level.sms_citadel_67_cz = agent_manager::spawn_agent( kind, level.sms_citadel_67_zo_at.origin, level.sms_citadel_67_zo_at.angles, isdefined( level.zombie_team ) ? level.zombie_team : "team_two_hundred" );
    if ( isdefined( level.sms_citadel_67_cz ) )
    {
        // Those it finds too far off it would bring back at places this map has not got: a round would never end.
        level.sms_citadel_67_cz.var_e42c0c42d370388 = 1;
        level.sms_citadel_67_cz.sms_citadel_67_in = 1;
        level.sms_citadel_67_cz thread sms_citadel_67_gets_there();
    }
    return level.sms_citadel_67_cz;
}

// Whoever got nowhere for half a minute, or is left behind in another arena, comes in anew.
function sms_citadel_67_gets_there()
{
    self endon( #"death" );
    level endon( #"game_ended" );
    self.sms_citadel_67_gt_n = 0;
    self.sms_citadel_67_gt_at = self.origin;
    while ( 1 )
    {
        wait 10;
        self.sms_citadel_67_gt_n = distance( self.origin, self.sms_citadel_67_gt_at ) < 24 ? self.sms_citadel_67_gt_n + 1 : 0;
        self.sms_citadel_67_gt_at = self.origin;
        self.sms_citadel_67_gt_far = sms_citadel_67_from_players( self.origin );
        // (Beside a player it stands because it fights.)
        if ( self.sms_citadel_67_gt_n >= 3 && self.sms_citadel_67_gt_far > 150 || self.sms_citadel_67_gt_far > 5000 && self.sms_citadel_67_gt_far < 900000 )
        {
            sms_citadel_67_choose_entry();
            self forceteleport( level.sms_citadel_67_zo_at.origin, level.sms_citadel_67_zo_at.angles );
            self.sms_citadel_67_gt_n = 0;
            self.sms_citadel_67_gt_at = self.origin;
        }
    }
}

// How far the nearest one who plays is.
function sms_citadel_67_from_players( at )
{
    level.sms_citadel_67_fp = 999999;
    for ( level.sms_citadel_67_fp_i = 0; level.sms_citadel_67_fp_i < level.players.size; level.sms_citadel_67_fp_i++ )
    {
        if ( isdefined( level.players[ level.sms_citadel_67_fp_i ] ) && isalive( level.players[ level.sms_citadel_67_fp_i ] ) && istrue( level.players[ level.sms_citadel_67_fp_i ].sms_citadel_67_here ) && distance( at, level.players[ level.sms_citadel_67_fp_i ].origin ) < level.sms_citadel_67_fp )
        {
            level.sms_citadel_67_fp = distance( at, level.players[ level.sms_citadel_67_fp_i ].origin );
        }
    }
    return level.sms_citadel_67_fp;
}

// A place in the arena one of the players is in, but not right beside anybody. The arenas are further from
// each other than this looks. Where there is none, somewhere on the ground round that player.
function sms_citadel_67_choose_entry()
{
    level.sms_citadel_67_ce_to = level.sms_citadel_67_spawns[ 0 ].origin;
    level.sms_citadel_67_ce = [];
    for ( level.sms_citadel_67_ce_i = 0; level.sms_citadel_67_ce_i < level.players.size; level.sms_citadel_67_ce_i++ )
    {
        if ( isdefined( level.players[ level.sms_citadel_67_ce_i ] ) && isalive( level.players[ level.sms_citadel_67_ce_i ] ) && istrue( level.players[ level.sms_citadel_67_ce_i ].sms_citadel_67_here ) )
        {
            level.sms_citadel_67_ce[ level.sms_citadel_67_ce.size ] = level.players[ level.sms_citadel_67_ce_i ].origin;
        }
    }
    if ( level.sms_citadel_67_ce.size > 0 )
    {
        level.sms_citadel_67_ce_to = level.sms_citadel_67_ce[ randomint( level.sms_citadel_67_ce.size ) ];
    }
    level.sms_citadel_67_ce = [];
    for ( level.sms_citadel_67_ce_i = 0; level.sms_citadel_67_ce_i < level.sms_citadel_67_entries.size; level.sms_citadel_67_ce_i++ )
    {
        if ( distance( level.sms_citadel_67_entries[ level.sms_citadel_67_ce_i ].origin, level.sms_citadel_67_ce_to ) < 4000 && sms_citadel_67_from_players( level.sms_citadel_67_entries[ level.sms_citadel_67_ce_i ].origin ) > 300 )
        {
            level.sms_citadel_67_ce[ level.sms_citadel_67_ce.size ] = level.sms_citadel_67_entries[ level.sms_citadel_67_ce_i ].origin;
        }
    }
    level.sms_citadel_67_zo_at = spawnstruct();
    level.sms_citadel_67_zo_at.origin = level.sms_citadel_67_ce_to;
    if ( level.sms_citadel_67_ce.size > 0 )
    {
        level.sms_citadel_67_zo_at.origin = level.sms_citadel_67_ce[ randomint( level.sms_citadel_67_ce.size ) ];
    }
    else
    {
        for ( level.sms_citadel_67_ce_i = 0; level.sms_citadel_67_ce_i < 8; level.sms_citadel_67_ce_i++ )
        {
            level.sms_citadel_67_ce_at = getclosestpointonnavmesh( level.sms_citadel_67_ce_to + anglestoforward( ( 0, randomint( 360 ), 0 ) ) * ( 400 + randomint( 600 ) ) );
            if ( isdefined( level.sms_citadel_67_ce_at ) && distance( level.sms_citadel_67_ce_at, level.sms_citadel_67_ce_to ) > 200 && distance( level.sms_citadel_67_ce_at, level.sms_citadel_67_ce_to ) < 2000 )
            {
                level.sms_citadel_67_zo_at.origin = level.sms_citadel_67_ce_at;
                break;
            }
        }
    }
    level.sms_citadel_67_zo_at.angles = ( 0, vectortoangles( level.sms_citadel_67_ce_to - level.sms_citadel_67_zo_at.origin )[ 1 ], 0 );
}

// The map's own places.
function sms_citadel_67_come_in_at( places )
{
    foreach ( place in places )
    {
        if ( sms_citadel_67_spawn_off( place ) )
        {
            continue;
        }
        sms_citadel_67_entry( place, 0 );
    }
}

function sms_citadel_67_entry( origin, yaw )
{
    level.sms_citadel_67_en = spawnstruct();
    level.sms_citadel_67_en.origin = origin;
    level.sms_citadel_67_en.angles = ( 0, yaw, 0 );
    level.sms_citadel_67_entries[ level.sms_citadel_67_entries.size ] = level.sms_citadel_67_en;
}

// Whether that one of the map's own places for zombies is switched off.
function sms_citadel_67_spawn_off( at )
{
    for ( level.sms_citadel_67_so_i = 0; level.sms_citadel_67_so_i < level.sms_citadel_67_spawns_off.size; level.sms_citadel_67_so_i++ )
    {
        if ( distancesquared( at, level.sms_citadel_67_spawns_off[ level.sms_citadel_67_so_i ] ) < 4 )
        {
            return 1;
        }
    }
    return 0;
}

// ---------------------------------------------------------------- special and elite zombies among the others

// The game's own round logic brings them, with the numbers of Vandorn Farm: a special one now and then, an
// elite one every few rounds, and rounds of nothing but one kind. Only who comes is said here.
function sms_citadel_67_mixed()
{
    level endon( #"game_ended" );
    while ( !isdefined( level.var_a009ab14ee0d3223 ) || !isdefined( level.var_a009ab14ee0d3223.normalroundspawns ) || level.var_a009ab14ee0d3223.normalroundspawns.size == 0 )
    {
        waitframe();
    }
    level.sms_citadel_67_mx = level.var_a009ab14ee0d3223;
    level.sms_citadel_67_mx_none = 0;
    level.sms_citadel_67_mx_special = "zombie_ghoul";
    level.sms_citadel_67_mx_special_from = 8;
    level.sms_citadel_67_mx_elite = "zombie_amalgam";
    level.sms_citadel_67_mx_elite_from = 16;
    level.sms_citadel_67_mx_round_of = "zombie_vermin";
    while ( 1 )
    {
        // (Where the map's own list is read once more, ours is said once more.)
        if ( !isdefined( level.sms_citadel_67_mx.sms_citadel_67_lists ) || !isdefined( level.sms_citadel_67_mx.mixedintrorounds ) || !isdefined( level.sms_citadel_67_mx.mixedintrorounds[ 0 ] ) || level.sms_citadel_67_mx.mixedintrorounds[ 0 ] != level.sms_citadel_67_mx.sms_citadel_67_lists )
        {
            sms_citadel_67_mixed_lists();
            sms_citadel_67_mixed_numbers();
            sms_citadel_67_mixed_rounds();
            sms_citadel_67_note( "mixed", "ready" );
        }
        sms_citadel_67_mixed_goes_on();
        wait 1;
    }
}

function sms_citadel_67_mixed_lists()
{
    level.sms_citadel_67_mx.mixednormalaitypes = [];
    level.sms_citadel_67_mx.mixedspecialaitypes = [];
    level.sms_citadel_67_mx.mixedeliteaitypes = [];
    level.sms_citadel_67_mx.mixedintrorounds = [];
    level.sms_citadel_67_mx.var_4fcb67d418d85735 = [];
    level.sms_citadel_67_mx.mixednormalsspawnedthisround = [];
    level.sms_citadel_67_mx.mixedspecialsspawnedthisround = [];
    level.sms_citadel_67_mx.mixedelitesspawnedthisround = [];
    // No round has the number 0: it only shows that these are ours.
    level.sms_citadel_67_mx.sms_citadel_67_lists = spawnstruct();
    level.sms_citadel_67_mx.mixedintrorounds[ 0 ] = level.sms_citadel_67_mx.sms_citadel_67_lists;
    sms_citadel_67_mixed_one( "special", level.sms_citadel_67_mx_special, level.sms_citadel_67_mx_special_from, 10 );
    level.sms_citadel_67_mx_e.mixedroundelitecooldownmin = 3;
    level.sms_citadel_67_mx_e.mixedroundelitecooldownmax = 5;
    level.sms_citadel_67_mx_e.mixedroundelitecoopcooldownmin = 3;
    level.sms_citadel_67_mx_e.mixedroundelitecoopcooldownmax = 4;
    level.sms_citadel_67_mx_e.mixedpostroundelitecooldownmin = 2;
    level.sms_citadel_67_mx_e.mixedpostroundelitecooldownmax = 4;
    level.sms_citadel_67_mx_e.mixedpostroundelitecoopcooldownmin = 2;
    level.sms_citadel_67_mx_e.mixedpostroundelitecoopcooldownmax = 3;
    level.sms_citadel_67_mx.mixedspecialaitypes[ 0 ] = level.sms_citadel_67_mx_e;
    sms_citadel_67_mixed_one( "elite", level.sms_citadel_67_mx_elite, level.sms_citadel_67_mx_elite_from, 30 );
    level.sms_citadel_67_mx_e.mixedroundelitecooldownmin = 2;
    level.sms_citadel_67_mx_e.mixedroundelitecooldownmax = 4;
    level.sms_citadel_67_mx_e.mixedroundelitecoopcooldownmin = 2;
    level.sms_citadel_67_mx_e.mixedroundelitecoopcooldownmax = 3;
    level.sms_citadel_67_mx_e.mixedpostroundelitecooldownmin = 1;
    level.sms_citadel_67_mx_e.mixedpostroundelitecooldownmax = 3;
    level.sms_citadel_67_mx_e.mixedpostroundelitecoopcooldownmin = 1;
    level.sms_citadel_67_mx_e.mixedpostroundelitecoopcooldownmax = 2;
    level.sms_citadel_67_mx.mixedeliteaitypes[ 0 ] = level.sms_citadel_67_mx_e;
}

// One kind, from which round on, and the seconds between two of them. Its first round is all its own.
function sms_citadel_67_mixed_one( type, kind, from, apart )
{
    level.sms_citadel_67_mx_e = spawnstruct();
    level.sms_citadel_67_mx_e.mixedroundtype = type;
    level.sms_citadel_67_mx_e.mixedaispawntype = kind;
    level.sms_citadel_67_mx_e.roundnumberfirstappear = from;
    level.sms_citadel_67_mx_e.numappearances = 0;
    level.sms_citadel_67_mx_e.nextroundappearance = 0;
    level.sms_citadel_67_mx_e.cooldownbetweenspawnseconds = apart;
    level.sms_citadel_67_mx_e.var_8ad19e0baa8daade = 0;
    level.sms_citadel_67_mx_e.var_dcf519ba5ddfcb9e = 40;
    level.sms_citadel_67_mx_at = from;
    while ( isdefined( level.sms_citadel_67_mx.mixedintrorounds[ level.sms_citadel_67_mx_at ] ) )
    {
        level.sms_citadel_67_mx_at++;
    }
    level.sms_citadel_67_mx.mixedintrorounds[ level.sms_citadel_67_mx_at ] = level.sms_citadel_67_mx_e;
    sms_citadel_67_mixed_known( kind, from );
}

// The game chooses among those it knows of, and those that came before, where it needs one of a sort.
function sms_citadel_67_mixed_known( kind, from )
{
    zmaispawnlists::set_all_ai_to_loaded( kind );
    if ( !isdefined( level.sms_citadel_67_mx.aisubclassintroround ) )
    {
        level.sms_citadel_67_mx.aisubclassintroround = [];
    }
    if ( !isdefined( level.sms_citadel_67_mx.aisubclassintroround[ kind ] ) || level.sms_citadel_67_mx.aisubclassintroround[ kind ] > from )
    {
        level.sms_citadel_67_mx.aisubclassintroround[ kind ] = from;
    }
}

function sms_citadel_67_mixed_numbers()
{
    // Special ones as a part of a round's zombies: below round 20, below 30, from then on; and ordinary kinds.
    level.sms_citadel_67_mx.var_6b273737afad7ed8 = 0.02;
    level.sms_citadel_67_mx.var_6b2bbd37afb29b61 = 0.03;
    level.sms_citadel_67_mx.var_ce0744f85c599e51 = 0;
    level.sms_citadel_67_mx.var_6e44161797bcde4f = 0.02;
    level.sms_citadel_67_mx.var_6e3f901797b7c1c6 = 0.03;
    level.sms_citadel_67_mx.var_56c41c4cbf72797a = 0;
    // Elite ones in a round. Alone: one the first 3 times, then 1 or 2; with others: 1, 2, then 3.
    level.sms_citadel_67_mx.var_7fc3ad8b9bf70745 = 3;
    level.sms_citadel_67_mx.var_f0837b0d2f437d8c = 1;
    level.sms_citadel_67_mx.var_52fa3e9e5452fa07 = 1;
    level.sms_citadel_67_mx.var_7d528d7f9174e9b9 = 2;
    level.sms_citadel_67_mx.var_939663239fc36ad7 = 2;
    level.sms_citadel_67_mx.var_8a52ae780775b8b6 = 1;
    level.sms_citadel_67_mx.var_1d3cc9f3d6d385f1 = 4;
    level.sms_citadel_67_mx.var_5b675df965b7d73c = 2;
    level.sms_citadel_67_mx.var_c68b71210be2bac1 = 3;
    // Sorts in one round: below round 20, below 30, up to the last number's round.
    level.sms_citadel_67_mx.var_69a7030275dd9c9c = 1;
    level.sms_citadel_67_mx.var_bda668de764a73ed = 2;
    level.sms_citadel_67_mx.var_dd86aa356951f6bc = 3;
    level.sms_citadel_67_mx.var_f0fd654a9847809b = 50;
    level.sms_citadel_67_mx.specialroundcountdistribution = "even";
    // Special ones alive at a time, for one to four players: below which round, how many, and so on.
    level.sms_citadel_67_mx.var_f29e38a084754468 = 41;
    level.sms_citadel_67_mx.var_114c9b76cfe55d9f = 1;
    level.sms_citadel_67_mx.var_9d824eca78ebddd3 = 61;
    level.sms_citadel_67_mx.var_f7f2dbe985a94d6c = 2;
    level.sms_citadel_67_mx.var_b8da3410be0d1a98 = 81;
    level.sms_citadel_67_mx.var_619922d9754be68f = 3;
    level.sms_citadel_67_mx.var_78e3846a682aea5d = 100;
    level.sms_citadel_67_mx.var_cba01f8be7e5e23f = 41;
    level.sms_citadel_67_mx.var_1e7b50c32bd133a8 = 1;
    level.sms_citadel_67_mx.var_216f16495abb4f8c = 61;
    level.sms_citadel_67_mx.var_ca2d151211f80bb3 = 2;
    level.sms_citadel_67_mx.var_430ba35a3bc0f32f = 81;
    level.sms_citadel_67_mx.var_8e2837ddb910d098 = 3;
    level.sms_citadel_67_mx.var_4ff30f95c0ba091a = 100;
    level.sms_citadel_67_mx.var_e5670225d7f8427e = 41;
    level.sms_citadel_67_mx.var_b1df0e3eb9f9195 = 2;
    level.sms_citadel_67_mx.var_a235cd2304d50585 = 61;
    level.sms_citadel_67_mx.var_f59dfe5a495ba8ce = 3;
    level.sms_citadel_67_mx.var_d4e8685c18b8d96e = 81;
    level.sms_citadel_67_mx.var_85f2b3d8972dde85 = 4;
    level.sms_citadel_67_mx.var_7bc571f9a514040b = 100;
    level.sms_citadel_67_mx.var_57097f98d640b515 = 41;
    level.sms_citadel_67_mx.var_37cefcc28a37369e = 2;
    level.sms_citadel_67_mx.var_b34b2c4efbd534ee = 61;
    level.sms_citadel_67_mx.var_645577cb7a4a3a05 = 3;
    level.sms_citadel_67_mx.var_c3d3093021b8aa05 = 81;
    level.sms_citadel_67_mx.var_173b3a67663f4d4e = 4;
    level.sms_citadel_67_mx.var_2d3c6157e712e2b0 = 100;
}

// A round of nothing but one kind, for the first time in round 5 or 6. The game sets the next one itself.
// (The game is not told that this kind has been met: where it knows of Vermin, they break out of ordinary
// zombies in every round from then on.)
function sms_citadel_67_mixed_rounds()
{
    level.sms_citadel_67_mx.var_d6c662077fdf1d3f = [];
    sms_citadel_67_mixed_ways();
    level.sms_citadel_67_mx_s = spawnstruct();
    level.sms_citadel_67_mx_a = spawnstruct();
    level.sms_citadel_67_mx_a.aispawntype = level.sms_citadel_67_mx_round_of;
    level.sms_citadel_67_mx_s.var_e7e73bd24b20ee20 = [ level.sms_citadel_67_mx_a ];
    level.sms_citadel_67_mx_s.var_97da9f3cb99d2438 = "shade_special_round";
    level.sms_citadel_67_mx_s.var_65734037c52fc733 = 1;
    // For each player, the first two times and after them; and more each time, for one to four players.
    level.sms_citadel_67_mx_s.var_562e39c780ef0fa4 = 8;
    level.sms_citadel_67_mx_s.var_21ac207e2908c5c8 = 10;
    level.sms_citadel_67_mx_s.specialroundcountincrease1p = 4;
    level.sms_citadel_67_mx_s.specialroundcountincrease2p = 5;
    level.sms_citadel_67_mx_s.specialroundcountincrease3p = 6;
    level.sms_citadel_67_mx_s.specialroundcountincrease4p = 7;
    level.sms_citadel_67_mx_s.specialroundmaxactive = 6;
    level.sms_citadel_67_mx_s.specialroundmaxactive2p = 10;
    level.sms_citadel_67_mx_s.specialroundmaxactive3p = 12;
    level.sms_citadel_67_mx_s.specialroundmaxactive4p = 14;
    level.sms_citadel_67_mx_s.specialroundmaxactiveincrease = 3;
    level.sms_citadel_67_mx_s.specialroundmaxactivesolo = 30;
    level.sms_citadel_67_mx_s.specialroundmaxactivecoop = 40;
    level.sms_citadel_67_mx_s.specialroundspawndelayoverride = 0;
    level.sms_citadel_67_mx_s.specialroundendafterround = 0;
    level.sms_citadel_67_mx_s.specialroundcooldownmin = 5;
    level.sms_citadel_67_mx_s.specialroundcooldownmax = 6;
    level.sms_citadel_67_mx_s.specialroundcoopcooldownmin = 5;
    level.sms_citadel_67_mx_s.specialroundcoopcooldownmax = 6;
    // The last one leaves Max Ammo.
    level.sms_citadel_67_mx_r = spawnstruct();
    level.sms_citadel_67_mx_r.var_139afd441e87e6ed = "powerup";
    level.sms_citadel_67_mx_r.var_b2be4df3a68d0ac2 = "full_ammo";
    level.sms_citadel_67_mx_s.var_a8539e9cfe22e658 = [ level.sms_citadel_67_mx_r ];
    if ( !isdefined( level.sms_citadel_67_mx.var_90e1d244c1410109 ) )
    {
        level.sms_citadel_67_mx.var_90e1d244c1410109 = [];
    }
    if ( !isdefined( level.sms_citadel_67_mx.var_90e1d244c1410109[ "shade_special_round" ] ) )
    {
        level.sms_citadel_67_mx.var_90e1d244c1410109[ "shade_special_round" ] = 0;
    }
    level.sms_citadel_67_mx_first = 5 + randomint( 2 );
    level.sms_citadel_67_mx.var_d6c662077fdf1d3f[ level.sms_citadel_67_mx_first ] = level.sms_citadel_67_mx_s;
}

// Where none of the map's places is for this kind nobody would come, and the round never end: those for
// ghouls are for it too then. (Dead Ops Arcade has neither, and a way of its own to bring anybody.)
function sms_citadel_67_mixed_ways()
{
    if ( !isdefined( level.spawner_zone_map ) )
    {
        return;
    }
    level.sms_citadel_67_mw_for = [];
    foreach ( list in level.spawner_zone_map )
    {
        foreach ( place in list )
        {
            if ( !isdefined( place.ai_subclasses ) )
            {
                continue;
            }
            if ( sms_citadel_67_mixed_in( place.ai_subclasses, level.sms_citadel_67_mx_round_of ) )
            {
                return;
            }
            if ( sms_citadel_67_mixed_in( place.ai_subclasses, "zombie_ghoul" ) )
            {
                level.sms_citadel_67_mw_for[ level.sms_citadel_67_mw_for.size ] = place;
            }
        }
    }
    foreach ( place in level.sms_citadel_67_mw_for )
    {
        place.ai_subclasses[ place.ai_subclasses.size ] = level.sms_citadel_67_mx_round_of;
    }
    sms_citadel_67_note( "special_rounds", level.sms_citadel_67_mw_for.size + " places for " + level.sms_citadel_67_mx_round_of );
}

function sms_citadel_67_mixed_in( kinds, kind )
{
    foreach ( one in kinds )
    {
        if ( one == kind )
        {
            return 1;
        }
    }
    return 0;
}

// A match that starts in a later round, or goes on in one, is past the first of them: the next one is set
// from where it is.
function sms_citadel_67_mixed_goes_on()
{
    level.sms_citadel_67_mx_now = sms_citadel_67_round_now();
    if ( level.sms_citadel_67_mx_now < 5 )
    {
        return;
    }
    for ( level.sms_citadel_67_mx_k = level.sms_citadel_67_mx_now; level.sms_citadel_67_mx_k < level.sms_citadel_67_mx_now + 40; level.sms_citadel_67_mx_k++ )
    {
        if ( isdefined( level.sms_citadel_67_mx.var_d6c662077fdf1d3f[ level.sms_citadel_67_mx_k ] ) )
        {
            level.sms_citadel_67_mx_none = 0;
            return;
        }
    }
    level.sms_citadel_67_mx_none++;
    if ( level.sms_citadel_67_mx_none > 5 )
    {
        level.sms_citadel_67_mx_none = 0;
        level.sms_citadel_67_mx.var_d6c662077fdf1d3f[ level.sms_citadel_67_mx_now + 5 + randomint( 2 ) ] = level.sms_citadel_67_mx_s;
    }
}

function sms_citadel_67_round_now()
{
    return isdefined( level.var_6781718da4f78d1c ) && isdefined( level.var_6781718da4f78d1c.roundnumber ) ? level.var_6781718da4f78d1c.roundnumber : 0;
}

// Words in the middle of everybody's screen.
function sms_citadel_67_say( words )
{
    if ( words == "" )
    {
        return;
    }
    for ( level.sms_citadel_67_sy = 0; level.sms_citadel_67_sy < level.players.size; level.sms_citadel_67_sy++ )
    {
        if ( isdefined( level.players[ level.sms_citadel_67_sy ] ) )
        {
            level.players[ level.sms_citadel_67_sy ] iprintlnbold( words );
        }
    }
}

// The guns a player has, without knives. (The game's own list of them is empty in this game.)
function sms_citadel_67_carries( player )
{
    level.sms_citadel_67_ca = [];
    for ( level.sms_citadel_67_ca_k = 0; isdefined( player.primaryinventory ) && level.sms_citadel_67_ca_k < player.primaryinventory.size; level.sms_citadel_67_ca_k++ )
    {
        level.sms_citadel_67_ca_one = player.primaryinventory[ level.sms_citadel_67_ca_k ];
        if ( isdefined( level.sms_citadel_67_ca_one ) && !isnullweapon( level.sms_citadel_67_ca_one ) && isdefined( level.sms_citadel_67_ca_one.basename ) && !issubstr( level.sms_citadel_67_ca_one.basename, "_me_" ) )
        {
            level.sms_citadel_67_ca[ level.sms_citadel_67_ca.size ] = level.sms_citadel_67_ca_one;
        }
    }
    return level.sms_citadel_67_ca;
}

