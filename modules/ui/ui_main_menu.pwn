#if defined _NEWLAB_UI_MAIN_MENU_INCLUDED
    #endinput
#endif
#define _NEWLAB_UI_MAIN_MENU_INCLUDED

#define PRESSED(%0) (((newkeys & (%0)) == (%0)) && ((oldkeys & (%0)) != (%0)))

#define E_MENU_CATEGORY: __TAG(E_MENU_CATEGORY):
enum E_MENU_CATEGORY:__E_MENU_CATEGORY
{
    MENU_CAT_CHARACTER = 0,
    MENU_CAT_INVENTORY,
    MENU_CAT_VEHICLE,
    MENU_CAT_HOUSE,
    MENU_CAT_PHONE,
    MENU_CAT_BANK,
    MENU_CAT_MARKET,
    MENU_CAT_STATS,
    MENU_CAT_SETTINGS,
    MENU_CAT_COUNT
}

enum E_MENU_ENTRY
{
    menu_entry_label[64],
    menu_entry_description[96],
    menu_entry_category,
    menu_entry_enabled
}

enum E_MENU_PLAYER
{
    bool:menu_open,
    menu_category,
    menu_page,
    menu_nav_stack[MAIN_MENU_NAV_DEPTH],
    menu_nav_depth,
    menu_pending_action[48]
}
new MenuPlayer[MAX_PLAYERS][E_MENU_PLAYER];
new PlayerText:MenuHudButton[MAX_PLAYERS] = {PlayerText:INVALID_TEXT_DRAW, ...};

static MenuRegistry[MAIN_MENU_MAX_ENTRIES][E_MENU_ENTRY];
static MenuRegistryCount;

static const MenuCategoryTitle[MENU_CAT_COUNT][] =
{
    "ตัวละคร",
    "กระเป๋าสัมภาระ",
    "รถของคุณ",
    "บ้าน",
    "โทรศัพท์",
    "ธนาคาร",
    "ตลาดกลาง",
    "สถิติ",
    "ตั้งค่า"
};

static const MenuCategoryIcon[MENU_CAT_COUNT][] =
{
    "👤",
    "🎒",
    "🚗",
    "🏠",
    "📱",
    "🏦",
    "🛒",
    "📊",
    "⚙"
};

static const MenuSubLabels[MENU_CAT_COUNT][12][64] =
{
    {"ดูข้อมูลตัวละคร", "ดูวันเกิด", "ดูสถานะ", "ดูใบอนุญาต", "ดูชื่อเสียง (เร็วๆ นี้)", "", "", "", "", "", "", ""},
    {"กระเป๋าสัมภาระ", "ใช้ไอเทม", "ทิ้งไอเทม", "ข้อมูลไอเทม", "", "", "", "", "", "", "", ""},
    {"รถที่เป็นเจ้าของ", "ข้อมูลรถ", "ที่เก็บของรถ", "กุญแจรถ", "ประกันรถ", "ทะเบียนรถ", "", "", "", "", "", ""},
    {"บ้านที่เป็นเจ้าของ", "อพาร์ตเมนต์", "ที่เก็บของ", "ข้อมูลบ้าน", "ค่าเช่า", "ค่าสาธารณูปโภค", "", "", "", "", "", ""},
    {"รายชื่อ", "ข้อความ SMS", "โทร", "ตลาด", "ธนาคาร", "GPS", "ข่าว", "แอปพลิเคชัน", "", "", "", ""},
    {"ฝากเงิน", "ถอนเงิน", "โอนเงิน", "ประวัติ", "ยอดเงิน", "ข้อมูล ATM", "", "", "", "", "", ""},
    {"ตลาดกลาง", "ซื้อ", "ขาย", "ค้นหา", "หมวดหมู่", "", "", "", "", "", "", ""},
    {"เวลาเล่น", "เงิน", "ระยะทางที่เดินทาง", "ไอเทม", "ยานพาหนะ", "สถิติตัวละคร", "", "", "", "", "", ""},
    {"ภาษา", "เสียง", "การแจ้งเตือน", "การควบคุม", "หน้าตา UI", "", "", "", "", "", "", ""}
};

static const MenuSubDescriptions[MENU_CAT_COUNT][12][96] =
{
    {"ชื่อ นามสกุล เพศ และข้อมูลบัญชี", "วันเกิดที่ลงทะเบียน", "สุขภาพ ความหิว ความกระหาย", "ใบขับขี่และใบอนุญาตอื่นๆ", "ระบบชื่อเสียงจะเปิดในอนาคต", "", "", "", "", "", "", ""},
    {"ดูและจัดการไอเทมทั้งหมด", "ใช้ไอเทมจากกระเป๋า", "ทิ้งไอเทมลงพื้น", "รายละเอียดไอเทม", "", "", "", "", "", "", "", ""},
    {"รายการรถทั้งหมดของคุณ", "สภาพ น้ำมัน ทะเบียน", "เข้าถึงที่เก็บของในรถ", "จัดการกุญแจรถ", "สถานะประกันภัย", "ทะเบียนและภาษีรถ", "", "", "", "", "", ""},
    {"บ้านที่คุณเป็นเจ้าของ", "ห้องเช่าและอพาร์ตเมนต์", "เข้าถึงที่เก็บของในบ้าน", "รายละเอียดบ้าน", "ชำระค่าเช่า", "ค่าน้ำ ค่าไฟ ค่าอินเทอร์เน็ต", "", "", "", "", "", ""},
    {"รายชื่อผู้ติดต่อ", "ข้อความที่ได้รับและส่ง", "โทรออกและรับสาย", "ตลาดซื้อขายในโทรศัพท์", "แอปธนาคารมือถือ", "นำทางไปยังจุดหมาย", "ข่าวสารในเมือง", "แอปพลิเคชันอื่นๆ", "", "", "", ""},
    {"ฝากเงินเข้าบัญชี", "ถอนเงินจากบัญชี", "โอนเงินให้ผู้เล่นอื่น", "ประวัติธุรกรรม", "ยอดเงินสดและธนาคาร", "ค้นหา ATM ใกล้เคียง", "", "", "", "", "", ""},
    {"ดูสินค้าทั้งหมดในตลาด", "ซื้อสินค้าจากผู้เล่น", "ลงขายสินค้า", "ค้นหาสินค้า", "เลือกดูตามหมวดหมู่", "", "", "", "", "", "", ""},
    {"เวลาที่เล่นสะสม", "เงินสดและธนาคาร", "ระยะทางที่เดินทางทั้งหมด", "จำนวนไอเทมที่มี", "จำนวนยานพาหนะ", "สถิติโดยรวมของตัวละคร", "", "", "", "", "", ""},
    {"เปลี่ยนภาษา (ไทย)", "ปรับเสียงและเพลง", "ตั้งค่าการแจ้งเตือน", "ปรับปุ่มควบคุม", "ปรับหน้าตา UI", "", "", "", "", "", "", ""}
};

static MenuSubCount[MENU_CAT_COUNT];

stock MainMenu_Register(E_MENU_CATEGORY:category, const label[], const description[])
{
    if (MenuRegistryCount >= MAIN_MENU_MAX_ENTRIES) return 0;
    format(MenuRegistry[MenuRegistryCount][menu_entry_label], 64, "%s", label);
    format(MenuRegistry[MenuRegistryCount][menu_entry_description], 96, "%s", description);
    MenuRegistry[MenuRegistryCount][menu_entry_category] = _:category;
    MenuRegistry[MenuRegistryCount][menu_entry_enabled] = 1;
    MenuRegistryCount++;
    return 1;
}

stock MainMenu_ResetPlayer(playerid)
{
    MenuPlayer[playerid][menu_open] = false;
    MenuPlayer[playerid][menu_category] = -1;
    MenuPlayer[playerid][menu_page] = 0;
    MenuPlayer[playerid][menu_nav_depth] = 0;
    MenuPlayer[playerid][menu_pending_action][0] = '\0';
    for (new i; i < MAIN_MENU_NAV_DEPTH; i++) MenuPlayer[playerid][menu_nav_stack][i] = -1;
}

stock bool:MainMenu_CanOpen(playerid)
{
    if (!Account[playerid][account_authenticated]) return false;
    if (!Character[playerid][character_created]) return false;
    if (GetPlayerState(playerid) == PLAYER_STATE_WASTED) return false;
    return true;
}

stock MainMenu_CountSubItems(E_MENU_CATEGORY:category)
{
    new count;
    for (new i; i < 12; i++)
    {
        if (MenuSubLabels[category][i][0]) count++;
    }
    return count;
}

stock MainMenu_BuildListBody(playerid, E_MENU_CATEGORY:category, page, body[], size)
{
    body[0] = '\0';
    new total = MainMenu_CountSubItems(category);
    new start = page * MAIN_MENU_ITEMS_PER_PAGE;
    new end = start + MAIN_MENU_ITEMS_PER_PAGE;
    if (end > total) end = total;

    new line[160];
    for (new i = start; i < end; i++)
    {
        format(line, sizeof line, "%s\n", MenuSubLabels[category][i]);
        strcat(body, line, size);
    }
    if (end < total) strcat(body, "» หน้าถัดไป\n", size);
    if (page > 0) strcat(body, "« หน้าก่อนหน้า\n", size);
    #pragma unused playerid
}

stock MainMenu_BuildMainBody(page, body[], size)
{
    body[0] = '\0';
    new total = MenuRegistryCount;
    new start = page * MAIN_MENU_ITEMS_PER_PAGE;
    new end = start + MAIN_MENU_ITEMS_PER_PAGE;
    if (end > total) end = total;

    new line[128];
    for (new i = start; i < end; i++)
    {
        new E_MENU_CATEGORY:category = E_MENU_CATEGORY:MenuRegistry[i][menu_entry_category];
        format(line, sizeof line, "%s %s\n", MenuCategoryIcon[category], MenuRegistry[i][menu_entry_label]);
        strcat(body, line, size);
    }
    if (end < total) strcat(body, "» หน้าถัดไป\n", size);
    if (page > 0) strcat(body, "« หน้าก่อนหน้า\n", size);
}

stock MainMenu_GetSubItemIndex(E_MENU_CATEGORY:category, page, listitem, &itemindex)
{
    new total = MainMenu_CountSubItems(category);
    new start = page * MAIN_MENU_ITEMS_PER_PAGE;
    new end = start + MAIN_MENU_ITEMS_PER_PAGE;
    if (end > total) end = total;
    new slot_count = end - start;
    new has_next = (end < total);
    new has_prev = (page > 0);

    if (has_next && listitem == slot_count) return 2;
    if (has_prev && listitem == slot_count + (has_next ? 1 : 0)) return 1;
    if (listitem >= 0 && listitem < slot_count)
    {
        itemindex = start + listitem;
        return 0;
    }
    return -1;
}

stock MainMenu_GetMainItemIndex(page, listitem, &itemindex)
{
    new total = MenuRegistryCount;
    new start = page * MAIN_MENU_ITEMS_PER_PAGE;
    new end = start + MAIN_MENU_ITEMS_PER_PAGE;
    if (end > total) end = total;
    new slot_count = end - start;
    new has_next = (end < total);
    new has_prev = (page > 0);

    if (has_next && listitem == slot_count) return 2;
    if (has_prev && listitem == slot_count + (has_next ? 1 : 0)) return 1;
    if (listitem >= 0 && listitem < slot_count)
    {
        itemindex = start + listitem;
        return 0;
    }
    return -1;
}

stock MainMenu_PushNav(playerid, category, page)
{
    if (MenuPlayer[playerid][menu_nav_depth] >= MAIN_MENU_NAV_DEPTH) return 0;
    MenuPlayer[playerid][menu_nav_stack][MenuPlayer[playerid][menu_nav_depth]] = category;
    MenuPlayer[playerid][menu_nav_depth]++;
    MenuPlayer[playerid][menu_page] = page;
    return 1;
}

stock MainMenu_ShowCharacterInfo(playerid)
{
    new gender[8], info[512];
    format(gender, sizeof gender, "%s", Character[playerid][character_gender] == 0 ? "ชาย" : "หญิง");
    format(info, sizeof info,
        "ชื่อ: %s %s\nเพศ: %s\nวันเกิด: %s\nSkin: %d\n\nบัญชี: %s",
        Character[playerid][character_first_name],
        Character[playerid][character_last_name],
        gender,
        Character[playerid][character_birthday],
        Character[playerid][character_skin],
        Account[playerid][account_username]);
    ShowPlayerDialog(playerid, DIALOG_MENU_INFO, DIALOG_STYLE_MSGBOX,
        "👤 ข้อมูลตัวละคร", info, "ตกลง", "ย้อนกลับ");
}

stock MainMenu_ShowBirthdayInfo(playerid)
{
    new info[128];
    format(info, sizeof info, "วันเกิดของคุณ:\n\n%s\n\nรูปแบบ DD/MM/YYYY", Character[playerid][character_birthday]);
    ShowPlayerDialog(playerid, DIALOG_MENU_INFO, DIALOG_STYLE_MSGBOX,
        "👤 วันเกิด", info, "ตกลง", "ย้อนกลับ");
}

stock MainMenu_ShowComingSoon(playerid, const title[], const description[])
{
    new info[256];
    format(info, sizeof info, "%s\n\n%s\n\nระบบนี้กำลังพัฒนา\nจะเปิดใช้งานเร็วๆ นี้", title, description);
    ShowPlayerDialog(playerid, DIALOG_MENU_INFO, DIALOG_STYLE_MSGBOX,
        "NEWLAB LIVING CITY", info, "ตกลง", "ย้อนกลับ");
}

stock MainMenu_HandleSubAction(playerid, E_MENU_CATEGORY:category, itemindex)
{
    if (category == MENU_CAT_CHARACTER)
    {
        switch (itemindex)
        {
            case 0: MainMenu_ShowCharacterInfo(playerid);
            case 1: MainMenu_ShowBirthdayInfo(playerid);
            default: MainMenu_ShowComingSoon(playerid, MenuSubLabels[category][itemindex], MenuSubDescriptions[category][itemindex]);
        }
        return 1;
    }
    MainMenu_ShowComingSoon(playerid, MenuSubLabels[category][itemindex], MenuSubDescriptions[category][itemindex]);
    return 1;
}

stock MainMenu_ShowSub(playerid, E_MENU_CATEGORY:category, page = 0)
{
    new body[1024], title[64];
    format(title, sizeof title, "%s %s", MenuCategoryIcon[category], MenuCategoryTitle[category]);
    MainMenu_BuildListBody(playerid, category, page, body, sizeof body);
    MenuPlayer[playerid][menu_open] = true;
    MenuPlayer[playerid][menu_category] = _:category;
    MenuPlayer[playerid][menu_page] = page;
    CancelSelectTextDraw(playerid);
    ShowPlayerDialog(playerid, DIALOG_MENU_SUB, DIALOG_STYLE_LIST, title, body, "เลือก", "ย้อนกลับ");
}

stock MainMenu_ShowMain(playerid, page = 0)
{
    new body[1024];
    MainMenu_BuildMainBody(page, body, sizeof body);
    MenuPlayer[playerid][menu_open] = true;
    MenuPlayer[playerid][menu_category] = -1;
    MenuPlayer[playerid][menu_page] = page;
    CancelSelectTextDraw(playerid);
    ShowPlayerDialog(playerid, DIALOG_MAIN_MENU, DIALOG_STYLE_LIST,
        "NEWLAB LIVING CITY | เมนูหลัก", body, "เลือก", "ปิด");
}

stock MainMenu_Open(playerid)
{
    if (!MainMenu_CanOpen(playerid))
    {
        SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู");
        return 0;
    }
    MenuPlayer[playerid][menu_nav_depth] = 0;
    MainMenu_ShowMain(playerid, 0);
    return 1;
}

stock MainMenu_OpenCategory(playerid, E_MENU_CATEGORY:category)
{
    if (!MainMenu_CanOpen(playerid)) return 0;
    if (_:category < 0 || _:category >= MENU_CAT_COUNT) return 0;
    MenuPlayer[playerid][menu_nav_depth] = 0;
    MainMenu_ShowSub(playerid, category, 0);
    return 1;
}

stock MainMenu_Close(playerid)
{
    MenuPlayer[playerid][menu_open] = false;
    MenuPlayer[playerid][menu_category] = -1;
    MenuPlayer[playerid][menu_page] = 0;
    CancelSelectTextDraw(playerid);
    return 1;
}

stock MainMenu_CreateHudButton(playerid)
{
    if (MenuHudButton[playerid] != PlayerText:INVALID_TEXT_DRAW) PlayerTextDrawDestroy(playerid, MenuHudButton[playerid]);
    MenuHudButton[playerid] = CreatePlayerTextDraw(playerid, 548.0, 380.0, "~w~F ~n~~y~MENU");
    PlayerTextDrawFont(playerid, MenuHudButton[playerid], TEXT_DRAW_FONT_2);
    PlayerTextDrawLetterSize(playerid, MenuHudButton[playerid], 0.280, 1.400);
    PlayerTextDrawTextSize(playerid, MenuHudButton[playerid], 640.0, 40.0);
    PlayerTextDrawAlignment(playerid, MenuHudButton[playerid], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, MenuHudButton[playerid], 0xFFFFFFFF);
    PlayerTextDrawBoxColour(playerid, MenuHudButton[playerid], 0xCC2196F3AA);
    PlayerTextDrawUseBox(playerid, MenuHudButton[playerid], true);
    PlayerTextDrawSetShadow(playerid, MenuHudButton[playerid], 0);
    PlayerTextDrawSetOutline(playerid, MenuHudButton[playerid], 1);
    PlayerTextDrawBackgroundColour(playerid, MenuHudButton[playerid], 0x00000000);
    PlayerTextDrawSetProportional(playerid, MenuHudButton[playerid], true);
    PlayerTextDrawSetSelectable(playerid, MenuHudButton[playerid], true);
}

stock MainMenu_ShowHudButton(playerid)
{
    if (!MainMenu_CanOpen(playerid)) return 0;
    if (MenuHudButton[playerid] == PlayerText:INVALID_TEXT_DRAW) MainMenu_CreateHudButton(playerid);
    PlayerTextDrawShow(playerid, MenuHudButton[playerid]);
    SelectTextDraw(playerid, 0xFFFFFFFF);
    return 1;
}

stock MainMenu_HideHudButton(playerid)
{
    if (MenuHudButton[playerid] != PlayerText:INVALID_TEXT_DRAW)
        PlayerTextDrawHide(playerid, MenuHudButton[playerid]);
    CancelSelectTextDraw(playerid);
    return 1;
}

MainMenu_Init()
{
    MenuRegistryCount = 0;
    for (new c = 0; c < MENU_CAT_COUNT; c++)
    {
        new E_MENU_CATEGORY:cat = E_MENU_CATEGORY:c;
        MenuSubCount[c] = MainMenu_CountSubItems(cat);
        MainMenu_Register(cat, MenuCategoryTitle[c], MenuCategoryTitle[c]);
    }
    print("NEWLAB: Main Menu registry loaded.");
}

MainMenu_Load(playerid)
{
    MainMenu_ResetPlayer(playerid);
    MenuHudButton[playerid] = PlayerText:INVALID_TEXT_DRAW;
}

MainMenu_Destroy(playerid)
{
    if (MenuHudButton[playerid] != PlayerText:INVALID_TEXT_DRAW)
    {
        PlayerTextDrawDestroy(playerid, MenuHudButton[playerid]);
        MenuHudButton[playerid] = PlayerText:INVALID_TEXT_DRAW;
    }
    MainMenu_ResetPlayer(playerid);
}

stock MainMenu_HandleDialog(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused inputtext
    switch (dialogid)
    {
        case DIALOG_MAIN_MENU:
        {
            if (!response)
            {
                MainMenu_Close(playerid);
                MainMenu_ShowHudButton(playerid);
                return 1;
            }
            new itemindex, nav = MainMenu_GetMainItemIndex(MenuPlayer[playerid][menu_page], listitem, itemindex);
            if (nav == 1) return MainMenu_ShowMain(playerid, MenuPlayer[playerid][menu_page] - 1);
            if (nav == 2) return MainMenu_ShowMain(playerid, MenuPlayer[playerid][menu_page] + 1);
            if (nav != 0) return 1;
            new E_MENU_CATEGORY:category = E_MENU_CATEGORY:MenuRegistry[itemindex][menu_entry_category];
            MainMenu_ShowSub(playerid, category, 0);
        }
        case DIALOG_MENU_SUB:
        {
            if (!response)
            {
                if (MenuPlayer[playerid][menu_nav_depth] > 0)
                {
                    MenuPlayer[playerid][menu_nav_depth]--;
                    new E_MENU_CATEGORY:prev = E_MENU_CATEGORY:MenuPlayer[playerid][menu_nav_stack][MenuPlayer[playerid][menu_nav_depth]];
                    return MainMenu_ShowSub(playerid, prev, MenuPlayer[playerid][menu_page]);
                }
                return MainMenu_ShowMain(playerid, 0);
            }
            new E_MENU_CATEGORY:category = E_MENU_CATEGORY:MenuPlayer[playerid][menu_category];
            new subindex, nav = MainMenu_GetSubItemIndex(category, MenuPlayer[playerid][menu_page], listitem, subindex);
            if (nav == 1) return MainMenu_ShowSub(playerid, category, MenuPlayer[playerid][menu_page] - 1);
            if (nav == 2) return MainMenu_ShowSub(playerid, category, MenuPlayer[playerid][menu_page] + 1);
            if (nav != 0) return 1;
            MainMenu_HandleSubAction(playerid, category, subindex);
        }
        case DIALOG_MENU_INFO:
        {
            new category_id = MenuPlayer[playerid][menu_category];
            if (category_id >= 0) MainMenu_ShowSub(playerid, E_MENU_CATEGORY:category_id, MenuPlayer[playerid][menu_page]);
            else MainMenu_ShowMain(playerid, 0);
        }
        case DIALOG_MENU_CONFIRM:
        {
            if (!response)
            {
                new E_MENU_CATEGORY:category = E_MENU_CATEGORY:MenuPlayer[playerid][menu_category];
                return MainMenu_ShowSub(playerid, category, MenuPlayer[playerid][menu_page]);
            }
            SendClientMessage(playerid, 0x81C784FF, "ดำเนินการสำเร็จ (ตัวอย่าง)");
            MainMenu_ShowHudButton(playerid);
        }
        default: return 0;
    }
    MainMenu_ShowHudButton(playerid);
    return 1;
}

stock MainMenu_OnKeyPress(playerid, KEY:newkeys, KEY:oldkeys)
{
    if (!MainMenu_CanOpen(playerid)) return 0;
    if (PRESSED(KEY_YES) || PRESSED(KEY_ACTION))
    {
        if (MenuPlayer[playerid][menu_open]) return 0;
        MainMenu_Open(playerid);
        return 1;
    }
    return 0;
}

stock MainMenu_OnClickTextDraw(playerid, PlayerText:playertextid)
{
    if (playertextid == MenuHudButton[playerid])
    {
        MainMenu_Open(playerid);
        return 1;
    }
    return 0;
}

stock MainMenu_TryCommand(playerid, cmdtext[])
{
    if (!strcmp(cmdtext, "/menu", true) || !strcmp(cmdtext, "/เมนู", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_Open(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/ตัวละคร", true) || !strcmp(cmdtext, "/character", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_OpenCategory(playerid, MENU_CAT_CHARACTER);
        return 1;
    }
    if (!strcmp(cmdtext, "/กระเป๋า", true) || !strcmp(cmdtext, "/inventory", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_OpenCategory(playerid, MENU_CAT_INVENTORY);
        return 1;
    }
    if (!strcmp(cmdtext, "/รถ", true) || !strcmp(cmdtext, "/vehicle", true) || !strcmp(cmdtext, "/vehicles", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_OpenCategory(playerid, MENU_CAT_VEHICLE);
        return 1;
    }
    if (!strcmp(cmdtext, "/บ้าน", true) || !strcmp(cmdtext, "/house", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_OpenCategory(playerid, MENU_CAT_HOUSE);
        return 1;
    }
    if (!strcmp(cmdtext, "/โทรศัพท์", true) || !strcmp(cmdtext, "/phone", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_OpenCategory(playerid, MENU_CAT_PHONE);
        return 1;
    }
    if (!strcmp(cmdtext, "/ธนาคาร", true) || !strcmp(cmdtext, "/bank", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_OpenCategory(playerid, MENU_CAT_BANK);
        return 1;
    }
    if (!strcmp(cmdtext, "/ตลาด", true) || !strcmp(cmdtext, "/market", true) || !strcmp(cmdtext, "/marketplace", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_OpenCategory(playerid, MENU_CAT_MARKET);
        return 1;
    }
    if (!strcmp(cmdtext, "/สถิติ", true) || !strcmp(cmdtext, "/stats", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_OpenCategory(playerid, MENU_CAT_STATS);
        return 1;
    }
    if (!strcmp(cmdtext, "/ตั้งค่า", true) || !strcmp(cmdtext, "/settings", true))
    {
        if (!MainMenu_CanOpen(playerid)) { SendClientMessage(playerid, 0xFFB74DFF, "กรุณาเข้าสู่ระบบและสร้างตัวละครก่อนเปิดเมนู"); return 1; }
        MainMenu_OpenCategory(playerid, MENU_CAT_SETTINGS);
        return 1;
    }
    return 0;
}

stock MainMenu_HandleCommand(playerid, cmdtext[])
{
    return MainMenu_TryCommand(playerid, cmdtext);
}

stock MainMenu_OnSpawn(playerid)
{
    SetTimerEx("MainMenu_DelayedHudShow", 1500, false, "d", playerid);
    SendClientMessage(playerid, 0x58C7FFFF, "กด ~y~F~w~ (ปุ่มเมนู) หรือ ~y~/menu~w~ เพื่อเปิดเมนูหลัก");
    return 1;
}

forward MainMenu_DelayedHudShow(playerid);
public MainMenu_DelayedHudShow(playerid)
{
    if (!IsPlayerConnected(playerid)) return 0;
    MainMenu_ShowHudButton(playerid);
    return 1;
}

forward MainMenu_RegisterModule(E_MENU_CATEGORY:category, const label[], const description[]);
public MainMenu_RegisterModule(E_MENU_CATEGORY:category, const label[], const description[])
{
    for (new i; i < MenuRegistryCount; i++)
    {
        if (MenuRegistry[i][menu_entry_category] == _:category)
        {
            format(MenuRegistry[i][menu_entry_label], 64, "%s", label);
            format(MenuRegistry[i][menu_entry_description], 96, "%s", description);
            return 1;
        }
    }
    return MainMenu_Register(category, label, description);
}
