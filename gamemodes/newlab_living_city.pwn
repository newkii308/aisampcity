#include <open.mp>

#include "../modules/database/mysql_connection.pwn"
#include "../modules/ui/ui_dialog.pwn"
#include "../modules/account/account_bootstrap.pwn"
#include "../modules/character/character_creation.pwn"
#include "../modules/ui/ui_main_menu.pwn"

main() {}

public OnGameModeInit()
{
    SetGameModeText("NEWLAB LIVING CITY");
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    UsePlayerPedAnims();
    Database_Init();
    Account_Init();
    Character_Init();
    UI_Init();
    print("NEWLAB LIVING CITY: bootstrap loaded");
    return 1;
}

public OnGameModeExit()
{
    Database_Destroy();
    return 1;
}

public OnPlayerConnect(playerid)
{
    Account_Load(playerid);
    Character_Load(playerid);
    UI_Load(playerid);
    SendClientMessage(playerid, 0x58C7FFFF, "ยินดีต้อนรับสู่ NEWLAB LIVING CITY");
    Account_BeginAuth(playerid);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    Account_Save(playerid);
    Character_Save(playerid);
    UI_Destroy(playerid);
    Account_Destroy(playerid);
    Character_Destroy(playerid);
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    SetPlayerPos(playerid, 1478.12, -1740.18, 13.55);
    SetPlayerCameraPos(playerid, 1484.12, -1748.18, 16.55);
    SetPlayerCameraLookAt(playerid, 1478.12, -1740.18, 13.55);
    return 1;
}

public OnPlayerRequestSpawn(playerid)
{
    return Character_CanSpawn(playerid);
}

public OnPlayerSpawn(playerid)
{
    Character_SpawnAtCentralPlaza(playerid);
    MainMenu_OnSpawn(playerid);
    return 1;
}

public OnPlayerKeyStateChange(playerid, KEY:newkeys, KEY:oldkeys)
{
    MainMenu_OnKeyPress(playerid, newkeys, oldkeys);
    return 1;
}

public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if (MainMenu_OnClickTextDraw(playerid, playertextid)) return 1;
    return 0;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (MainMenu_HandleCommand(playerid, cmdtext)) return 1;
    return 0;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (MainMenu_HandleDialog(playerid, dialogid, response, listitem, inputtext)) return 1;
    if (Account_HandleDialog(playerid, dialogid, response, listitem, inputtext)) return 1;
    if (Character_HandleDialog(playerid, dialogid, response, listitem, inputtext)) return 1;
    return 0;
}
