# Piórko Linux 0.1.5 – testy na HP Pavilion 17

Pomiary wykonano na zainstalowanym 0.1.4.2, AMD A8-5550M, Radeon HD 8550G
(1002:990d, radeon), Plasma Wayland z KWin QPainter, ekran 1600 × 900.
Wersja 0.1.5 jest w przygotowaniu. Lista `profile/package-lists/0.1.5.list.preview`
pozostaje poza kompilacją 0.1.4.2. Przy zmianie wersji obrazu należy przenieść
jej zawartość do hardware.list.chroot i zweryfikować manifest nowego ISO.

## Wideo

Na HP zainstalowano mesa-va-drivers 25.0.7-2+deb13u1 i vainfo 2.22.0+ds1-2.
VA-API udostępnia dekodowanie H.264. W odczycie vainfo brak VP9 i AV1.
W spoczynku bez Firefoksa i Monitora systemowego CPU wyniósł 0,18%,
a użycie RAM (MemTotal minus MemAvailable) 1608–1609 MiB.

mpv 0.40, testsrc2 H.264 1920 × 1080 ok. 30 kl./s, 750 klatek bez dźwięku.
Okno zadane jako 1280 × 720. Pomiar całego CPU przez 20 s po 2 s rozgrzewki.
Licznik pominięć mpv obejmuje cały czas odtwarzania, także poza pomiarem CPU.

| Wyjście | Dekoder | CPU średnio | Szczyt 1 s | Pominięcia | Koniec filmu |
|---|---|---:|---:|---:|---|
| gpu (llvmpipe) | CPU | 94,54% | 98,00% | 118 | przerwano |
| gpu (llvmpipe) | vaapi-copy | 96,03% | 98,76% | 59 | przerwano |
| wlshm | CPU | 40,72% | 43,40% | 0 | osiągnięty |
| wlshm | vaapi-copy | 38,65% | 42,35% | 0 | osiągnięty |

W obu próbach OpenGL odtwarzacz przekroczył dodatkowe 5 s i został zatrzymany.
Największą różnicę dała zmiana wyjścia. Różnica 2,07 punktu procentowego
między dekoderami na wlshm wymaga powtórzeń. Pojedynczy przebieg każdego
wariantu nie rozstrzyga o płynności wszystkich filmów ani o zużyciu energii.

### Powtórzenie w Konsoli na Waylandzie

W katalogu debug uruchom poniższe polecenia. Do utworzenia pliku użyj
katalogu z wolnymi 60 MiB i bez wcześniejszego probe.mp4.

```bash
vainfo --display drm --device /dev/dri/renderD128
python3 wydajnosc.py
mpv --no-config --no-audio --frames=750 --ovc=libx264 --ovcopts=preset=ultrafast,crf=22,threads=3 --o=probe.mp4 'av://lavfi:testsrc2=size=1920x1080:rate=30:duration=25'
for vo in gpu wlshm; do
    for decoder in no vaapi-copy; do
        python3 wydajnosc.py --video probe.mp4 --vo "$vo" --hwdec "$decoder"
    done
done
mpv --no-config --include=./mpv-015.conf --profile=piorko-hp probe.mp4
```

Profil jest opcjonalny. Sprawdź komunikat „Using hardware decoding (vaapi-copy)”.
Nie zmienia ustawień Firefoksa ani innych kart graficznych.

Na testowym HP profil jest w katalogu użytkownika. Aby użyć go dla jednego
filmu, w Konsoli wpisz poniższe polecenie z właściwą ścieżką do pliku.

```bash
mpv --include="$HOME/piorko-015-1237/mpv-015.conf" --profile=piorko-hp -- "/ścieżka/do/filmu.mp4"
```

## YouTube w Firefoksie

Użytkownik potwierdził kodek av01 (AV1) oraz 1280 × 720 przy 24 kl./s.
Druga podana wartość to 1112 × 626. Licznik pokazywał 1338 pominiętych
klatek. Bez stanu początkowego i liczby wszystkich klatek nie da się
obliczyć odsetka ani przypisać tych pominięć do 20 s. Próba 1080p
pozostaje do wykonania. Po potwierdzeniu kodeka przez 20 s
cały system zużywał średnio 64,73% CPU, ze szczytem 73,90% w ciągu sekundy.
RAM na początku i końcu próby wyniósł 2554 i 2543 MiB. Ekran był odblokowany.
Sterownik r600 nie udostępnia profilu VA-API dla AV1. Ten film i syntetyczny
klip mpv mają różną treść oraz kodek. Do oceny wpływu kodeka potrzebna
jest próba tego samego fragmentu w H.264 w tej samej przeglądarce.

### Porównanie dwóch okien Firefoksa na HP

| Godzina na HP | Próba | Średnie CPU | Szczyt 1 s | RAM na początku i końcu |
|---|---|---:|---:|---:|
| 12:52:15–12:52:35 | Zwykły profil, próba AV1 | 56,90% | 71,14% | 2636–2636 MiB |
| 12:56:09–12:56:29 | Potwierdzone avc1 (H.264), 720p24 | 51,34% | 75,25% | 3488–3503 MiB |

Druga próba dała średnią niższą o 5,56 p.p. i wyższy szczyt o 4,11 p.p.
Obie próbki obejmują cały system. Drugie okno działało w osobnej instancji
Firefoksa. Nie potwierdzono użycia dekodera sprzętowego w przeglądarce.
Brakuje par odczytów licznika klatek na początku i końcu obu pomiarów.

## Rozruch i dysk

Jeden rozruch dał 18,228 s jądra z initramfs i 5,868 s usług do graphical.target.
Łącznie 24,096 s bez firmware. Usługa plasmashell była aktywna po 32,552 s.
W dmesg fb0 Radeona pojawił się po 8,298 s, następny wpis (amdgpu)
po 16,275 s, Btrfs po 17,341 s, montowanie ext4 po 17,938 s.
Oba identyfikatory root i resume wskazują istniejące partycje.
Jedyna karta jest przypisana do radeon. amdgpu jest załadowany bez
przypisanego urządzenia. Sama luka w dzienniku nie wskazuje przyczyny.
Kolejny test to porównanie zwykłych startów z jednorazowym pominięciem
amdgpu na tym HP, po uzgodnieniu restartu. Bez globalnej blokady w ISO.

Patriot P210 512 GB, SMART PASSED, 12 607 h. Atrybuty 5, 160 i 197
wynoszą zero, licznik CRC (199) wynosi 2, licznik błędów ext4 wynosi 0.
Sprawdzić przyrost CRC po kolejnych cyklach uśpienia. Polityka SATA
med_power_with_dipm pozostaje bez zmian.

## Instalacja UEFI w VirtualBoxie

24 grudnia 2026 zainstalowano `out/piorko-0.1.5-amd64.iso` (SHA256
013e91c8…052bea) w VirtualBoxie 7.2: firmware EFI, Secure Boot wyłączony,
pusty dysk 32 GiB, opcja „Wyczyść dysk”. Instalator domyślnie wybrał
Europe/Warsaw, język polski i klawiaturę polską. Instalacja trwała około
4 minut i przeszła wszystkie 38 kroków.

Calamares uruchomił `grub-install --target=x86_64-efi --bootloader-id=piorko`.
Po odłączeniu ISO system wystartował z dysku przez GRUB-a z motywem Piórka.
Sesja Plazmy działała na Waylandzie (maszyna nie dostaje ustawienia
QPainter). Wynik w zainstalowanym systemie:

- ESP `/dev/sda1` (vfat, 300 MiB) zawiera tylko `EFI/piorko/grubx64.efi`
  i zapasowy `EFI/boot/bootx64.efi`.
- Pierwszy wpis NVRAM, `piorko`, wskazuje `\EFI\piorko\grubx64.efi`.
- `dpkg-reconfigure grub-efi-amd64`, czyli ta sama ścieżka co przy
  aktualizacji pakietu, przeinstalował GRUB-a w `EFI/piorko`. Katalog
  `EFI/debian` się nie pojawił.
- PRETTY_NAME to „Piórko Linux 0.1.5 (Debian 13)”, strefa Europe/Warsaw,
  LANG pl_PL.UTF-8, układ X11 pl, NTP aktywne.
- Instalator usunął xorriso, mtools, live-boot, live-config, live-tools
  i Calamares.
- `systemctl --failed` nic nie zgłosił, ani dla systemu, ani dla
  użytkownika. NetworkManager miał pełną łączność.

Uwagi:

- W pierwszej budowie w systemie nie było `hwclock`, bo Debian 13
  przeniósł go do util-linux-extra. Krok hwclock w Calamares zgłaszał
  błąd, ale nie przerywał instalacji.
- Wpis menu GRUB-a brzmi „Piorko Linux GNU/Linux”.
- Wiersz poleceń jądra ma dwukrotnie `splash`.
- Secure Boot nie był testowany. Obraz nie zawiera shim.

Log instalatora i wyniki są w `build/Piorko-0.1.5-UEFI-Test/`.

### Druga budowa z util-linux-extra

Pakiet dodano do `base.list.chroot`. tests/run.sh sprawdza, czy jest na
liście, a verify.sh, czy `usr/sbin/hwclock` ma w obrazie bit wykonywania.
Obraz zbudowano ponownie (SHA256 decc288b…999d34d). Lista pakietów różni
się od pierwszej budowy tylko o util-linux-extra. Pierwszy obraz leży
w `build/015-pierwsza-budowa/`.

Instalacja UEFI z nowego obrazu na tej samej maszynie przeszła 38 kroków.
Krok hwclock zgłosił „Hwclock set using RTC method”, bez błędów.
Calamares wywołał `grub-install` z `--bootloader-id=piorko`.
System wystartował z dysku do ekranu logowania.

Uwaga do testów: przy wpisie NVRAM `piorko` firmware VirtualBoxa startuje
z dysku, nawet gdy płyta jest pierwsza w kolejności. Żeby uruchomić Live,
trzeba wyczyścić zmienne UEFI (`VBoxManage modifynvram <vm> inituefivarstore`).

## Dodatki w instalatorze, aktualizacje i komunikat o nośniku

Zmiany w recepturze:

- Strona instalatora „Dodatki”: **Pobierz dodatkowe oprogramowanie
  (wymaga internetu)**. Używa modułu netinstall z `groupsUrl: local` i ma
  trzy grupy, wszystkie domyślnie odznaczone i niekrytyczne:
  - sterowniki i firmware, ok. 40 MB;
  - firmware NVIDIA, ok. 66 MB;
  - drukarki i skanery, ok. 85 MB.
- Wokół modułu packages są dwa kroki:
  - `piorko-apt-prep` wyłącza rekomendacje APT w systemie docelowym
    i odświeża listy (`apt-get update`, limit 300 s, brak sieci nie jest
    błędem);
  - `piorko-apt-done` usuwa to ustawienie oraz pliki instalatora i Live,
    których nie ma żaden pakiet: `/etc/calamares`, `/usr/lib/calamares`,
    `/usr/lib/piorko` i `piorko-medium.*`.

  Nie użyto `update_db` z modułu packages, bo jego błąd przerywa
  instalację.
- welcome.conf ma niewymagane sprawdzenie `internet` na deb.debian.org.
- Doszły `kde-config-updates` (panel „Uaktualnienia oprogramowania”) i skrót
  „Aktualizacje systemu” (`plasma-discover --mode Update`).
- Komunikat o wyjęciu nośnika. W Plymouth 24 na etapie systemd-shutdown
  działa już tylko `plymouthd-fd-escrow`, który trzyma ostatnią klatkę.
  Dlatego `live-medium-eject` nie mógł pokazać swojej angielskiej prośby
  (`plymouth --ping` zawodził) i pisał na niewidoczną konsolę.
  systemd-shutdown przerywał czekanie po około minucie. Sprawdzono to
  logowaniem `set -x` na port szeregowy.

  Teraz `piorko-medium.service` (Live, przed final.target) wysyła do
  Plymouth „Wyjmij nośnik instalacyjny i naciśnij Enter.”, a zamrożona
  klatka zachowuje ten tekst. live-tools nadal wysuwa płytę i czeka na
  Enter. Dla pendrive'a czeka hook `piorko-medium.shutdown`. Tej ścieżki
  nie testowano na prawdziwym pendrivie.
- Slajd instalatora mówi, żeby po instalacji uruchomić komputer ponownie,
  wyjąć nośnik i nacisnąć Enter.

Testy w VirtualBoxie (UEFI, ta sama maszyna). Końcowy obraz ma SHA256
8e3f4840…8bb124f6, a jego lista pakietów różni się od drugiej budowy
tylko o kde-config-updates. Obrazy pośrednie leżą w
`build/015-{druga,trzecia,czwarta,piata}-budowa/`.

- **Z siecią, sterowniki + drukarki** (trzeci obraz). Zainstalowano
  firmware-misc-nonfree, intel-media-va-driver, fwupd z backendem Discover
  oraz cups, avahi, ipp-usb, print-manager, sane-airscan, skanlite
  i sterowniki drukarek. firmware-nvidia-graphics, którego nie zaznaczono,
  nie trafił do systemu. cups i avahi-daemon działają, w nsswitch jest
  `mdns4_minimal`, `systemctl --failed` jest pusty, zajęte 3,6 GB.
- **Bez sieci, zaznaczone sterowniki** (piąty obraz, kabel odłączony).
  Strona powitalna ostrzega „System nie jest podłączony do Internetu”,
  ale pozwala iść dalej. Moduł packages zapisał cztery ostrzeżenia
  „Could not install package …”, a instalacja doszła do „Wszystko
  gotowe”. W systemie jest kde-config-updates, nie ma /etc/calamares.
- **Z siecią, końcowy obraz, zaznaczone sterowniki.** Cztery pakiety są
  zainstalowane i oznaczone jako ręczne, cups i NVIDIA nie. Nie zostało
  `00piorko-instalator` ani żaden plik z listy sprzątania. Działają
  fwupd-refresh.timer i unattended-upgrades, `systemctl --failed` jest
  pusty.
- **Restart z „Ukończono”.** Płyta zostaje wysunięta, pod piórkiem widać
  polski komunikat, a Enter od razu restartuje
  (`komunikat-nosnika.png`). Discover otwiera się na „Uaktualnienia (0)
  — System aktualny”. `kcmshell6 kcm_updates` pokazuje panel
  „Uaktualnienia oprogramowania”.

Uwagi:

- W pierwszym teście z siecią maszyna zrestartowała się sama, około
  minuty po wysunięciu płyty. Trzy następne instalacje czekały na
  „Ukończono”. Restart był więc najpewniej kliknięty w oknie maszyny,
  a minuta to limit czasu hooków systemd-shutdown.
- Skróty Alt w Calamares są niejednoznaczne: Alt+W na stronie partycji,
  Alt+U na stronie końcowej. Pierwsze naciśnięcie przenosi fokus,
  dopiero spacja klika.

Zrzuty ekranu i logi są w `build/Piorko-0.1.5-UEFI-Test/`.

## Komunikat z pendrive'a i Ventoy

Na HP z pendrive'a nagranego Ventoyem komunikat się nie pojawiał.
Ventoy podaje Live nośnik jako `/dev/mapper/ventoy` (device-mapper),
a skrypt rozpoznawał tylko `sr*` i `sd*` na USB. Z pendrive'a nagranego
Rufusem (tryb ISO, FAT32) to samo ISO pokazało komunikat. W VirtualBoxie
odtworzono to wirtualnym pendrive'em USB (`live-media=/dev/sda`, bo
VirtualBox w trybie UEFI nie startuje z USB).

Poprawki:

- `medium_kind` schodzi od nośnika do fizycznego dysku: przez
  partycję, `slaves` device-mappera (Ventoy) i `backing_file` pętli
  (`findiso`), i sprawdza, czy dysk jest na USB.
- Decyzję podejmuje raz `piorko-medium.service`, przed final.target,
  i zostawia `/run/piorko-medium`. Hook systemd-shutdown czeka na Enter
  tylko wtedy, gdy ten plik istnieje.
- `/etc/live/tools.conf` ustawia `LIVE_MEDIUM_EJECT_VERBOSE="false"`,
  więc live-tools tylko wysuwa płytę. Wcześniej pod Ventoyem live-tools
  czekałby na Enter na niewidocznej konsoli. Plik jest usuwany
  z instalacji.
- `piorko-medium.shutdown kind [URZĄDZENIE]` wypisuje rozpoznany nośnik.

Testy w maszynie wirtualnej na obrazie z podmienionym skryptem:

- `kind` zwraca `sda3 usb`, `dm-0 usb` dla odwzorowania `ventoy` na
  pendrivie, `loop1 usb` dla pliku na tym odwzorowaniu, `sr0 cd` i `none`
  dla nieistniejącego urządzenia.
- **Restart z Live na pendrivie.** Komunikat jest widoczny, czeka tylko
  hook Piórka, live-tools kończy bez prośby, Enter restartuje
  (`komunikat-usb.png`).
- **Restart z Live na płycie.** Rozpoznana płyta, komunikat, czekanie na
  Enter. live-tools wysunęło płytę bez swojej prośby.

Obraz z poprawką zbudowano ponownie (SHA256 f9ba6114…b05174e5). Lista
pakietów jest taka sama jak w poprzedniej budowie. Z wirtualnego
pendrive'a zrobionego z tego ISO `piorko-medium.shutdown kind` zwraca
`/dev/sda usb`, a `/etc/live/tools.conf` jest na miejscu. Przy restarcie
widać komunikat, system czeka na Enter i po nim od razu restartuje
(`komunikat-usb-koncowy.png`).
