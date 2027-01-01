# IDekhere Hub — Blox Fruits

สคริปต์ Hub สำหรับ **Blox Fruits** ธีม **macOS Dark Mode** ที่แยกส่วน **UI Engine** และ **Functions (Logic)** ออกจากกันเรียบร้อย เพื่อให้ดูแลโค้ดและเปลี่ยน UI ใหม่ในอนาคตได้ง่าย

---

## การใช้งาน (Loadstring)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/TheXerReborn/AnitaryProject/refs/heads/main/BF.Lua"))()
```

- **คีย์ลัดเปิด / ปิด UI:** `RightControl`
- **ปุ่มควบคุมหน้าต่าง (macOS):**
  - 🔴 **Close** — ปิดหน้าต่าง (มีกล่องยืนยันก่อนปิด)
  - 🟡 **Minimize** — ย่อหน้าต่างเป็นไอคอนลอยมุมล่างซ้าย
  - 🟢 **Maximize** — ขยาย / ย่อขนาดหน้าต่าง

---

## โครงสร้างโปรเจกต์

| ไฟล์ | หน้าที่ |
| :--- | :--- |
| **`BF.Lua`** | ไฟล์หลัก (Main Loader) ทำหน้าที่โหลด `Functions.lua` และ `UI.lua` แล้วเชื่อมฟังก์ชันเข้ากับหน้าต่าง UI |
| **`Functions.lua`** | เก็บลอจิกและฟังก์ชันหลักทั้งหมด เช่น Save/Load, Tween, Combat, Quest DB, Data Lists และ Background Loops |
| **`UI.lua`** | ตัว UI Engine (macOS Theme) แบบ standalone — **ถ้าต้องการทำ UI ใหม่ แค่แก้หรือเปลี่ยนไฟล์นี้** |

---

## ฟีเจอร์หลัก

### 1. Main - Setting
- ข้อมูลเบื้องต้น (Info)
- **Farm Level** (`Auto Farm Level`, `Auto Second Sea`, `Auto Third Sea`)
- **Find Materials** (เลือกวัสดุ + ฟาร์มอัตโนมัติ)
- **Boss Hunting** (เลือกบอส, ฟาร์มบอสทั้งหมด, Server Hop)
- **Weapon & Attack** (เลือกประเภทอาวุธ, ปรับความเร็วโจมตี, `Auto Attack`)
- **Mob Bringer**, **Tween Settings** และ **Stats Upgrades**

### 2. Item - Event
- **Fighting Styles (Melee):** Superhuman, Death Step, Sharkman Karate, Electric Claw, Dragon Talon, Godhuman
- **Swords Hunting:** เลือกดาบ + ฟาร์มอัตโนมัติ

### 3. Race - Sea
- `Auto Activate Race V3`
- `Auto Activate Race V4`

### 4. Fruit - Shop
- `Random Fruit (Spin)`
- `Auto Store Fruit`

### 5. Player - Misc
- ปรับ `WalkSpeed` / `JumpPower`
- `Auto Buso Haki` / `Auto Observation Haki`
- `Server Hop` และ `Rejoin Current Server`

### 6. Secret Tab
- แท็บลับสำหรับ **Beta Function** และ **UI Customization** (เปลี่ยนสี Accent, ปรับความโปร่งใส, รีเซ็ตตำแหน่ง UI, ล็อกแท็บลับ)
- วิธีเปิด: คลิกชื่อ **`IDekhere Hub`** ด้านบนซ้าย **5 ครั้ง** แล้วใส่รหัสผ่านที่ตั้งไว้ใน `BF.Lua` (`HubUI:AddSecretTab("Secret", "...")`)

---

## การเปลี่ยนรหัสแท็บลับ

แก้ไขบรรทัดนี้ใน `BF.Lua`:

```lua
local SC = HubUI:AddSecretTab("Secret", "1234") -- เปลี่ยน "1234" เป็นรหัสที่ต้องการ
```

---

## การพัฒนาต่อ (เปลี่ยน UI ใหม่)

1. แก้ไขหรือเขียน UI ใหม่ใน `UI.lua` โดยให้ `return` ตารางที่มี `AddWindow`, `AddTab`, `AddSecretTab` และ Elements ที่จำเป็น
2. `Functions.lua` ไม่ต้องแก้ไขถ้าไม่เปลี่ยนลอจิกเกม
3. อัปเดตการเชื่อมปุ่มใน `BF.Lua` ตาม API ของ UI ใหม่ (ถ้ามีเปลี่ยนแปลง)