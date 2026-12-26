# Piórko Linux 0.1.6: GRUB, Secure Boot i aktualizacje

Wersja 0.1.6 zmienia rozruch i chroni pliki Piórka przed aktualizacjami
Debiana. Zmiany dla użytkownika opisuje README („Zmiany w 0.1.6”).
Tutaj są szczegóły i wyniki testów.

## Co zmieniono

### Nośnik (iso.sh)

`grub-mkrescue` zastąpił `iso.sh`. Obraz zawiera:

- BIOS: `boot/grub/i386-pc/eltorito.img` (El Torito) i MBR
  `boot_hybrid.img`, więc ISO startuje także z pendrive'a;
- UEFI: `EFI/BOOT/BOOTX64.EFI` (podpisany shim Debiana), `grubx64.efi`
  (podpisany `gcdx64.efi.signed`), `mmx64.efi` i `grub.cfg`, a także
  ten sam zestaw w obrazie FAT `boot/grub/efi.img` (partycja EFI);
- `/.disk/info` i znacznik `/.disk/piorko-<uuid>`. Podpisany GRUB szuka
  nośnika po `/.disk/info`, gdy firmware nie poda mu `$cmdpath`. Tak było
  w VirtualBoxie przy starcie z obrazu zapisanego na dysk.

Podpisany GRUB ma wbudowane gfxmenu i png, więc motyw menu działa także
przy Secure Boot.

### Instalacja (Calamares)

- `bootloader.conf`: `efiBootloaderId: "piorko"`, `installEFIFallback: false`.
  Fallback Calamaresa kopiował sam `grubx64.efi` do `EFI/boot/bootx64.efi`,
  a przy Secure Boot to nie działa.
- Nowy krok `piorko-boot` (`/usr/lib/piorko/calamares-boot`) po module
  bootloader:
  - UEFI: kopiuje shim (jako `BOOTX64.EFI`), `grubx64.efi`, `mmx64.efi`
    i `grub.cfg` z `EFI/piorko` do `EFI/BOOT`. Ustawia
    `grub2/force_efi_extra_removable`, więc aktualizacje GRUB-a odświeżają
    tę kopię;
  - BIOS: usuwa shim-signed, shim-helpers-amd64-signed, shim-signed-common,
    shim-unsigned, grub-efi-amd64-signed i mokutil. grub-efi-amd64-signed
    jest w Debianie 13 pakietem chronionym, więc potrzebne jest
    `--force-remove-protected`.
- Po instalacji `calamares-apt done` usuwa moduł i skrypt.

### GRUB w zainstalowanym systemie

- `GRUB_DISTRIBUTOR="Piorko Linux"` zostaje, bo z niego powstaje nazwa
  katalogu EFI (`piorko`, tylko ASCII). Nazwę w menu zmienia
  `/etc/grub.d/10_piorko`: uruchamia `10_linux` i zamienia „Piorko Linux
  GNU/Linux” na „Piórko Linux”. `10_linux` ma dpkg-statoverride 644, więc
  aktualizacja grub-common go nie włączy.
- `GRUB_DISABLE_OS_PROBER=false`: os-prober jest w systemie, a teraz GRUB
  go używa.
- piorko.cfg nie dopisuje `splash`. W 0.1.5 jądro dostawało go dwa razy,
  bo Calamares już wpisuje `quiet splash`.

### Pliki chronione przed aktualizacjami (divert.sh)

`dpkg --verify` na 0.1.5 pokazał pliki pakietów Debiana zmienione przez
Piórko. Zwykła aktualizacja pakietu je nadpisuje. Ponowna instalacja
base-files przywracała w 0.1.5 `PRETTY_NAME="Debian GNU/Linux 13 (trixie)"`.
Funkcja `piorko_keep` ustawia lokalne przekierowanie dpkg-divert
(`--no-rename`) do `/usr/share/piorko/debian/<ścieżka>`:

| Plik | Pakiet |
|---|---|
| `/usr/lib/os-release` | base-files |
| tapety `Next/contents/images{,_dark}/*.png` i `metadata.json` | plasma-workspace-wallpapers / plasma-workspace |
| `defaultPanel/contents/layout.js` | plasma-desktop |
| `kglobalaccel/org.kde.plasma-systemmonitor.desktop` | plasma-systemmonitor |

Oryginały KDE są teraz w `/usr/share/piorko/debian/...`, a nie w katalogu
`kde-original`. Konfiguracje (conffiles: pam.d/sddm, plymouthd.conf,
zramswap) dpkg sam zachowuje przy aktualizacji. Przekierowania nie dotyczą
plików Calamaresa, który po instalacji jest usuwany.

## Testy

VirtualBox 7.2.24. Secure Boot włączony przez `modifynvram`
(`enrollmssignatures`, `enrollorclpk`). Baza db zawiera Microsoft UEFI CA
2011 i 2023.

| Test | Wynik |
|---|---|
| `tests/run.sh` (Windows i Linux w maszynie budującej) | Błędy 0 |
| `verify.sh` na zbudowanym ISO | OK |
| Nośnik jako DVD, UEFI z Secure Boot | menu z motywem, Live startuje, `SecureBoot enabled` |
| Nośnik zapisany na dysk (jak `dd` na pendrive), UEFI z Secure Boot | menu, pulpit Live |
| Nośnik jako DVD i jako dysk, BIOS | menu, Live |
| Instalacja UEFI z Secure Boot, „Wyczyść dysk” | zakończona, prośba o wyjęcie nośnika, menu „Piórko Linux” |
| Zainstalowany system | `SecureBoot enabled`, lockdown `integrity`, jedno `splash`, wpis `Boot0003* piorko` → `\EFI\piorko\shimx64.efi`, kopia w `EFI/BOOT` |
| Reinstalacja base-files, grub-common, grub-efi-amd64-signed, shim-signed, plasma-workspace, plasma-desktop, plasma-systemmonitor | `PRETTY_NAME` Piórka, tapeta i panel Piórka, skrót Alt+Shift+Esc, `10_linux` nadal 644, menu „Piórko Linux”, `EFI/BOOT` odświeżone |
| Wyczyszczona NVRAM (brak wpisu piorko), Secure Boot włączony | start z `EFI/BOOT/BOOTX64.EFI` do ekranu logowania; fbx64 dodał wpis z BOOTX64.CSV |
| Instalacja BIOS, „Wyczyść dysk” (MBR) | zakończona po poprawkach (niżej): pakiety Secure Boot usunięte, menu „Piórko Linux”, jedno `splash`, brak nieudanych usług |

Przy Secure Boot `/sys/power/disk` pokazuje `[disabled]`, a logind
`CanHibernate=na`. Hibernacja jest wtedy niedostępna. Tak działa jądro
Debiana w trybie lockdown.

### Instalacja BIOS i dwa błędy instalatora

1. Pierwsze ISO 0.1.6 przerwało instalację BIOS na kroku `piorko-boot`.
   dpkg odmówił usunięcia chronionego grub-efi-amd64-signed. Pomogło
   `--force-remove-protected`. Potem `dpkg-query` kończył się kodem 1 dla
   pakietów już usuniętych z bazy, więc skrypt łapie ten błąd sam.
2. Drugie ISO przerwało instalację na `calamares-bootloader-config` z
   komunikatem „Expected one Calamares target”. Calamares tworzy katalog
   `/tmp/calamares-root-XXXXXXXX` z liter, cyfr i `_` (tu: `su9_fvah`),
   a `bootloader-config.sh` przyjmował tylko litery i cyfry. Błąd był już
   w 0.1.5 i wcześniejszych. Pojawiał się losowo, przy około co piątej
   instalacji, niezależnie od BIOS czy UEFI. `calamares-apt` i
   `calamares-boot` miały już poprawny wzorzec. Test „Calamares: katalog
   celu z podkreślnikiem” sprawdza teraz wszystkie trzy skrypty.

Po obu poprawkach instalacja BIOS przeszła do końca (pomocnik poprawiony
w działającym Live drugiego ISO), a system wystartował z menu
„Piórko Linux”.

## Czego nie sprawdzono

- Pendrive kopiowany plikowo (Rufus w trybie ISO, FAT32) na prawdziwym
  sprzęcie. Do sprawdzenia na HP.
- Ventoy z Secure Boot wymaga zapisania własnego klucza Ventoya (MOK).
  To ograniczenie Ventoya, nie obrazu.
- Moduły DKMS przy Secure Boot (VirtualBox, NVIDIA): zapis klucza MOK
  przez `mokutil --import` nie był testowany.
- Podwójny rozruch z Windows (os-prober) na sprzęcie.

## Obraz końcowy

`out/piorko-0.1.6-amd64.iso`, SHA-256
`7861953e8c597aad7804427bb782240ece13c6daf434d0b4fa3e2966b8619988`.
Zbudowany z obiema poprawkami instalatora i z `divert.sh` w wersji
`--no-rename` (bez ostrzeżenia dpkg-divert o pakiecie Essential).
Przeszedł `tests/run.sh` i `verify.sh` w maszynie budującej. Pod Secure
Boot w VirtualBoxie Live startuje (`SecureBoot enabled`, certyfikat
Debian Secure Boot CA), a obraz zawiera poprawiony
`calamares-bootloader-config` i `calamares-boot`. Pełne instalacje
opisane wyżej wykonano z dwóch wcześniejszych budów 0.1.6. Różnią się od
obrazu końcowego tylko tymi poprawkami.

Względem 0.1.5 lista pakietów różni się tylko o grub-efi-amd64-signed,
mokutil, shim-helpers-amd64-signed, shim-signed, shim-signed-common
i shim-unsigned.
