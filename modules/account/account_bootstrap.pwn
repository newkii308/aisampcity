#if defined _NEWLAB_ACCOUNT_INCLUDED
    #endinput
#endif
#define _NEWLAB_ACCOUNT_INCLUDED

forward Character_BeginCreation(playerid);
forward Character_TryLoad(playerid);

#define DIALOG_LOGIN (1200)
#define DIALOG_USERNAME (1201)
#define DIALOG_REGISTER_PASSWORD (1202)
#define DIALOG_REGISTER_CONFIRM (1203)

enum E_ACCOUNT_STATE
{
    bool:account_registered,
    bool:account_authenticated,
    bool:account_is_new,
    account_id,
    account_username[MAX_PLAYER_NAME + 1],
    account_password_hash[65],
    account_salt[32],
    account_pending_password[65]
}
new Account[MAX_PLAYERS][E_ACCOUNT_STATE];

Account_Init() {}
Account_Load(playerid)
{
    Account[playerid][account_registered] = false;
    Account[playerid][account_authenticated] = false;
    Account[playerid][account_is_new] = false;
    Account[playerid][account_id] = 0;
    Account[playerid][account_username][0] = '\0';
}
Account_Save(playerid) { return playerid; }
Account_Destroy(playerid)
{
    Account[playerid][account_registered] = false;
    Account[playerid][account_authenticated] = false;
    Account[playerid][account_is_new] = false;
}
Account_Update(playerid) { return playerid; }

stock Account_HashPassword(playerid, const password[], output[], size)
{
    format(Account[playerid][account_salt], 32, "nlc_%d_%d", playerid, GetTickCount());
    SHA256_PassHash(password, Account[playerid][account_salt], output, size);
}

stock bool:Account_IsValidUsername(const value[])
{
    new length = strlen(value);
    if (length < 3 || length > MAX_PLAYER_NAME) return false;
    for (new i; i < length; i++)
    {
        if (!((value[i] >= 'a' && value[i] <= 'z') || (value[i] >= 'A' && value[i] <= 'Z') || (value[i] >= '0' && value[i] <= '9') || value[i] == '_')) return false;
    }
    return true;
}

stock Account_LookupUsername(playerid)
{
    new query[160];
    mysql_format(g_database, query, sizeof query, "SELECT id FROM accounts WHERE username='%e' LIMIT 1", Account[playerid][account_username]);
    mysql_tquery(g_database, query, "OnAccountUsernameLookup", "d", playerid);
}

stock Account_BeginAuth(playerid)
{
    new name[MAX_PLAYER_NAME + 1];
    GetPlayerName(playerid, name, sizeof name);
    if (Account_IsValidUsername(name))
    {
        format(Account[playerid][account_username], MAX_PLAYER_NAME + 1, "%s", name);
        Account_LookupUsername(playerid);
        return 1;
    }
    ShowPlayerDialog(playerid, DIALOG_USERNAME, DIALOG_STYLE_INPUT,
        "NEWLAB LIVING CITY | ชื่อผู้ใช้",
        "กรอกชื่อผู้ใช้ของคุณ\nใช้ a-z, A-Z, 0-9 หรือ _ ความยาว 3-24",
        "ถัดไป", "ออก");
    return 1;
}

stock Account_ShowUsernameDialog(playerid)
{
    ShowPlayerDialog(playerid, DIALOG_USERNAME, DIALOG_STYLE_INPUT,
        "NEWLAB LIVING CITY | ชื่อผู้ใช้",
        "กรอกชื่อผู้ใช้ของคุณ\nใช้ a-z, A-Z, 0-9 หรือ _ ความยาว 3-24",
        "ถัดไป", "ออก");
}

stock Account_ShowLoginPassword(playerid)
{
    new caption[96];
    format(caption, sizeof caption, "ยินดีต้อนรับกลับ %s\nกรอกรหัสผ่านของคุณ", Account[playerid][account_username]);
    ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
        "เข้าสู่ระบบ | รหัสผ่าน", caption, "เข้าสู่ระบบ", "ย้อนกลับ");
}

stock Account_ShowRegisterPassword(playerid)
{
    new caption[96];
    format(caption, sizeof caption, "สร้างบัญชีใหม่: %s\nตั้งรหัสผ่านอย่างน้อย 8 ตัวอักษร", Account[playerid][account_username]);
    ShowPlayerDialog(playerid, DIALOG_REGISTER_PASSWORD, DIALOG_STYLE_PASSWORD,
        "สมัครสมาชิก | รหัสผ่าน", caption, "ถัดไป", "ย้อนกลับ");
}

stock Account_HandleDialog(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused listitem
    switch (dialogid)
    {
        case DIALOG_USERNAME:
        {
            if (!response) return Kick(playerid);
            if (!Account_IsValidUsername(inputtext))
                return ShowPlayerDialog(playerid, DIALOG_USERNAME, DIALOG_STYLE_INPUT, "ข้อมูลไม่ถูกต้อง", "ชื่อผู้ใช้ต้องใช้ a-z, A-Z, 0-9 หรือ _ ความยาว 3-24", "ลองอีกครั้ง", "ออก");
            format(Account[playerid][account_username], MAX_PLAYER_NAME + 1, "%s", inputtext);
            Account_LookupUsername(playerid);
        }
        case DIALOG_LOGIN:
        {
            if (!response) return Account_ShowUsernameDialog(playerid);
            format(Account[playerid][account_pending_password], 65, "%s", inputtext);
            new query[160];
            mysql_format(g_database, query, sizeof query, "SELECT id,password_hash,password_salt FROM accounts WHERE username='%e' LIMIT 1", Account[playerid][account_username]);
            mysql_tquery(g_database, query, "OnAccountLoginLookup", "d", playerid);
        }
        case DIALOG_REGISTER_PASSWORD:
        {
            if (!response) return Account_ShowUsernameDialog(playerid);
            if (strlen(inputtext) < 8)
                return ShowPlayerDialog(playerid, DIALOG_REGISTER_PASSWORD, DIALOG_STYLE_PASSWORD, "ข้อมูลไม่ถูกต้อง", "รหัสผ่านต้องมีอย่างน้อย 8 ตัวอักษร", "ลองอีกครั้ง", "ย้อนกลับ");
            format(Account[playerid][account_pending_password], 65, "%s", inputtext);
            ShowPlayerDialog(playerid, DIALOG_REGISTER_CONFIRM, DIALOG_STYLE_PASSWORD, "สมัครสมาชิก | ยืนยันรหัสผ่าน", "กรอกรหัสผ่านอีกครั้งเพื่อยืนยัน", "ยืนยัน", "ย้อนกลับ");
        }
        case DIALOG_REGISTER_CONFIRM:
        {
            if (!response) return Account_ShowRegisterPassword(playerid);
            if (strcmp(inputtext, Account[playerid][account_pending_password], false) != 0)
                return ShowPlayerDialog(playerid, DIALOG_REGISTER_CONFIRM, DIALOG_STYLE_PASSWORD, "ข้อมูลไม่ถูกต้อง", "รหัสผ่านไม่ตรงกัน", "ลองอีกครั้ง", "ย้อนกลับ");
            Account_HashPassword(playerid, inputtext, Account[playerid][account_password_hash], 65);
            Account[playerid][account_pending_password][0] = '\0';
            new query[384];
            mysql_format(g_database, query, sizeof query, "INSERT INTO accounts (username,password_hash,password_salt,password_algorithm) VALUES ('%e','%e','%e','sha256')", Account[playerid][account_username], Account[playerid][account_password_hash], Account[playerid][account_salt]);
            mysql_tquery(g_database, query, "OnAccountRegisterPersisted", "d", playerid);
        }
        default: return 0;
    }
    return 1;
}

forward OnAccountUsernameLookup(playerid);
public OnAccountUsernameLookup(playerid)
{
    if (cache_num_rows())
    {
        cache_get_value_name_int(0, "id", Account[playerid][account_id]);
        Account[playerid][account_is_new] = false;
        Account_ShowLoginPassword(playerid);
    }
    else
    {
        Account[playerid][account_is_new] = true;
        Account_ShowRegisterPassword(playerid);
    }
    return 1;
}

forward OnAccountRegisterPersisted(playerid);
public OnAccountRegisterPersisted(playerid)
{
    if (cache_affected_rows() != 1)
    {
        SendClientMessage(playerid, 0xEF5350FF, "ชื่อผู้ใช้นี้ถูกใช้แล้ว กรุณาเลือกชื่ออื่น");
        return Account_ShowUsernameDialog(playerid);
    }
    Account[playerid][account_id] = cache_insert_id();
    Account[playerid][account_registered] = true;
    Account[playerid][account_authenticated] = true;
    SendClientMessage(playerid, 0x81C784FF, "สมัครสมาชิกสำเร็จ กรุณาสร้างตัวละครของคุณ");
    Character_BeginCreation(playerid);
    return 1;
}

forward OnAccountLoginLookup(playerid);
public OnAccountLoginLookup(playerid)
{
    if (!cache_num_rows())
    {
        SendClientMessage(playerid, 0xEF5350FF, "ไม่พบบัญชีนี้");
        return Account_ShowUsernameDialog(playerid);
    }
    new stored_hash[65], stored_salt[32], calculated_hash[65];
    cache_get_value_name_int(0, "id", Account[playerid][account_id]);
    cache_get_value_name(0, "password_hash", stored_hash, sizeof stored_hash);
    cache_get_value_name(0, "password_salt", stored_salt, sizeof stored_salt);
    SHA256_PassHash(Account[playerid][account_pending_password], stored_salt, calculated_hash, sizeof calculated_hash);
    Account[playerid][account_pending_password][0] = '\0';
    if (strcmp(calculated_hash, stored_hash, false) != 0)
    {
        SendClientMessage(playerid, 0xEF5350FF, "รหัสผ่านไม่ถูกต้อง");
        return Account_ShowLoginPassword(playerid);
    }
    Account[playerid][account_registered] = true;
    Account[playerid][account_authenticated] = true;
    SendClientMessage(playerid, 0x81C784FF, "เข้าสู่ระบบสำเร็จ");
    Character_TryLoad(playerid);
    return 1;
}
