#if defined _NEWLAB_UI_DIALOG_INCLUDED
    #endinput
#endif
#define _NEWLAB_UI_DIALOG_INCLUDED

#define DIALOG_MAIN_MENU (1000)
#define DIALOG_MENU_SUB (1001)
#define DIALOG_MENU_CONFIRM (1002)
#define DIALOG_MENU_INFO (1003)

#define MAIN_MENU_ITEMS_PER_PAGE (8)
#define MAIN_MENU_MAX_ENTRIES (32)
#define MAIN_MENU_NAV_DEPTH (8)

#define PTDRAW_MENU_BUTTON (50)

forward MainMenu_Init();
forward MainMenu_Load(playerid);
forward MainMenu_Destroy(playerid);
forward MainMenu_HandleDialog(playerid, dialogid, response, listitem, inputtext[]);
forward MainMenu_Open(playerid);
forward MainMenu_OnKeyPress(playerid, KEY:newkeys, KEY:oldkeys);
forward MainMenu_OnClickTextDraw(playerid, PlayerText:playertextid);
forward MainMenu_HandleCommand(playerid, cmdtext[]);
forward MainMenu_OnSpawn(playerid);

UI_Init()
{
    MainMenu_Init();
}

UI_Load(playerid)
{
    MainMenu_Load(playerid);
    return playerid;
}

UI_Save(playerid) { return playerid; }

UI_Destroy(playerid)
{
    MainMenu_Destroy(playerid);
    return playerid;
}

UI_Update(playerid) { return playerid; }
