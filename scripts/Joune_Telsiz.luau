-- Joune Turkish Dispatch 1.0.0 - GTA VI için Türkçe polis telsizi (VISE betiği)
--
-- Oyunun İngilizce telsiz anonslarını susturur, yerine gerçekten olanlara göre Türkçe anonslar çalar.
-- Her anons ölçülen bir duruma bağlıdır: polisin yeri, seni görüp görmediği, silahın, hızın, bina içinde olman...
-- Aranmayı ya da polisi değiştirmez; yalnızca okur.
--
--   Delete  Türkçe telsizi açar / kapatır (kapalıyken oyunun kendi telsizi duyulur)
--
-- Kaldırmak için bu dosyayı ve yanındaki Joune_Telsiz klasörünü sil.

local AYAR = {
    tus = "DELETE",
    ses = 1, -- 10 en yüksek; daha da kısmak için 0 ya da -2 gibi değerler yazılabilir
    ekipler = true, -- sahadaki polislerin telsiz konuşmaları
    takipArasi = { 8, 14 }, -- kovalamaca sürerken anonslar arasındaki saniye
    aramaArasi = { 12, 19 }, -- polis seni ararken
    helikopterUzakligi = 300, -- metre
    gunluk = true, -- durum değişikliklerini vise.log dosyasına yazar
}

-- Kim hangi sesle konuşur. Merkezde her kovalamacada bir kişi görevdedir.
-- Çağrı adları: Berke = Adam 12, Emirhan = Lincoln 7, Hasim = Air 1.
local SESLER = {
    merkez = { "gamze", "guzin" },
    ekip = { "berke", "emirhan" },
    heli = { "hasim" },
}

-- Her durum için kaç ayrı cümle var.
local ADET = {
    merkez = { ihbar = 24, seviye2 = 8, once = 16, catisma = 16, seviye3 = 10, yarali = 17, seviye4 = 11, seviye5 = 11, araba = 44, hizli = 11, hiz150 = 1, motosiklet = 12, tekne = 8, hava = 6, yaya = 27, aractanindi = 12, aracabindi = 10, aracdegisti = 8, aracdurdu = 6, sabit = 12, icerde = 9, cember = 2, suda = 10, sudauzun = 1, dalis = 4, silahsesi = 14, catismauzun = 2, keskin = 7, kayip = 23, gece = 8, arama = 24, bulundu = 12, bulundusaklan = 10, arazi = 7, bitti = 13, yakalandi = 8, oldu = 5, olducatisma = 3, uzun = 8, kaza = 5, havadestegi = 6, cevapcatisma = 10, cevapekip = 10, cevaptakip = 10, cevapheli = 11, cevapheliates = 6, kuzey = 6, guney = 6, dogu = 6, bati = 6, kuzeydogu = 5, kuzeybati = 5, guneydogu = 5, guneybati = 5, bekle = 10, ilktemas = 12, tabanca = 8, seri = 8, pompali = 6, agir = 6, bittitemassiz = 8, cevapyolda = 2, emiryoldaA = 6, emirtakipA = 8, emiryayaA = 6, emiraramaA = 6, emirsabitA = 5, emircatismaA = 6, kodtakip = 5, kodcatisma = 3, emiryoldaL = 6, emirtakipL = 8, emiryayaL = 6, emiraramaL = 6, emirsabitL = 5, emircatismaL = 6, yoldisi = 8 },
    ekip = { yolda = 20, varis = 9, takip = 22, takipyakin = 8, hizli = 6, aractanindi = 5, yaya = 17, kaza = 4, catisma = 22, yarali = 12, seri = 7, catismauzun = 3, agir = 5, sabit = 14, cember = 7, icerde = 7, kayip = 18, kayiparac = 6, arama = 16, bulundu = 14, bulundusaklan = 7, ilktemas = 12, tabanca = 5, pompali = 4, keskin = 4, cevapemir = 10, yoldisi = 5, suda = 6 },
    heli = { geldi = 12, gordu = 23, gece = 5, arac = 11, yon = 4, yongeri = 1, yaya = 11, ates = 12, sabit = 12, catisma = 14, kayip = 14, icerde = 5, buldu = 12, bulundusaklan = 5, bitti = 9, yoldisi = 3, suda = 4 },
}

local function kaydet(metin) vise.log("[Joune_Telsiz] " .. metin) end

local saat = 0

local bozuk = {}
local function oyun(islev, imza, ...)
    local s = { pcall(vise.native.call, islev, imza, ...) }
    if s[1] then return s[2], s[3], s[4] end
    if not bozuk[islev] then
        bozuk[islev] = true
        kaydet("çağrı başarısız: " .. islev .. " - " .. tostring(s[2]))
    end
    return nil
end

local function sayiMi(v) return type(v) == "number" and v == v end
local function arasinda(aralik) return aralik[1] + math.random() * (aralik[2] - aralik[1]) end
local function sans(oran) return math.random() < oran end

-- ───────────────────────── Cümle seçimi ─────────────────────────

-- Bir durumun cümleleri karıştırılır; hepsi söylenmeden hiçbiri tekrar edilmez.
-- Liste kovalamacalar arasında da korunur, bu yüzden aynı cümle uzun süre gelmez.
local desteler, sonNo = {}, {}
local function cumleSec(rol, durum)
    local ad = rol .. "/" .. durum
    local deste = desteler[ad]
    if not deste or #deste == 0 then
        deste = {}
        for i = 1, ADET[rol][durum] do deste[i] = i end
        for i = #deste, 2, -1 do
            local j = math.random(i)
            deste[i], deste[j] = deste[j], deste[i]
        end
        if #deste > 1 and deste[#deste] == sonNo[ad] then deste[1], deste[#deste] = deste[#deste], deste[1] end
        desteler[ad] = deste
    end
    sonNo[ad] = table.remove(deste)
    return sonNo[ad]
end

-- ───────────────────────── Telsiz ─────────────────────────

local telsiz = {
    acik = vise.storage.get("acik") ~= false,
    calan = nil,
    sira = {},
    sustuAn = -100,
    gorevli = SESLER.merkez[1],
}

local bildirim = { metin = "", bitis = 0 }
-- Oyundaki yazı tipinde ğ, ş, ı ve İ yok; ekrana yazılan metinlerde kullanılmaz.
local function goster(metin)
    bildirim.metin, bildirim.bitis = metin, vise.perf.now_ms() + 2500
    kaydet(metin)
end

function telsiz.sustur()
    if telsiz.calan then pcall(vise.audio.stop, telsiz.calan) end
    telsiz.calan, telsiz.sira = nil, {}
end

function telsiz.vazgec(olay)
    for i = #telsiz.sira, 1, -1 do
        if olay == nil or telsiz.sira[i].olay == olay then table.remove(telsiz.sira, i) end
    end
end

-- Anonsu sıraya koyar. a.rol ve a.durum: kim ne söyleyecek; a.oncelik; a.gecikme; a.omur: kaç saniye güncel kalır;
-- a.cevap: bitince hemen ardından gelecek karşılık { rol, durum, kişi }; a.olay: vazgeçmek için ad; a.kisi: belli bir ses;
-- a.etiket: bu durum değiştiyse anons çalınmadan atılır.
function telsiz.bildir(a)
    if a.rol == "ekip" and not AYAR.ekipler then return end
    if a.olay then telsiz.vazgec(a.olay) end
    a.oncelik = a.oncelik or 1
    a.enErken = saat + (a.gecikme or 0)
    a.sonGecerli = a.enErken + (a.omur or 4)
    telsiz.sira[#telsiz.sira + 1] = a
end

function telsiz.ilerle()
    if telsiz.calan and not vise.audio.playing(telsiz.calan) then telsiz.calan, telsiz.sustuAn = nil, saat end
    for i = #telsiz.sira, 1, -1 do
        local a = telsiz.sira[i]
        if saat > a.sonGecerli or (a.etiket and a.etiket ~= telsiz.etiket) then table.remove(telsiz.sira, i) end
    end
    if telsiz.calan or saat - telsiz.sustuAn < 0.45 then return end
    local yer = nil
    for i, a in ipairs(telsiz.sira) do
        if a.enErken <= saat and (not yer or a.oncelik > telsiz.sira[yer].oncelik) then yer = i end
    end
    if not yer then return end

    local a = table.remove(telsiz.sira, yer)
    if a.olay ~= "cevap" then telsiz.vazgec("cevap") end -- araya başka anons girdiyse karşılık artık yersizdir
    local kisi = a.kisi or (a.rol == "merkez" and telsiz.gorevli) or SESLER[a.rol][math.random(#SESLER[a.rol])]
    local ad = string.format("%s/%s-%02d", kisi, a.durum, cumleSec(a.rol, a.durum))
    telsiz.calan = vise.audio.play_at("Joune_Telsiz/" .. ad .. ".opus", 0, 0, 0, {
        volume = 10 ^ ((AYAR.ses - 10) * 2.3 / 20), near = 50000, far = 100000,
    })
    if not telsiz.calan then
        -- Ses yoksa oyunun kendi telsizini de susturma.
        telsiz.acik = false
        telsiz.sustur()
        goster("Joune Turkish Dispatch: ses dosyalari yok")
        kaydet("çalınamadı: " .. ad .. ".opus")
        return
    end
    kaydet(ad)
    if a.cevap then
        -- Karşılık, sıradaki sıradan anonslardan önce gelir. Sesin süresi bilinmediği için ömrü uzundur.
        telsiz.bildir({ rol = a.cevap[1], durum = a.cevap[2], kisi = a.cevap[3], oncelik = a.oncelik + 0.5, omur = 12, olay = "cevap" })
    end
end

-- Sahadaki ekip ya da helikopter konuşunca merkez arada bir, söylenene uyan bir karşılık verir.
-- Karşılıklar birbirine benzediği için seyrek tutulur.
local TAKIP, HELI, CATISMA, EKIP = { "cevaptakip", "cevapekip" }, { "cevapheli" }, { "cevapcatisma" }, { "cevapekip" }
local KARSILIK = {
    ekip = { catisma = CATISMA, catismauzun = CATISMA, yarali = CATISMA, tabanca = CATISMA, seri = CATISMA, pompali = CATISMA,
        keskin = CATISMA, agir = CATISMA, takip = TAKIP, takipyakin = TAKIP, hizli = TAKIP, yaya = TAKIP, bulundu = TAKIP,
        yolda = { "cevapyolda", "cevapekip" }, varis = EKIP, ilktemas = EKIP, suda = EKIP, yoldisi = TAKIP, arama = EKIP, sabit = EKIP, cember = EKIP, icerde = EKIP },
    heli = { gordu = HELI, arac = HELI, yon = HELI, yaya = HELI, gece = HELI, ates = { "cevapheliates" } },
}
local karsilikSaat = -100
local function karsilik(rol, durum)
    local cevap = KARSILIK[rol] and KARSILIK[rol][durum]
    if not cevap or saat - karsilikSaat < 35 or sans(0.5) then return nil end
    karsilikSaat = saat
    return { "merkez", cevap[math.random(#cevap)] }
end

-- Merkezin bir ekibe adıyla verdiği emirler; karşılığı o ekip verir.
local EKIPLER = { { "A", "berke" }, { "L", "emirhan" } }

local function soyle(rol, durum, oncelik, olay, gecikme, omur, etiket)
    local cevap
    if durum:sub(1, 4) == "emir" then
        local ekip = EKIPLER[math.random(#EKIPLER)]
        durum, cevap = durum .. ekip[1], { "ekip", "cevapemir", ekip[2] }
    else
        cevap = karsilik(rol, durum)
    end
    telsiz.bildir({ rol = rol, durum = durum, oncelik = oncelik, olay = olay, gecikme = gecikme, omur = omur, cevap = cevap, etiket = etiket })
end

-- ───────────────────────── Oyunu okuma ─────────────────────────

local tamam, Dunya = pcall(require, "world_helpers")
if not tamam then
    Dunya = nil
    kaydet("world_helpers yok; helikopter sesi kullanılmayacak")
end

local modeller = {} -- model -> tür; her model bir kez sorulur
local function turu(arac)
    local model = oyun("ENTITY::GET_ENTITY_MODEL", "h->u64", arac)
    if not model then return "araba" end
    if not modeller[model] then
        local t = "araba"
        if oyun("VEHICLE::IS_THIS_MODEL_A_HELI", "u64->b", model) == true then t = "helikopter"
        elseif oyun("VEHICLE::IS_THIS_MODEL_A_PLANE", "u64->b", model) == true then t = "ucak"
        elseif oyun("VEHICLE::IS_THIS_MODEL_A_BOAT", "u64->b", model) == true
            or oyun("VEHICLE::_IS_THIS_MODEL_A_JETSKI", "u64->b", model) == true then t = "tekne"
        elseif oyun("VEHICLE::IS_THIS_MODEL_A_BIKE", "u64->b", model) == true then t = "motosiklet" end
        modeller[model] = t
    end
    return modeller[model]
end

-- Polislerin çevredeki durumu. Uzaklıklar metre; kimse yoksa sonsuz.
local UZAK = 9999
local polis = { yakin = UZAK, sayi = 0, arac = UZAK, heli = nil, sayilamiyor = false }
local kopMu, polisAraci, canli, onbellekSaat = {}, {}, {}, 0

local function yer(varlik)
    local x, y, z = oyun("ENTITY::GET_ENTITY_COORDS", "h,b->v3", varlik, true)
    if sayiMi(x) and sayiMi(y) and sayiMi(z) then return x, y, z end
    return nil
end

-- Yaşayan polisleri sayar. Az önce sağ olan bir polis öldüyse vurulan(ped) çağrılır.
local function polisleriTara(ben, x, y, z, vurulan)
    local ok, pedler = pcall(Dunya.get_all_peds, 256)
    if not ok or type(pedler) ~= "table" then polis.sayilamiyor = true return end
    local yakin, sayi, simdi = UZAK, 0, {}
    for _, p in ipairs(pedler) do
        if p ~= ben then
            if kopMu[p] == nil then
                local cevap = oyun("PED::_IS_PED_A_COP", "h->b", p)
                if cevap == nil then polis.sayilamiyor = true return end
                kopMu[p] = cevap
            end
            if kopMu[p] then
                local px, py, pz = yer(p)
                local uzaklik = px and math.sqrt((px - x) ^ 2 + (py - y) ^ 2 + (pz - z) ^ 2) or UZAK
                if oyun("PED::IS_PED_DEAD_OR_DYING", "h,b->b", p, true) == true then
                    if canli[p] and uzaklik < 150 then vurulan() end
                else
                    simdi[p] = true
                    if uzaklik < yakin then yakin = uzaklik end
                    if uzaklik < 60 then sayi = sayi + 1 end
                end
            end
        end
    end
    canli, polis.yakin, polis.sayi = simdi, yakin, sayi
end

-- Sürücüsü olan polis araçları ve havadaki polis helikopteri. Kendi bindiğimiz sayılmaz.
local function polisAraclariniTara(benimArac, x, y, z)
    local ok, araclar = pcall(Dunya.get_all_vehicles, 256)
    if not ok or type(araclar) ~= "table" then return end
    local yakin, heli = UZAK, nil
    for _, a in ipairs(araclar) do
        if a ~= benimArac then
            if polisAraci[a] == nil then polisAraci[a] = oyun("VEHICLE::_IS_LAW_ENFORCEMENT_VEHICLE", "h->b", a) == true end
            if polisAraci[a] and oyun("VEHICLE::IS_VEHICLE_SEAT_FREE", "h,i32->b", a, -1) == false then
                local ax, ay, az = yer(a)
                if ax then
                    local uzaklik = math.sqrt((ax - x) ^ 2 + (ay - y) ^ 2)
                    if turu(a) == "helikopter" then
                        if not heli and az - z > 10 and uzaklik < AYAR.helikopterUzakligi and oyun("ENTITY::IS_ENTITY_IN_AIR", "h->b", a) == true then heli = a end
                    elseif uzaklik < yakin then
                        yakin = uzaklik
                    end
                end
            end
        end
    end
    polis.arac, polis.heli = yakin, heli
end

local function cevreyiTara(ben, arac, x, y, z, vurulan)
    if not Dunya then polis.sayilamiyor = true return end
    if saat > onbellekSaat then -- oyun eski kimlikleri başka kişilere verebilir
        kopMu, polisAraci, onbellekSaat = {}, {}, saat + 45
    end
    if not polis.sayilamiyor then polisleriTara(ben, x, y, z, vurulan) end
    polisAraclariniTara(arac, x, y, z)
end

local function ekipYakin(metre) return polis.yakin < metre or polis.arac < metre end

-- Ateş edilen silahın türü. Bilinmiyorsa nil döner ve silaha özel cümle söylenmez.
local SILAHLAR = {
    { "group_pistol", "tabanca" }, { "group_smg", "seri" }, { "group_rifle", "seri" }, { "group_mg", "seri" },
    { "group_shotgun", "pompali" }, { "group_sniper", "keskin" }, { "group_heavy", "agir" }, { "group_thrown", "agir" },
}
local function silahTuru(ben)
    if not vise.joaat then return nil end
    for _, g in ipairs(SILAHLAR) do
        if oyun("WEAPON::_IS_CURRENT_PED_WEAPON_IN_GROUP", "h,u32->b", ben, vise.joaat(g[1])) == true then return g[2] end
    end
    return nil
end

local function binadaMi(ben)
    local ic = oyun("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", ben)
    return sayiMi(ic) and ic ~= 0
end

local function geceMi()
    local s = oyun("CLOCK::GET_CLOCK_HOURS", "->i32")
    return sayiMi(s) and (s >= 21 or s < 6)
end

-- ───────────────────────── Kovalamaca ─────────────────────────

-- Oyunun kaçış durumu: 0 ihbar yeni, 1 polis görüyor, 2 az önce kaybetti, 3 arıyor.
-- 2 ve 3, polis oyuncuyu daha hiç görmemişken de gelir; bu yüzden tek başına "kaybettik" anlamına gelmez.
local YENI, GORUYOR = 0, 1
local YONLER = { "dogu", "kuzeydogu", "kuzey", "kuzeybati", "bati", "guneybati", "guney", "guneydogu" }

local function bosKovalamaca()
    return {
        basladi = saat, seviye = 0, kacis = YENI,
        temas = false, -- bir polis oyuncuyu bu kovalamacada gerçekten gördü mü
        goruluyor = nil, gorunmuyor = nil, kayipSoylendi = false, saklandi = false,
        tur = nil, arac = nil, hiz = 0, sonAracli = -100, durdu = nil, yolDisi = 0, yolYok = 0, icerde = false, sudaBasladi = nil, dalis = nil, sonArac = nil,
        yer = nil, yerSaat = 0, yon = nil, tara = 0,
        heli = nil, heliGoruldu = nil, heliKayboldu = nil, heliCan = nil, heliDuyuruldu = false, heliAtesSaat = -100,
        yarali = -100, yaraliSoylendi = -100, sonraki = 0, sonDurum = nil, uzunSaat = 0, kazaSaat = -100,
        son = nil, sonSaat = -100,
    }
end
local k = bosKovalamaca()
local ates = { ilk = nil, son = -100, silah = nil, silahSaat = -100 } -- oyuncunun ateş ettiği anlar

local function atesEdiyor(sure) return ates.ilk ~= nil and saat - ates.son < sure end

-- Oyuncunun o anki durumu tek sözcükle. Anons seçimi ve kuyruktaki anonsların geçerliliği buna bakar.
local function durumBul()
    if not k.temas then return ekipYakin(70) and "varis" or "yolda" end
    if k.kayipSoylendi then return "arama" end
    if k.kacis ~= GORUYOR then return "belirsiz" end
    if atesEdiyor(6) then return "catisma" end
    local duruyor = k.durdu and saat - k.durdu or 0
    if k.tur == "helikopter" or k.tur == "ucak" then return "hava" end
    if k.tur then
        if duruyor > 5 then return "aracdurdu" end
        return k.hiz >= 5 and "arac" or "belirsiz"
    end
    if k.dalis and saat - k.dalis > 3 then return "dalis" end
    if k.sudaBasladi and saat - k.sudaBasladi > 1.5 then return "suda" end
    if k.icerde then return "icerde" end
    if duruyor > 6 then return "sabit" end
    return k.hiz > 2.6 and "yaya" or "belirsiz" -- yürürken söylenecek belirgin bir şey yok
end

-- Ağırlıklı seçim. Az önceki konuşan ve durum art arda gelmez; orada olmayan ekip konuşmaz.
local function secim(liste)
    local toplam, uygun = 0, {}
    for _, s in ipairs(liste) do
        local rol, durum, agirlik = s[1], s[2], s[3]
        local emir = durum:sub(1, 4) == "emir"
        local var = true
        if rol == "heli" then var = k.heli ~= nil end
        if rol == "ekip" or emir then
            var = AYAR.ekipler and (durum == "yolda" or durum == "emiryolda" or ekipYakin(150) or polis.sayilamiyor)
        end
        if var and agirlik > 0 and rol .. durum ~= k.sonDurum then
            toplam = toplam + agirlik
            uygun[#uygun + 1] = s
        end
    end
    local zar = math.random() * toplam
    for _, s in ipairs(uygun) do
        zar = zar - s[3]
        if zar <= 0 then
            k.sonDurum = s[1] .. s[2]
            return s[1], s[2]
        end
    end
    return nil
end

local function eger(kosul, agirlik) return kosul and agirlik or 0 end

local ANONSLAR = {
    yolda = function()
        local silahSesi = atesEdiyor(20)
        return secim({ { "ekip", "yolda", 5 }, { "merkez", "bekle", 3 }, { "merkez", "emiryolda", 3 },
            { "merkez", "once", eger(k.seviye >= 2, 1) }, { "merkez", "silahsesi", eger(silahSesi, 6) } })
    end,
    varis = function()
        return secim({ { "ekip", "varis", 5 }, { "merkez", "silahsesi", eger(atesEdiyor(20), 5) }, { "merkez", "bekle", 1 } })
    end,
    arama = function()
        return secim({ { "merkez", "arama", 5 }, { "ekip", "arama", 4 }, { "merkez", "emirarama", 3 }, { "heli", "kayip", 2 },
            { "merkez", "gece", eger(geceMi(), 2) } })
    end,
    catisma = function()
        local silah, uzun, yarali = ates.silah or "yok", ates.son - ates.ilk > 20, saat - k.yarali < 40
        if not ekipYakin(150) and not k.heli and not polis.sayilamiyor then return "merkez", "silahsesi" end
        return secim({ { "merkez", "catisma", 3 }, { "ekip", "catisma", 4 }, { "heli", "catisma", 2 },
            { "merkez", silah, eger(ates.silah, 3) }, { "ekip", silah, eger(ates.silah, 4) },
            { "merkez", "catismauzun", eger(uzun, 1) }, { "ekip", "catismauzun", eger(uzun, 2) },
            { "merkez", "yarali", eger(yarali, 3) }, { "ekip", "yarali", eger(yarali, 3) },
            { "merkez", "emircatisma", 2 }, { "merkez", "kodcatisma", eger(uzun, 1) } })
    end,
    hava = function() return secim({ { "merkez", "hava", 3 }, { "merkez", k.yon or "hava", eger(k.yon, 2) }, { "heli", "gordu", 2 } }) end,
    suda = function()
        return secim({ { "merkez", "suda", 4 }, { "ekip", "suda", 4 }, { "heli", "suda", 3 }, { "merkez", "sudauzun", eger(saat - k.sudaBasladi > 20, 1) } })
    end,
    dalis = function() return secim({ { "merkez", "dalis", 3 }, { "heli", "suda", 1 } }) end,
    icerde = function() return secim({ { "merkez", "icerde", 4 }, { "ekip", "icerde", 4 }, { "heli", "icerde", 2 }, { "merkez", "emirsabit", 1 } }) end,
    sabit = function()
        local cember = polis.sayi >= 3
        return secim({ { "merkez", "sabit", 4 }, { "ekip", "sabit", 4 }, { "heli", "sabit", 2 }, { "merkez", "emirsabit", 2 },
            { "merkez", "cember", eger(cember, 1) }, { "ekip", "cember", eger(cember, 3) } })
    end,
    aracdurdu = function() return secim({ { "merkez", "aracdurdu", 4 }, { "ekip", "sabit", 2 }, { "heli", "sabit", 2 }, { "merkez", "emirsabit", 1 } }) end,
    yaya = function()
        return secim({ { "merkez", "yaya", 4 }, { "ekip", "yaya", 5 }, { "heli", "yaya", 3 }, { "merkez", "emiryaya", 2 }, { "heli", "gece", eger(geceMi(), 1) } })
    end,
    arac = function()
        local yon, gece = eger(k.yon, 2), eger(geceMi(), 1)
        if k.tur == "tekne" then return secim({ { "merkez", "tekne", 4 }, { "merkez", k.yon or "tekne", yon }, { "heli", "gordu", 2 } }) end
        if k.hiz > 38 then
            return secim({ { "merkez", "hizli", 4 }, { "merkez", "hiz150", eger(k.hiz > 42, 1) }, { "ekip", "hizli", 3 }, { "ekip", "takip", 1 },
                { "heli", "arac", 2 }, { "merkez", k.yon or "hizli", yon } })
        end
        if k.yolYok >= 4 then -- 12 saniyedir çevrede hiç yol yok
            return secim({ { "merkez", "arazi", 3 }, { "merkez", "yoldisi", 1 }, { "ekip", "yoldisi", 3 }, { "heli", "yoldisi", 2 }, { "heli", "gordu", 1 } })
        end
        if k.yolDisi >= 2 and k.yolDisi <= 8 then -- otopark, meydan, kaldırım: yol dışı ama arazi değil
            return secim({ { "merkez", "yoldisi", 3 }, { "ekip", "yoldisi", 3 }, { "heli", "yoldisi", 2 }, { "ekip", "takip", eger(k.tur == "araba", 3) },
                { "merkez", k.tur, 3 }, { "merkez", "emirtakip", 2 }, { "merkez", k.yon or k.tur, yon } })
        end
        local uzun = eger(saat - k.basladi > 180 and saat - k.uzunSaat > 70, 3)
        local rol, durum = secim({ { "merkez", k.tur, 5 }, { "ekip", "takip", eger(k.tur == "araba", 5) }, { "ekip", "takipyakin", eger(polis.arac < 20, 3) },
            { "heli", "arac", 3 }, { "heli", "gordu", 2 }, { "heli", "gece", gece }, { "merkez", "emirtakip", 3 }, { "merkez", "kodtakip", 1 },
            { "merkez", k.yon or k.tur, yon }, { "merkez", "uzun", uzun } })
        if durum == "uzun" then k.uzunSaat = saat end
        return rol, durum
    end,
}

local function bitir()
    local durum = k.temas and "bitti" or "bittitemassiz"
    if saat - k.sonSaat < 20 then durum = k.son end
    if durum == "oldu" and atesEdiyor(30) and sans(0.5) then durum = "olducatisma" end
    local heliVardi = k.heli ~= nil
    telsiz.vazgec()
    telsiz.bildir({ rol = "merkez", durum = durum, oncelik = 5, gecikme = 1, omur = 12 })
    if heliVardi and durum == "bitti" then telsiz.bildir({ rol = "heli", durum = "bitti", oncelik = 1, gecikme = 4, omur = 14 }) end
    kaydet("aranma bitti: " .. durum)
    k = bosKovalamaca()
end

-- Oyunun yol bilgisi yalnızca trafik yollarını sayar; otopark ve meydan yol değildir ama arazi de değildir.
local function yolVar(x, y, z) return oyun("PATH::IS_POINT_ON_ROAD", "v3->b", x, y, z) ~= false end

-- 80 metre çevrede herhangi bir yol var mı? Yol biraz alçakta ya da yüksekte de olabilir.
local function yolYakin(x, y, z)
    for _, uzaklik in ipairs({ 20, 40, 60, 80 }) do
        for i = 0, 11 do
            local px, py = x + uzaklik * math.cos(i * math.pi / 6), y + uzaklik * math.sin(i * math.pi / 6)
            for dz = -3, 3, 3 do
                if yolVar(px, py, z + dz) then return true end
            end
        end
    end
    return false
end

-- Üç saniyede bir yönü hesaplar. "dondu" ya da "geri" döndürür; değişmediyse nil.
local function yonGuncelle(x, y)
    if not k.yer then
        k.yer, k.yerSaat = { x, y }, saat
        return nil
    end
    local dx, dy = x - k.yer[1], y - k.yer[2]
    local yeni = nil
    if dx * dx + dy * dy > 30 * 30 and k.hiz > 8 then
        yeni = math.floor(math.deg(math.atan2(dy, dx)) / 45 + 0.5) % 8 + 1
    end
    local eski = k.yonNo
    k.yonNo, k.yon, k.yer, k.yerSaat = yeni, yeni and YONLER[yeni] or nil, { x, y }, saat
    if not yeni or not eski or yeni == eski then return nil end
    return (yeni - eski) % 8 == 4 and "geri" or "dondu"
end

local function helikopterGuncelle()
    local heli = polis.heli
    if heli then
        -- Art arda iki bakışta da oradaysa gerçekten peşimizdedir.
        if k.heliGoruldu then k.heli = heli end
        k.heliGoruldu, k.heliKayboldu = true, nil
    else
        k.heliGoruldu = nil
        if k.heli then
            k.heliKayboldu = k.heliKayboldu or saat
            if saat - k.heliKayboldu > 6 then k.heli, k.heliCan = nil, nil end
        end
    end
    if k.heli and not k.heliDuyuruldu then
        k.heliDuyuruldu = true
        telsiz.bildir({ rol = "merkez", durum = "havadestegi", oncelik = 3, omur = 8, cevap = { "heli", "geldi" } })
    end
    -- Ateş altında olduğunu yalnızca oyuncu ateş ederken helikopter gerçekten hasar alırsa söyler.
    if k.heli and k.heli == heli then
        local can = oyun("ENTITY::GET_ENTITY_HEALTH", "h->i32", heli)
        if sayiMi(can) then
            if k.heliCan and can < k.heliCan and saat - ates.son < 5 and saat - k.heliAtesSaat > 15 then
                k.heliAtesSaat = saat
                soyle("heli", "ates", 3.5, "heliates", 0, 4)
            end
            k.heliCan = can
        end
    end
end

-- Olay anında bir kez söylenir ve sıradaki sıradan anonsun yerine geçer.
local function olay(rol, durum, gecikme)
    telsiz.vazgec("takip")
    soyle(rol, durum, 3, "olay", gecikme or 0.3, 6)
    k.sonraki = saat + arasinda(AYAR.takipArasi)
end

-- Ekip yakındaysa bazen o, yoksa merkez konuşur.
local function ekipYaDaMerkez(oran) return AYAR.ekipler and ekipYakin(150) and sans(oran) and "ekip" or "merkez" end

-- Polis oyuncuyu görüyor mu, hiç gördü mü, sonradan kaybetti mi?
local function gorusGuncelle()
    if k.kacis == GORUYOR then
        k.gorunmuyor, k.goruluyor = nil, k.goruluyor or saat
        if not k.temas then
            -- Oyun "görülüyor" dese bile yakında gerçek bir polis olmalı. Polisler sayılamıyorsa biraz beklenir.
            local yakinda = ekipYakin(120) or k.heli ~= nil
            if polis.sayilamiyor then yakinda = yakinda or (saat - k.goruluyor > 5 and saat - k.basladi > 12) end
            if not yakinda then return end
            k.temas = true
            local rol = ekipYaDaMerkez(0.65)
            if rol == "merkez" and k.heli then olay("heli", "gordu") else olay(rol, "ilktemas") end
        elseif k.kayipSoylendi then
            telsiz.vazgec("kayip")
            local durum = k.saklandi and "bulundusaklan" or "bulundu"
            if k.heli and sans(0.4) then olay("heli", k.saklandi and durum or "buldu") else olay(ekipYaDaMerkez(0.55), durum) end
        end
        k.kayipSoylendi, k.saklandi = false, false
        return
    end
    k.goruluyor = nil
    if not k.temas or k.kacis == YENI then return end
    k.gorunmuyor = k.gorunmuyor or saat
    -- Yalnızca kapalı bir yere girmek saklanmak sayılır; ortada durmak ya da koşmak sayılmaz.
    if k.icerde then k.saklandi = true end
    -- Dibinde polis varken "kaybettik" denmez.
    if not k.kayipSoylendi and saat - k.gorunmuyor > 4 and polis.yakin > 25 then
        k.kayipSoylendi = true
        telsiz.vazgec("takip")
        if k.heli and sans(0.45) then
            soyle("heli", k.icerde and "icerde" or "kayip", 3, "kayip", 0, 6)
        elseif ekipYaDaMerkez(0.6) == "ekip" then
            telsiz.bildir({ rol = "ekip", durum = k.tur and sans(0.6) and "kayiparac" or "kayip", oncelik = 3, olay = "kayip", omur = 6, cevap = sans(0.6) and { "merkez", "kayip" } or nil })
        else
            telsiz.bildir({ rol = "merkez", durum = "kayip", oncelik = 3, olay = "kayip", omur = 6 })
        end
        k.sonraki = saat + arasinda(AYAR.aramaArasi)
    end
end

local function gunluguYaz()
    if not AYAR.gunluk then return end
    kaydet(string.format("durum %s | seviye %d kacis %d temas %s | polis %.0f m, 60 m icinde %d, arac %.0f m, heli %s%s | hiz %.0f tur %s ic %s silah %s | yol disi %d yol yok %d",
        telsiz.etiket, k.seviye, k.kacis, tostring(k.temas), polis.yakin, polis.sayi, polis.arac, tostring(k.heli ~= nil),
        polis.sayilamiyor and " (SAYILAMIYOR)" or "", k.hiz, tostring(k.tur), tostring(k.icerde), tostring(ates.silah), k.yolDisi, k.yolYok))
end

local function izle()
    local ben = oyun("PLAYER::PLAYER_PED_ID", "->h")
    if not ben or not vise.native.handle_valid(ben) then return end
    local seviye = oyun("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", ben)
    if not sayiMi(seviye) then return end

    if k.seviye > 0 then
        if oyun("ENTITY::IS_ENTITY_DEAD", "h->b", ben) == true then k.son, k.sonSaat = "oldu", saat
        elseif oyun("PLAYER::IS_PLAYER_BEING_ARRESTED", "h,b->b", ben, true) == true then k.son, k.sonSaat = "yakalandi", saat end
    end
    if seviye <= 0 then
        if k.seviye > 0 then bitir() end
        return
    end

    -- Seviye yükseldi. Polis henüz gelmediyse yalnızca ihbar ağırlaşmış gibi konuşulur.
    if seviye > k.seviye then
        local durum = "seviye" .. math.min(seviye, 5)
        if k.seviye == 0 then
            k = bosKovalamaca()
            polis.sayilamiyor, polis.yakin, polis.sayi, polis.arac, polis.heli, canli = false, UZAK, 0, UZAK, nil, {}
            telsiz.gorevli = SESLER.merkez[math.random(#SESLER.merkez)]
            k.sonraki = saat + arasinda(AYAR.takipArasi)
            durum = atesEdiyor(12) and "silahsesi" or "ihbar"
        elseif not k.temas and seviye <= 2 then
            durum = atesEdiyor(12) and sans(0.5) and "silahsesi" or "once"
        end
        telsiz.bildir({ rol = "merkez", durum = durum, oncelik = 4, olay = "seviye", gecikme = 0.6, omur = 10,
            cevap = not k.temas and AYAR.ekipler and sans(0.6) and { "ekip", "yolda" } or nil })
        kaydet("aranma " .. seviye)
    end
    k.seviye = seviye
    if k.son and saat - k.sonSaat < 20 then return end -- yakalandı ya da öldü; aranmanın bitmesi beklenir

    -- Araç ve hız
    local arac = nil
    if oyun("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", ben, false, false, false) == true then
        arac = oyun("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ben, false)
        if arac and not vise.native.handle_valid(arac) then arac = nil end
    end
    local hiz, onceki = oyun("ENTITY::GET_ENTITY_SPEED", "h->f32", ben), k.hiz
    k.hiz = sayiMi(hiz) and hiz or 0
    if k.hiz < 1.2 then k.durdu = k.durdu or saat else k.durdu = nil end
    local eskiTur, eskiArac, ilkBakis = k.tur, k.arac, not k.bakildi
    k.bakildi = true
    k.tur, k.arac = arac and turu(arac) or nil, arac
    -- Suya değmek yetmez: gerçekten yüzüyor ya da dalmış olmalı.
    local yuzuyor = arac == nil and oyun("PED::IS_PED_SWIMMING", "h->b", ben) == true
    k.sudaBasladi = yuzuyor and (k.sudaBasladi or saat) or nil
    k.dalis = yuzuyor and oyun("PED::IS_PED_SWIMMING_UNDER_WATER", "h->b", ben) == true and (k.dalis or saat) or nil

    local kacis = oyun("LAW::_GET_EVASION_STATE_FOR_PED", "h,i32,b->i32", ben, 0, false)
    if sayiMi(kacis) then k.kacis = kacis end

    -- Çevre saniyede bir taranır
    local x, y, z = yer(ben)
    if x and saat >= k.tara then
        k.tara = saat + 1
        k.icerde = arac == nil and binadaMi(ben)
        cevreyiTara(ben, arac, x, y, z, function()
            if saat - ates.son < 6 then k.yarali = saat end
        end)
        helikopterGuncelle()
    end
    gorusGuncelle()

    if x and (not k.yer or saat - k.yerSaat >= 3) then
        local donus = yonGuncelle(x, y)
        if k.tur == "araba" or k.tur == "motosiklet" then
            if k.hiz > 6 and not yolVar(x, y, z) then
                k.yolDisi = k.yolDisi + 1
                k.yolYok = yolYakin(x, y, z) and 0 or k.yolYok + 1
            elseif k.hiz > 6 then
                k.yolDisi, k.yolYok = 0, 0
            end
        else
            k.yolDisi, k.yolYok = 0, 0
        end
        if donus and k.temas and k.kacis == GORUYOR and k.heli and k.tur and sans(donus == "geri" and 0.6 or 0.3) then
            soyle("heli", donus == "geri" and "yongeri" or "yon", 2, "takip", 0, 3)
        end
    end

    -- Tek seferlik olaylar; yalnızca bir polis o anda görüyorsa
    if eskiTur and not k.tur then k.sonAracli = saat end
    if k.temas and k.kacis == GORUYOR and not k.kayipSoylendi and not ilkBakis then -- ilk bakışta araçta olmak "bindi" demek değildir
        local tur = k.tur
        if saat - k.yarali < 2 and saat - k.yaraliSoylendi > 25 then
            k.yaraliSoylendi = saat
            olay(ekipYaDaMerkez(0.7), "yarali")
        elseif eskiTur and not tur and eskiTur ~= "tekne" then
            olay(ekipYaDaMerkez(0.4), "aractanindi", 0.6)
        elseif (tur == "araba" or tur == "motosiklet") and eskiArac ~= arac then
            local degisti = k.sonArac ~= nil and k.sonArac ~= arac and (eskiTur or saat - k.sonAracli < 25)
            olay("merkez", degisti and "aracdegisti" or "aracabindi", 1)
        elseif tur and tur ~= "tekne" and eskiArac == arac and onceki - k.hiz > 11 and saat - k.kazaSaat > 30 then
            -- Yarım saniyede bu kadar yavaşlamak frenle olmaz: bir yere çarptı.
            k.kazaSaat = saat
            olay(ekipYaDaMerkez(0.6), "kaza", 0.5)
        end
    end

    if k.tur then k.sonArac = arac end

    local etiket = durumBul()
    if etiket ~= telsiz.etiket then
        telsiz.etiket = etiket
        gunluguYaz()
    end
    if saat >= k.sonraki then
        local rol, durum
        if ANONSLAR[etiket] then rol, durum = ANONSLAR[etiket]() end
        k.sonraki = saat + (rol and arasinda(etiket == "arama" and AYAR.aramaArasi or AYAR.takipArasi) or 1.5)
        if rol then soyle(rol, durum, 1, "takip", 0, 4, etiket) end
    end
end

-- Ateş kısa sürdüğü için ayrıca ve daha sık bakılır.
local function atesiIzle()
    local ben = oyun("PLAYER::PLAYER_PED_ID", "->h")
    if not ben or not vise.native.handle_valid(ben) then return end
    if oyun("PED::IS_PED_SHOOTING", "h->b", ben) == true then
        if saat - ates.son > 8 then ates.ilk = saat end
        ates.son = saat
        if saat >= ates.silahSaat then ates.silah, ates.silahSaat = silahTuru(ben), saat + 1 end
    end
end

-- ───────────────────────── Çalışma ─────────────────────────

local bekle, iptalSaat, izlemeSaat, atesSaat = 8, 0, 0, 0

vise.on_tick(function(gecen)
    gecen = gecen or 0
    saat = saat + gecen
    if vise.input.just_pressed(AYAR.tus) then
        telsiz.acik = not telsiz.acik
        telsiz.sustur()
        k = bosKovalamaca()
        pcall(vise.storage.set, "acik", telsiz.acik)
        goster(telsiz.acik and "Joune Turkish Dispatch: Türkçe" or "Joune Turkish Dispatch: orijinal")
    end
    if saat < bekle or not telsiz.acik or not vise.native.available() then return end

    -- Oyunun kendi anonsları konuşmaya başlamadan iptal edilir.
    if saat >= iptalSaat then
        iptalSaat = saat + 0.25
        oyun("AUDIO::CANCEL_ALL_POLICE_REPORTS", "->")
    end
    if saat >= atesSaat then
        atesSaat = saat + 0.05
        atesiIzle()
    end
    if saat >= izlemeSaat then
        izlemeSaat = saat + 0.5
        izle()
    end
    telsiz.ilerle()
end)

vise.ui.on_hud(function()
    if vise.perf.now_ms() >= bildirim.bitis then return end
    vise.ui.draw_rect(24, 246, 260, 38, 0.04, 0.05, 0.08, 0.88, 8.0)
    vise.ui.draw_rect(24, 246, 5, 38, 0.93, 0.28, 0.50, 1.0, 2.0)
    vise.ui.draw_text(42, 256, bildirim.metin, 1.0, 1.0, 1.0, 1.0)
end)

vise.on_unload(telsiz.sustur)

kaydet("yüklendi; " .. AYAR.tus .. " Türkçe / orijinal telsiz arasında geçer")
