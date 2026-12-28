// Kurulum programını sahte port klasörleriyle dener. Gerçek port klasörlerine dokunmaz.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;

static class Deneme
{
    // VISE v1.2.0'ın gerçek özet listesi ve imzası
    static readonly byte[] Ozetler = Convert.FromBase64String("MzAxMmIxMjQ2N2VkZDIxNGUyZjM2NDY2NmM1OGU5NWI4NjU0NjVhOTU2OGJlOGMyOTUwMGU1MjRmNTQwYTMxOCAgVklTRS1EZXZlbG9wZXItU0RLLTEuMi4wLXdpbmRvd3MteDY0LnppcAo0MGVhYWU2ZGFjYjUzNjQ0ZDM4OTk0NDA5NGU4NmEzOTNmNzg1ODU0NzMyYmY2OWNlMWQwMWIxMjU4OWIzNGExICBWSVNFLUtlbHZhcm9xLTEuMi4wLXdpbmRvd3MteDY0LnppcAowYzI1N2ZiZGIwYjFmOTU2ZWJkZmJhMzFmNDAyNzIxNmMwNjk4NGI2YzI2ZmIwMzhkYWIyZjlmMzMyMDE0ZWFkICBWSVNFLUxpbnV4LVJ1bm5lci1CdW5kbGUtMS4yLjAtbGludXgteDY0LnRhci5negplYjIwMTY4NTJiMjU1NDhmODUwYjNhZWZlNjk0ZmQ5OTQ1ZjNhNTIwOWJiZWRlNmNiMmZkM2EwMDA1MGQ5MmI0ICBWSVNFLU1hbmFnZXItMS4yLjAtd2luZG93cy14NjQuemlwCjUyODM4ZDJhMTliMWQxMDNmNjRjMjY2NDE4OWI2ODJjMDhmZmE4MmIzOGMyM2Q0YjRkOGFhMGY5ZTZkOTdlZTYgIFZJU0UtUnVubmVyLUJ1bmRsZS0xLjIuMC13aW5kb3dzLXg2NC56aXAK");
    const string Minisig = "untrusted comment: signature from minisign secret key\nRUQoFIylBEuwftGVgfjqp3DJi2R/nkZYQpGN27qU+x44gIQw0GTWZk94wLvfjPWisUXWx+FIbEr/Gwni1RcHBWUD3lHrGCZbDQo=\ntrusted comment: VISE release v1.2.0\ntRzCBY6JQRiVjlJeG8EAyDJrYOUKUho4kjpADLmJLVRUsMY1C++IdEdJm1+zxTD/opDiQxxDOfQMq8v3CD1CAg==\n";
    static int hata, sayi;
    static bool Reddeder(Action a) { try { a(); return false; } catch (ViseHatasi) { return true; } }
    static void Bak(string ad, bool dogru) { sayi++; if (!dogru) { hata++; Console.WriteLine("HATA: " + ad); } }
    static string Yaz(string kok, string yol) { var y = Path.Combine(kok, yol); Directory.CreateDirectory(Path.GetDirectoryName(y)); File.WriteAllText(y, "x"); return Path.GetDirectoryName(y); }
    static void ViseKoy(string k, string surum) { Yaz(k, "vise_core.dll"); Yaz(k, @"plugins\vise-luau.asi"); File.WriteAllText(Path.Combine(k, "vise-bundle.json"), "{\"version\": \"" + surum + "\"}"); }
    static ViseSurum Son = new ViseSurum { Etiket = "v1.2.0", No = new Version(1, 2, 0, 0) };

    static void Bekle(Task t) { var f = new DispatcherFrame(); t.ContinueWith(_ => f.Continue = false, TaskScheduler.FromCurrentSynchronizationContext()); Dispatcher.PushFrame(f); if (t.IsFaulted) throw t.Exception; }
    static void Isle() { Dispatcher.CurrentDispatcher.Invoke(() => { }, DispatcherPriority.ApplicationIdle); }
    static T Oge<T>(Pencere p, string ad) where T : class { return (T)p.W.FindName(ad); }
    static void Bas(Pencere p, string ad) { Oge<Button>(p, ad).RaiseEvent(new RoutedEventArgs(System.Windows.Controls.Primitives.ButtonBase.ClickEvent)); Isle(); }
    static void Resim(Pencere p, string dosya)
    {
        Isle();
        var g = (FrameworkElement)p.W.Content;
        var r = new RenderTargetBitmap((int)(g.ActualWidth * 1.5), (int)(g.ActualHeight * 1.5), 144, 144, PixelFormats.Pbgra32);
        r.Render(g);
        var e = new PngBitmapEncoder(); e.Frames.Add(BitmapFrame.Create(r));
        using (var f = File.Create(dosya)) e.Save(f);
    }

    static void ImzaTestleri()
    {
        Func<byte[], string> onalti = b => BitConverter.ToString(b).Replace("-", "").ToLowerInvariant();
        Bak("BLAKE2b abc", onalti(Blake2b.Ozet(Encoding.ASCII.GetBytes("abc"))) == "ba80a53f981c4d0d6a2797b69f12f6e94c212f14685ac4b74b12bb6fdbffa2d17d87c5392aab792dc252d5de4533cc9518d38aa8dbf1925ab92386edd4009923");
        Bak("BLAKE2b boş", onalti(Blake2b.Ozet(new byte[0])) == "786a02f742015903c6c6fd852552d272912f4740e15847618a86e217f71f5419d25e1031afee585313896444934eb04b903a685b1448b755d56f701afe9be2ce");
        Bak("BLAKE2b tam blok", onalti(Blake2b.Ozet(new byte[256])) == "ec9c6b301a6c98946d742a74710e658f0243e0e6d3525f4afa94dfc2395456fa54ebe5ef0f413b5a9abfe6501dabb4b9a0fbca164d6cd80b1e79dbbed8d4202e");
        Bak("BLAKE2b 300 bayt", onalti(Blake2b.Ozet(Enumerable.Range(0, 300).Select(x => (byte)x).ToArray())) == "d9cf5983dc6b34c0fa1f0226926855ad3eccd2bcdcd8f8053b9a80664d33b5afcc32fd21c70ea14f4ef50ca97c3203c4d1803159f0e01bb6cb1d1c83db52b63c");
        Bak("gerçek VISE imzası geçerli", Imza.Dogrula(Ozetler, Minisig, Imza.ViseAnahtari) == "VISE release v1.2.0");
        var s = Vise.Sec("v1.2.0", Ozetler, Minisig);
        Bak("Windows paketi seçildi", s.Ozet == "52838d2a19b1d103f64c2664189b682c08ffa82b38c23d4b4d8aa0f9e6d97ee6" && s.Adres.EndsWith("/v1.2.0/VISE-Runner-Bundle-1.2.0-windows-x64.zip"));
        // Saldırı: tek bit değişse, başka sürüme yapıştırılsa, başka anahtarla imzalansa geçmemeli
        for (int i = 0; i < Ozetler.Length; i += 97) { var b = (byte[])Ozetler.Clone(); b[i] ^= 1; Bak("değişmiş özet listesi " + i, Imza.Dogrula(b, Minisig, Imza.ViseAnahtari) == null); }
        Bak("eski imza yeni sürüme yapıştırılamaz", Reddeder(() => Vise.Sec("v9.9.9", Ozetler, Minisig)));
        Bak("açıklama değiştirilemez", Imza.Dogrula(Ozetler, Minisig.Replace("release v1.2.0", "release v9.9.9"), Imza.ViseAnahtari) == null);
        var satir = Minisig.Split('\n');
        foreach (var n in new[] { 1, 3 }) { var k = Convert.FromBase64String(satir[n]); k[k.Length - 1] ^= 1; var t = (string[])satir.Clone(); t[n] = Convert.ToBase64String(k); Bak("bozuk imza satırı " + n, Imza.Dogrula(Ozetler, string.Join("\n", t), Imza.ViseAnahtari) == null); }
        var a = Convert.FromBase64String(Imza.ViseAnahtari); a[20] ^= 1; Bak("başka anahtar", Imza.Dogrula(Ozetler, Minisig, Convert.ToBase64String(a)) == null);
        foreach (var c in new[] { "", "\n\n\n\n", "a\nb\nc\nd", "x\nAAAA\ntrusted comment: y\nAAAA", "x\n!!\ntrusted comment: y\n!!" }) Bak("çöp imza", Imza.Dogrula(Ozetler, c, Imza.ViseAnahtari) == null);
    }

    // Klasör adı komut gibi yazılmış olsa da yalnızca klasör adıdır
    static void KomutTestleri(string kok)
    {
        var kurucu = Path.Combine(kok, "sahte.cmd"); Directory.CreateDirectory(kok); File.WriteAllText(kurucu, "@echo off\r\nsetlocal DisableDelayedExpansion\r\n>\"%~2\\gelen.txt\" echo tamam\r\nexit /b 0\r\n");
        foreach (var ad in new[] { "a & md PWNED & rem", "%TEMP%", "100% ^ (oyun)!", "Türkçe ğüşı", "a' ; calc" }) { var d = Yaz(kok, @"k\" + ad + @"\vodka.exe"); Vise.KurucuyuCalistir(kurucu, d); Bak("klasör adı komut sayılmaz: " + ad, File.Exists(Path.Combine(d, "gelen.txt"))); }
        Bak("komut kaçmadı", !Directory.GetDirectories(kok, "PWNED*", SearchOption.AllDirectories).Any());
    }

    [STAThread]
    static int Main(string[] arg)
    {
        var kok = Path.Combine(Path.GetFullPath(arg[0]), "t" + Guid.NewGuid().ToString("N").Substring(0, 6));
        var resim = arg[0];
        Program.DllKoru(); ImzaTestleri(); KomutTestleri(Path.Combine(kok, "komut"));
        // 1. Her port doğru tanınıyor mu? Başlatıcı ve kurucular port sayılmamalı.
        var beklenen = new Dictionary<string, string> {
            { @"VODKA\vodka.exe", "VODKA" }, { @"VC\vodka-continued.exe", "Vodka Continued" }, { @"vodka-rdna\vodka.exe", "VODKA-RDNA" }, { @"Teq\tequila.exe", "Tequila" },
            { @"LarpMoreBetter-0.9.1\larp.exe", "Larp More Better" }, { @"x1\lmb.exe", "Larp More Better" }, { @"CNF-Larp\bin\larp.exe", "LarpCity / CNF-Larp" }, { @"CNF-Larp-AMD\bin\larp.exe", "Larp-AMD" },
            { @"g\GIMZZY\larp.exe", "GIMZZY" }, { @"x2\larpsandwich.exe", "LarpSandwich" }, { @"VIctoryBogdy\launcher\versions\2.5\victory-amd.exe", "VIctory-Bogdy" }, { @"x3\target\release\victory.exe", "VIctory" },
            { @"x4\revictory.exe", "ReVIctory" }, { @"x5\darner.exe", "Darner" }, { @"x6\Foxhound.exe", "FoxHound" }, { @"x7\bin\minixs.exe", "MiniXS" }, { @"kel\vise_kelvaroq_hook.dll", "Kelvaroq / Coroq" }, { @"x8\vivid.exe", null },
            { @"y1\leila.exe", "Leila" }, { @"y2\bin\clancy.exe", "Clancy" }, { @"su\versions\v3.0.0\suspect-classic.exe", "Suspect Classic" }, { @"y3\JustCity.exe", "JustCity" }, { @"y4\bin\DarlingLucia.exe", "DarlingLucia" },
            { @"y5\revive-runtime.exe", "Project ReVIve" }, { @"y6\bin\yotikz.exe", "yotikz" }, { @"y7\VCRR\bin\vcrr.exe", "VCRR" }, { @"y8\bin\kestrel-next.exe", "Kestrel-Next" }, { @"y9\palmline.exe", "Palmline" },
            { @"z1\bin\jaxe.exe", "jaxe" }, { @"z2\bin\hustler.exe", "Hustler / CoinTosser" }, { @"LarpSandwich\bin\hustler.exe", "LarpSandwich" }, { @"Anachronic-1.0.3\vodka.exe", "Anachronic" }, { @"GimzzyLarpV5\bin\larp.exe", "GIMZZY" } };
        foreach (var b in beklenen) { var d = Yaz(kok, b.Key); var p = Portlar.Tani(d); Bak("tanima " + b.Key + " -> " + (p == null ? "yok" : p.Ad), p != null && p.Ad == b.Value); }
        foreach (var y in new[] { @"n1\vodka-launcher.exe", @"n2\Install-VISE.exe", @"n3\AmericasLauncher.exe", @"n4\game_scarlett_master.exe", @"n5\GTA6.exe", @"n6\vodka-continued-Setup.exe", @"n7\kelvaroq-engine.exe", @"n8\notepad.exe", @"n9\Clancy Launcher.exe", @"n10\clancy-crash-dump.exe", @"n11\DarlingLucia Launcher.exe", @"n12\vcrr-launcher.exe", @"n13\revive.exe", @"n14\coroq-engine.exe", @"n15\Suspect-Launcher.exe" })
            Bak("port sayilmamali " + y, Portlar.Tani(Yaz(kok, y)) == null);
        Bak("alt klasor bin", Portlar.Coz(Path.Combine(kok, "CNF-Larp")).Klasor == Path.Combine(kok, @"CNF-Larp\bin"));
        Bak("alt klasor target", Portlar.Coz(Path.Combine(kok, "x3")).Klasor == Path.Combine(kok, @"x3\target\release"));
        // Ana klasördeki aynı adlı program yalnızca başlatıcı: mod bin içine gitmeli
        foreach (var o in new[] { @"y6\Yotikz.exe", @"LarpSandwich\LarpSandwich.exe", @"GimzzyLarpV5\GimzzyLarp.exe" }) { var k0 = Yaz(kok, o); Bak("bin once " + o, Portlar.Coz(k0).Klasor == Path.Combine(k0, "bin")); }
        Bak("VCRR ust klasor", Portlar.Coz(Path.Combine(kok, "y7")).Klasor.Equals(Path.Combine(kok, @"y7\VCRR\bin"), StringComparison.OrdinalIgnoreCase));
        Bak("yok klasor", Portlar.Coz(Path.Combine(kok, "yok")) == null && Portlar.Coz("") == null && Portlar.Coz("C:\\a|b") == null);
        // 2. Başlatıcı ayarlarından ve klasörlerden bulma
        string yerel = Path.Combine(kok, "Y"), gezici = Path.Combine(kok, "G"), masa = Path.Combine(kok, "M");
        var tasinan = Yaz(kok, @"baska yer\VODKA ü\vodka.exe"); Yaz(gezici, @"app.skuza.vodka\a"); File.WriteAllText(Path.Combine(gezici, @"app.skuza.vodka\launcher-config.json"), "{\"paths\":{\"larpExe\":\"" + Path.Combine(tasinan, "vodka.exe").Replace("\\", "\\\\") + "\"}}");
        Yaz(yerel, @"AmericasLauncher\sources\darner\target\release\darner.exe"); Yaz(yerel, @"CNF-Larp\bin\larp.exe"); Yaz(masa, @"Oyunlar\LarpMoreBetter-0.9.1\larp.exe"); Yaz(yerel, @"VIctoryBogdy\launcher\versions\2.5\victory-amd.exe"); Yaz(yerel, @"tequila-n\tequila.exe"); Yaz(yerel, @"Programs\ReVIve\revive-runtime.exe"); Yaz(masa, @"Clancy-3.1.0\bin\clancy.exe"); Yaz(masa, @"Clancy-3.1.0\Clancy Launcher.exe");
        var kel = Path.Combine(kok, "kel"); Yaz(gezici, @"Kelvaroq\settings\x"); File.WriteAllText(Path.Combine(gezici, @"Kelvaroq\settings\x"), "{\"h\":\"" + Path.Combine(kel, "vise_kelvaroq_hook.dll").Replace("\\", "\\\\") + "\"}");
        var bul = Portlar.Bul(yerel, gezici, new[] { masa }, false, 4000);
        Bak("bulunan: " + string.Join(", ", bul.Select(b => b.Port.Ad)), bul.Count == 9 && bul[0].Klasor == tasinan && new[] { "VODKA", "Kelvaroq / Coroq", "LarpCity / CNF-Larp", "VIctory-Bogdy", "Darner", "Larp More Better", "Tequila", "Project ReVIve", "Clancy" }.All(a => bul.Any(b => b.Port.Ad == a)));
        // 3. Kurma, eski ses temizliği, yedek, kaldırma
        foreach (var b in new[] { bul.First(x => x.Port.Ad == "LarpCity / CNF-Larp").Klasor, kel })
        {
            string s = Path.Combine(b, "scripts"), betik = Path.Combine(s, Kurucu.Mod + ".luau");
            Yaz(s, Kurucu.Mod + @"\eski.wav"); Yaz(s, Kurucu.Mod + @"\not.txt"); Yaz(s, @"BaskaMod.luau"); Yaz(s, @"BaskaMod\ses.wav"); Yaz(s, Kurucu.Mod + ".luau"); Yaz(s, @".disabled\" + Kurucu.Mod + ".luau");
            var yedek = Kurucu.Kur(b);
            Bak("yedek alindi", yedek != null && File.ReadAllText(yedek) == "x"); Bak("kuruldu", Kurucu.KuruluMu(b) && Kurucu.Dosyalar().All(a => File.Exists(Path.Combine(b, a))));
            Bak("eski ses silindi", !File.Exists(Path.Combine(s, Kurucu.Mod, "eski.wav"))); Bak("kapali kopya silindi", !File.Exists(Path.Combine(s, ".disabled", Kurucu.Mod + ".luau"))); Bak("ikinci kurulum yedeksiz", Kurucu.Kur(b) == null);
            Kurucu.Kaldir(b); Bak("kaldirildi", !File.Exists(betik)); Bak("yabanci dosyalar duruyor", File.Exists(Path.Combine(s, Kurucu.Mod, "not.txt")) && File.Exists(Path.Combine(s, "BaskaMod.luau")) && File.Exists(Path.Combine(s, @"BaskaMod\ses.wav")));
        }
        bool red = false; try { Kurucu.Kur(Path.Combine(kok, "n8")); } catch (InvalidOperationException) { red = true; } Bak("port olmayan klasore kurmaz", red);
        // 4. Pencere
        SynchronizationContext.SetSynchronizationContext(new DispatcherSynchronizationContext());
        ViseKoy(tasinan, "1.1.0"); var larp = bul.First(x => x.Port.Ad == "LarpCity / CNF-Larp").Klasor;
        var w = new Pencere(() => bul, _ => Task.FromResult(Son)); w.W.ShowActivated = false; w.W.Left = -4000; w.W.WindowStartupLocation = WindowStartupLocation.Manual; w.W.Show();
        var son = DateTime.Now.AddSeconds(5); while (Oge<Border>(w, "Soru").Visibility != Visibility.Visible && DateTime.Now < son) { Isle(); Thread.Sleep(20); }
        Bak("vodka eski VISE sorusu", Oge<Border>(w, "Soru").Visibility == Visibility.Visible && Oge<TextBlock>(w, "SoruMetin").Text.Contains("1.2.0")); Resim(w, Path.Combine(resim, "soru.png"));
        Bas(w, "Hayir"); Resim(w, Path.Combine(resim, "ana.png"));
        Bak("liste", Oge<ComboBox>(w, "PortSec").Items.Count >= 17); Bak("secili klasor", w.Klasor == tasinan); Bak("kur acik", Oge<Button>(w, "Kur").IsEnabled);
        Bas(w, "Kur"); Bak("pencereden kuruldu", Kurucu.KuruluMu(tasinan)); Bas(w, "Evet"); Resim(w, Path.Combine(resim, "kurulu.png")); Bas(w, "Kaldir"); Bas(w, "Evet"); Bak("pencereden kaldirildi", !Kurucu.KuruluMu(tasinan));
        var c = Oge<ComboBox>(w, "PortSec"); int i = c.Items.Cast<ComboBoxItem>().ToList().FindIndex(o => ((string)o.Content) == "Palmline"); c.SelectedIndex = i; Isle();
        Bak("bulunamayan port kur kapali", i > 0 && !Oge<Button>(w, "Kur").IsEnabled && w.Klasor == null); Resim(w, Path.Combine(resim, "yok.png"));
        Bak("yanlis klasor", !w.KlasorAyarla(Path.Combine(kok, "n8"))); Bak("elle secim", w.KlasorAyarla(Path.Combine(kok, "Teq")) && w.Klasor == Path.Combine(kok, "Teq")); Isle(); if (Oge<Border>(w, "Soru").Visibility == Visibility.Visible) Bas(w, "Hayir");
        Bak("VISE'siz portta VISE kur dugmesi", Oge<Button>(w, "ViseDugme").Visibility == Visibility.Visible);
        i = c.Items.Cast<ComboBoxItem>().ToList().FindIndex(o => ((string)o.Content).StartsWith("Kelvaroq")); ViseKoy(kel, "1.2.0"); c.SelectedIndex = i; Isle(); Bak("kelvaroq VISE dugmesi yok", w.Klasor == kel && Oge<Button>(w, "ViseDugme").Visibility != Visibility.Visible && Oge<Button>(w, "Kur").IsEnabled);
        c.IsDropDownOpen = true; Isle(); Thread.Sleep(250); Isle(); var pop = (System.Windows.Controls.Primitives.Popup)c.Template.FindName("PART_Popup", c); var g = (FrameworkElement)pop.Child; var rt = new RenderTargetBitmap((int)(g.ActualWidth * 1.5), (int)(g.ActualHeight * 1.5), 144, 144, PixelFormats.Pbgra32); rt.Render(g); var en = new PngBitmapEncoder(); en.Frames.Add(BitmapFrame.Create(rt)); using (var f = File.Create(Path.Combine(resim, "liste.png"))) en.Save(f);
        c.IsDropDownOpen = false; w.W.Close();
        // 5. Bu bilgisayardaki gerçek portlar (yalnızca okuma)
        var saat = System.Diagnostics.Stopwatch.StartNew(); foreach (var b in Program.PortBul()) Console.WriteLine("bu PC: " + b.Port.Ad + " | VISE " + Vise.Yaz(Kurucu.ViseSurumu(b.Klasor)) + " | " + b.Klasor.Substring(0, 3) + "..." + Path.GetFileName(b.Klasor)); Console.WriteLine("arama " + saat.ElapsedMilliseconds + " ms");
        // 6. İstenirse gerçek VISE'ı sahte bir porta kurar
        if (arg.Length > 1)
        {
            var hedef = Yaz(kok, @"gercek\CNF-Larp\bin\larp.exe"); File.Copy(typeof(Deneme).Assembly.Location, Path.Combine(hedef, "larp.exe"), true);
            var s = Task.Run(() => Vise.SonSurum(CancellationToken.None)).Result; Task.Run(() => Vise.Kur(s, hedef, new Progress<double>(), () => { }, CancellationToken.None)).Wait();
            Bak("gercek VISE kurulumu", Kurucu.ViseVarMi(hedef) && Kurucu.ViseSurumu(hedef) == s.No && File.Exists(Path.Combine(hedef, "xinput1_4.dll"))); Kurucu.Kur(hedef); Bak("VISE ustune mod", Kurucu.KuruluMu(hedef)); Console.WriteLine("gercek VISE " + Vise.Yaz(s.No) + " LarpCity klasorune kuruldu");
        }
        try { Directory.Delete(kok, true); } catch (IOException) { }
        Console.WriteLine(sayi + " kontrol, " + hata + " hata"); return hata;
    }
}
