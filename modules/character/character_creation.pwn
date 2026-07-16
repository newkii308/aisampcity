#if defined _NEWLAB_CHARACTER_INCLUDED
    #endinput
#endif
#define _NEWLAB_CHARACTER_INCLUDED

#define DIALOG_GENDER (1100)
#define DIALOG_FIRST_NAME (1101)
#define DIALOG_LAST_NAME (1102)
#define DIALOG_BIRTHDAY (1103)

enum E_CHARACTER_STATE
{
    bool:character_created,
    character_id,
    character_gender,
    character_first_name[24],
    character_last_name[24],
    character_birthday[11],
    character_skin
}
new Character[MAX_PLAYERS][E_CHARACTER_STATE];

Character_Init() {}
Character_Load(playerid)
{
    Character[playerid][character_created] = false;
    Character[playerid][character_id] = 0;
}
Character_Save(playerid) { return playerid; }
Character_Destroy(playerid) { Character[playerid][character_created] = false; }
Character_Update(playerid) { return playerid; }

public Character_BeginCreation(playerid)
{
    ShowPlayerDialog(playerid, DIALOG_GENDER, DIALOG_STYLE_LIST, "สร้างตัวละคร | เพศ",
        "ชาย\nหญิง", "เลือก", "ยกเลิก");
}

public Character_TryLoad(playerid)
{
    new query[128];
    mysql_format(g_database, query, sizeof query, "SELECT id,first_name,last_name,gender,birthday,skin FROM characters WHERE account_id=%d LIMIT 1", Account[playerid][account_id]);
    mysql_tquery(g_database, query, "OnCharacterLoaded", "d", playerid);
}

stock Character_CanSpawn(playerid)
{
    if (!Character[playerid][character_created])
    {
        SendClientMessage(playerid, 0xFFB74DFF, "กรุณาสร้างตัวละครให้เสร็จก่อนเข้าสู่เมือง");
        return 0;
    }
    return 1;
}

stock Character_SpawnAtCentralPlaza(playerid)
{
    if (!Character[playerid][character_created]) return 0;
    SetPlayerPos(playerid, 1481.14, -1738.38, 13.55);
    SetPlayerFacingAngle(playerid, 0.0);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerSkin(playerid, Character[playerid][character_skin]);
    SendClientMessage(playerid, 0x81C784FF, "คุณมาถึง NEWLAB Central Plaza แล้ว");
    return 1;
}

stock bool:Character_IsValidBirthday(const value[])
{
    if (strlen(value) != 10 || value[2] != '/' || value[5] != '/') return false;
    new day = (value[0] - '0') * 10 + (value[1] - '0');
    new month = (value[3] - '0') * 10 + (value[4] - '0');
    new year = (value[6] - '0') * 1000 + (value[7] - '0') * 100 + (value[8] - '0') * 10 + (value[9] - '0');
    return (day >= 1 && day <= 31 && month >= 1 && month <= 12 && year >= 1900 && year <= 2010);
}

stock Character_FormatBirthdayForMySQL(const input[], output[], size)
{
    format(output, size, "%.4s-%.2s-%.2s", input[6], input[3], input[0]);
}

stock Character_HandleDialog(playerid, dialogid, response, listitem, inputtext[])
{
    switch (dialogid)
    {
        case DIALOG_GENDER:
        {
            if (!response) return Account_BeginAuth(playerid);
            Character[playerid][character_gender] = listitem;
            ShowPlayerDialog(playerid, DIALOG_FIRST_NAME, DIALOG_STYLE_INPUT, "สร้างตัวละคร | ชื่อ",
                "กรอกชื่อจริงภาษาอังกฤษ (2-23 ตัวอักษร)", "ถัดไป", "ย้อนกลับ");
        }
        case DIALOG_FIRST_NAME:
        {
            if (!response) return Character_BeginCreation(playerid);
            if (strlen(inputtext) < 2 || strlen(inputtext) > 23)
                return ShowPlayerDialog(playerid, DIALOG_FIRST_NAME, DIALOG_STYLE_INPUT, "ข้อมูลไม่ถูกต้อง", "ชื่อต้องมี 2-23 ตัวอักษร", "ลองอีกครั้ง", "ย้อนกลับ");
            format(Character[playerid][character_first_name], 24, "%s", inputtext);
            ShowPlayerDialog(playerid, DIALOG_LAST_NAME, DIALOG_STYLE_INPUT, "สร้างตัวละคร | นามสกุล",
                "กรอกนามสกุลภาษาอังกฤษ (2-23 ตัวอักษร)", "ถัดไป", "ย้อนกลับ");
        }
        case DIALOG_LAST_NAME:
        {
            if (!response) return ShowPlayerDialog(playerid, DIALOG_FIRST_NAME, DIALOG_STYLE_INPUT, "สร้างตัวละคร | ชื่อ", "กรอกชื่อจริงภาษาอังกฤษ", "ถัดไป", "ย้อนกลับ");
            if (strlen(inputtext) < 2 || strlen(inputtext) > 23)
                return ShowPlayerDialog(playerid, DIALOG_LAST_NAME, DIALOG_STYLE_INPUT, "ข้อมูลไม่ถูกต้อง", "นามสกุลต้องมี 2-23 ตัวอักษร", "ลองอีกครั้ง", "ย้อนกลับ");
            format(Character[playerid][character_last_name], 24, "%s", inputtext);
            ShowPlayerDialog(playerid, DIALOG_BIRTHDAY, DIALOG_STYLE_INPUT, "สร้างตัวละคร | วันเกิด",
                "กรอกเป็น DD/MM/YYYY (ปี ค.ศ. 1900-2010)", "ยืนยัน", "ย้อนกลับ");
        }
        case DIALOG_BIRTHDAY:
        {
            if (!response) return ShowPlayerDialog(playerid, DIALOG_LAST_NAME, DIALOG_STYLE_INPUT, "สร้างตัวละคร | นามสกุล", "กรอกนามสกุลภาษาอังกฤษ", "ถัดไป", "ย้อนกลับ");
            if (!Character_IsValidBirthday(inputtext))
                return ShowPlayerDialog(playerid, DIALOG_BIRTHDAY, DIALOG_STYLE_INPUT, "ข้อมูลไม่ถูกต้อง", "ใช้รูปแบบ DD/MM/YYYY และอายุต้องไม่น้อยกว่า 16 ปี", "ลองอีกครั้ง", "ย้อนกลับ");
            format(Character[playerid][character_birthday], 11, "%s", inputtext);
            Character[playerid][character_skin] = Character[playerid][character_gender] == 0 ? 60 : 12;
            new mysql_birthday[11];
            Character_FormatBirthdayForMySQL(Character[playerid][character_birthday], mysql_birthday, sizeof mysql_birthday);
            new query[512];
            mysql_format(g_database, query, sizeof query,
                "INSERT INTO characters (account_id,first_name,last_name,gender,birthday,skin) VALUES (%d,'%e','%e',%d,'%e',%d)",
                Account[playerid][account_id],
                Character[playerid][character_first_name],
                Character[playerid][character_last_name],
                Character[playerid][character_gender],
                mysql_birthday,
                Character[playerid][character_skin]);
            mysql_tquery(g_database, query, "OnCharacterCreated", "d", playerid);
        }
    }
    return 1;
}

forward OnCharacterLoaded(playerid);
public OnCharacterLoaded(playerid)
{
    if (!cache_num_rows())
    {
        Character_BeginCreation(playerid);
        return 1;
    }
    cache_get_value_name_int(0, "id", Character[playerid][character_id]);
    cache_get_value_name(0, "first_name", Character[playerid][character_first_name], 24);
    cache_get_value_name(0, "last_name", Character[playerid][character_last_name], 24);
    cache_get_value_name_int(0, "gender", Character[playerid][character_gender]);
    cache_get_value_name_int(0, "skin", Character[playerid][character_skin]);
    new db_birthday[12];
    cache_get_value_name(0, "birthday", db_birthday, sizeof db_birthday);
    format(Character[playerid][character_birthday], 11, "%.2s/%.2s/%.4s", db_birthday[8], db_birthday[5], db_birthday[0]);
    Character[playerid][character_created] = true;
    SetPlayerSkin(playerid, Character[playerid][character_skin]);
    SendClientMessage(playerid, 0x81C784FF, "ยินดีต้อนรับกลับ %s %s", Character[playerid][character_first_name], Character[playerid][character_last_name]);
    SpawnPlayer(playerid);
    return 1;
}

forward OnCharacterCreated(playerid);
public OnCharacterCreated(playerid)
{
    if (cache_affected_rows() != 1)
    {
        SendClientMessage(playerid, 0xEF5350FF, "ชื่อตัวละครนี้ถูกใช้แล้ว กรุณาเลือกชื่ออื่น");
        ShowPlayerDialog(playerid, DIALOG_FIRST_NAME, DIALOG_STYLE_INPUT, "สร้างตัวละคร | ชื่อ",
            "กรอกชื่อจริงภาษาอังกฤษ (2-23 ตัวอักษร)", "ถัดไป", "ย้อนกลับ");
        return 1;
    }
    Character[playerid][character_id] = cache_insert_id();
    Character[playerid][character_created] = true;
    SetPlayerSkin(playerid, Character[playerid][character_skin]);
    SendClientMessage(playerid, 0x81C784FF, "สร้างตัวละครสำเร็จ ได้รับเงินสด $500 และเงินธนาคาร $3000");
    SpawnPlayer(playerid);
    return 1;
}
