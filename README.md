# OnePillBattery (iOS 12 – Rootful – Sileo)

One UI 7 tarzı hap şeklinde pil simgesi. Yüzde pilin içinde yazar.

- Normal: dolu kısım + boş kısım, ortada yüzde
- Şarj: yeşil dolgu + yıldırım + yüzde
- %20 ve altı: kırmızı
- Düşük güç modu: sarı

## Derleme (Mac / Linux / WSL)

1. Theos kur: https://theos.dev/docs/installation
2. iOS 12+ SDK'sını `$THEOS/sdks` içine koy
3. Klasörde:

       make package

   `packages/` içinde `.deb` çıkar.
4. `.deb` dosyasını cihaza at, Filza veya `dpkg -i` ile kur, sonra `killall SpringBoard` (respring).

## Ayarlar

`Tweak.xm` başındaki sabitler: `kPillWidth`, `kPillHeight`, `kFontSize`, `kLowLevel`.

## Notlar

- Ayarlar > Pil > "Pil Yüzdesi" kapatılırsa çift yazı olmaz (yüzde zaten hapın içinde).
- Hedef sınıf: `_UIBatteryView` (iOS 11–12 durum çubuğu). Cihazında simge değişmezse
  FLEX veya class-dump ile durum çubuğunda hangi sınıfın pili çizdiğine bak.
- `control` içindeki `com.yourname` ve `yourname` kısımlarını kendine göre değiştir.
