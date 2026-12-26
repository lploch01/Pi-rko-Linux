# Piórko Linux 0.1.6

Eksperymentalny polski remiks Debian GNU/Linux 13 (trixie) dla amd64.
Obraz Live startuje z GRUB-a i ładuje system z pliku SquashFS. Domyślna
sesja to KDE Plasma 6 na X11 w trybie Live. Aktualizacje i pakiety pochodzą
bezpośrednio z Debiana. Nie jest to oficjalne wydanie Debiana.

Zmiany i testy opisują [raport 0.1.6](PLAN-0.1.6.md) i [raport 0.1.5](PLAN-0.1.5.md).

## Zmiany w 0.1.6

- **Secure Boot.** Nośnik i zainstalowany system uruchamiają się przez
  podpisany shim Debiana (Microsoft UEFI CA 2011 i 2023) i podpisany
  GRUB. Secure Boot nie trzeba już wyłączać. Jądro Debiana jest
  podpisane. Własne moduły (DKMS, np. VirtualBox lub sterownik NVIDIA)
  wymagają wtedy zapisania klucza MOK.
- Przy Secure Boot jądro działa w trybie lockdown, więc **hibernacja jest
  niedostępna**. Uśpienie działa normalnie.
- ISO powstaje skryptem `iso.sh` zamiast grub-mkrescue. Jest hybrydowe:
  płyta i pendrive, BIOS i UEFI. Działa też po zapisaniu na pendrive
  przez `dd` lub Rufusa w trybie DD.
- Instalacja UEFI kopiuje shim i GRUB także do `EFI/BOOT`. Komputer
  wystartuje, nawet gdy firmware zgubi wpis „piorko”. Aktualizacje
  GRUB-a odświeżają tę kopię. Instalacja BIOS usuwa pakiety Secure Boot.
- Menu GRUB-a w zainstalowanym systemie pokazuje „Piórko Linux”
  (`/etc/grub.d/10_piorko`). Katalog EFI nadal nazywa się `piorko`.
- Wiersz poleceń jądra ma jedno `splash`. os-prober jest włączony, więc
  GRUB wykrywa inne systemy, np. Windows.
- Aktualizacje Debiana nie przywracają już plików Debiana w miejsce plików
  Piórka: `os-release`, tapety Next, układu panelu i skrótu Monitora
  systemu. Pilnuje tego `dpkg-divert` (`divert.sh`). Oryginały Debiana
  są w `/usr/share/piorko/debian/`. W 0.1.5 pakiet base-files przy
  aktualizacji przywracał nazwę „Debian GNU/Linux 13”.
- Menu nośnika ma szersze pozycje, więc „(nomodeset)” się mieści.
- Poprawiono losowy błąd instalatora „Expected one Calamares target”
  (około co piątej instalacji, także w 0.1.5): skrypt nie rozpoznawał
  katalogu celu z podkreślnikiem w nazwie.

## Zmiany w 0.1.5

Obraz 0.1.5 zbudowano od podstaw przez build.sh z bieżących pakietów
Debiana 13. Numer wersji jest w pliku `VERSION`. Starsze obrazy sprawdzaj
skryptem verify.sh z odpowiadających im źródeł. Testy źródeł uruchamia
`bash tests/run.sh`.

- Calamares zaczyna od strefy Europe/Warsaw (fixes.sh, `locale.conf`).
  Przy połączeniu z siecią GeoIP może zaproponować inną.
- Calamares instaluje GRUB-a UEFI w `EFI/piorko`, zgodnie z
  `GRUB_DISTRIBUTOR`. Pakiet grub-efi-amd64 aktualizuje GRUB-a tylko
  w tym katalogu. Instalacje 0.1.4.2 i starsze mają `EFI/debian`.
  Sprawdzono to instalacją UEFI w VirtualBoxie, także po
  `dpkg-reconfigure grub-efi-amd64` (opis w raporcie 0.1.5).
- `debug/aktualizuj-kolory.sh` znajduje widżet obok siebie (ZIP z menu)
  albo w `profile/`.
- Dekodowanie wideo VA-API (`mesa-va-drivers`, `vainfo`) z listy 0.1.5.
- Calamares usuwa z instalacji narzędzia do budowy obrazów (xorriso, mtools).
- Obraz zawiera util-linux-extra, więc krok hwclock w Calamares ustawia
  zegar sprzętowy (w UTC).
- Instalator ma stronę „Dodatki”: **Pobierz dodatkowe oprogramowanie
  (wymaga internetu)**. Wszystkie grupy są domyślnie odznaczone:
  - „Dodatkowe sterowniki i firmware” (ok. 40 MB): firmware-misc-nonfree,
    intel-media-va-driver i fwupd z obsługą w Discover.
  - „Firmware kart NVIDIA” (ok. 66 MB): dla nouveau, bez zamkniętego sterownika.
  - „Drukarki i skanery” (ok. 85 MB): CUPS, wykrywanie w sieci, sterowniki
    HP, Brother, Samsung i Gutenprint, sane-airscan i Skanlite.

  Pakiety pobiera APT bez rekomendacji. Bez sieci strona powitalna ostrzega
  o braku internetu, a grupy zostają pominięte bez przerywania instalacji.
  Zrobiono to na module netinstall Calamares i dwóch krokach
  `piorko-apt-prep`/`piorko-apt-done` (`/usr/lib/piorko/calamares-apt`).
- Graficzne aktualizacje: Discover z powiadomieniami w zasobniku był już
  w obrazie. Doszły skrót „Aktualizacje systemu” w menu (Discover od razu
  na stronie aktualizacji) i panel „Uaktualnienia oprogramowania”
  w Ustawieniach systemowych (`kde-config-updates`, ok. 100 kB). Poprawki
  bezpieczeństwa nadal instaluje w tle unattended-upgrades.
- Przy restarcie lub wyłączeniu Live Plymouth pokazuje: „Wyjmij nośnik
  instalacyjny i naciśnij Enter.” Płyta zostaje wysunięta. Komunikat
  działa też z pendrive'a (sprawdzone na HP z Rufusem) i, według testu
  w maszynie wirtualnej, z pendrive'a Ventoya oraz z pliku ISO na dysku
  USB (`findiso`). Prawdziwego Ventoya jeszcze nie sprawdzono. Bez Enter systemd-shutdown idzie
  dalej po około minucie. Wcześniej prośba live-tools była po angielsku,
  niewidoczna, a restart „wisiał” na logo. Rozpoznany nośnik pokazuje
  `/usr/lib/systemd/system-shutdown/piorko-medium.shutdown kind`.
  Zapowiada to też slajd instalatora.

## Wydanie 0.1.4.2

Live nadal uruchamia Plazmę na X11. W sesji Wayland na komputerze z jedną
kartą Radeon HD 8550G (PCI 1002:990D, sterownik radeon) KWin używa QPainter.
Na pozostałych konfiguracjach wybór renderera pozostaje w gestii KDE.
Generator systemd działa podczas inicjalizacji usług użytkownika i tworzy
ustawienie tylko dla plasma-kwin_wayland.service. Ustawienie dotyczy
kompozytora, aplikacje nadal mogą korzystać z akceleracji GPU.

Żeby na takim komputerze wrócić do ustawień KDE, w Konsoli wykonaj
poniższe polecenia i wyloguj się po zapisaniu pracy.

```bash
mkdir -p ~/.config/systemd/user-generators
ln -s /dev/null ~/.config/systemd/user-generators/60-piorko-gpu
systemctl --user daemon-reload
```

Żeby znów włączyć wykrywanie, usuń utworzone powyżej dowiązanie,
wykonaj `systemctl --user daemon-reload` i zaloguj się ponownie.
Na laptopie testowym z wcześniejszą wersją systemu niezależne ustawienie
znajduje się w `~/.config/systemd/user/plasma-kwin_wayland.service.d/60-piorko-qpainter.conf`.

Wydanie zawiera cztery tapety — Zorzę, Poranek, Geometrię (Siatkę) i Noc.
Każda ma warianty PNG 1366×768, 1600×900, 1920×1080, 1920×1200,
2560×1440 i 2688×1512. Zorza pozostaje domyślną tapetą i tłem logowania.

## [Aktualizacja pulpitu 0.1.4.1](MENU.md)

[Test instalacji](TEST-0.1.4.1.md)

Pełne ISO zawiera edytowalne kafelki, pasek jasności w trybie szybkim
i wyłączony KWallet. Na świeżej instalacji domyślnie działają klawisze KDE.
Tryb szybki włączysz poleceniem `piorko-klawisze szybko` i ponownym logowaniem.
Do sprawdzenia starszych obrazów użyj verify.sh z odpowiadających im źródeł.

Konto root jest zablokowane. Użyj `sudo -i` i własnego hasła.
Po wystąpieniu artefaktów po wybudzeniu uruchom w Konsoli
`piorko-grafika > ~/grafika.txt` przed ponownym uruchomieniem systemu.
Polecenie odczytuje sterownik GPU, tryb uśpienia i dziennik jądra.
Dla porównania możesz przy logowaniu w SDDM wybrać sesję Plasma (X11).

## Zmiany w 0.1.4

[Raport testów 0.1.4](TEST-0.1.4.md)

- Sesja Live ma wyłączoną blokadę po bezczynności i wznowieniu oraz automatyczne
  usypianie. Po instalacji obowiązują zwykłe ustawienia zabezpieczeń KDE.
- Menu Piórka to własny widżet Plasma 6. Meta otwiera listę aplikacji
  z wyszukiwaniem i dziewięcioma domyślnymi kafelkami. Od 0.1.4.1 układ można zmieniać.
- Alt+Shift+Esc otwiera Monitor systemu. Wybierz zakładkę Procesy.
- [Aktualizacja pulpitu na 0.1.3 i diagnostyka jasności](PULPIT-0.1.4.md).

ISO 0.1.4 zbudowano lokalnie z systemu plików 0.1.3 w VirtualBox.
Przy budowaniu od podstaw skrypt prepare.sh wywołuje desktop.sh,
który używa login-theme.sh i live-session.sh. Te skrypty są wewnętrzne.
Nie uruchamiaj ich bezpośrednio na hoście.

[Wyniki testu poprzedniej wersji](TEST-0.1.3.md)

## Zmiany w 0.1.3

- Instalator ma lokalne pakiety grub-pc i grub-efi-amd64 dopasowane
  do grub2-common. Skrypt bootloader-config.sh wybiera pakiet dla trybu
  rozruchu i instaluje go w systemie docelowym. Nie ma repozytorium APT na ISO.
  Usuwanie pakietów środowiska Live jest sprawdzane przez apt-get -s.
- Calamares korzysta z przygotowanego słownika CrackLib. Pakiety
  cracklib-runtime i wamerican są wymagane. Skrypt fixes.sh uruchamia
  update-cracklib oraz testy libpwquality w check-passwords.py.
- Nowy skrypt skrótu inicjuje katalogi XDG przed skopiowaniem pliku na Pulpit.
- W źródłach po aktualizacji 0.1.4.1 KWallet jest wyłączony w Live i po instalacji.
  Ustawienie systemowe znajduje się w /etc/xdg/kwalletrc. Skrypt wallet.sh
  wyłącza opcjonalne moduły KWallet w SDDM. Profile sieci Live nie są kopiowane.
  Gotowe starsze ISO pozostają bez zmian. Aktualizację pulpitu opisuje MENU.md.
- Trzeci wpis GRUB włącza wyjście na COM1 (115200).
  Polecenie piorko-info sprawdza też usługi użytkownika.
  Polecenie piorko-raport zapisuje raport w katalogu domowym. W Live
  korzysta z sudo i filtra UID przy odczycie dziennika użytkownika.

Dostarczone ISO 0.1.3 powstało w VirtualBox z rozpakowanego obrazu 0.1.2
i pakietów Debiana. Jądro i initramfs pochodzą z 0.1.2.
Skrypt build.sh jest osobną ścieżką budowania od podstaw z bieżących
pakietów Debiana. Przy przenoszeniu źródeł zabierz też plik check-passwords.py.
Przed przebudową zamknij wszystkie maszyny korzystające z tych obrazów
i odłącz obrazy DVD. Wynik może różnić się od obrazu testowego.

## Zmiany w 0.1.2

- Przycisk otwierający menu aplikacji KDE wyświetla pióro. Profil ustawia
  ikonę podczas tworzenia domyślnego panelu, więc dotychczasowe ustawienia
  użytkownika nie są zastępowane. Na istniejącym panelu kliknij przycisk
  prawym przyciskiem myszy, wybierz konfigurację menu i jako ikonę wskaż
  `/usr/share/pixmaps/piorko.png`.
- Menu GRUB ma ciemne tło i logo. Plymouth pokazuje pióro w czasie ładowania.
  Klawisz Esc pozwala przejść do komunikatów. Tryb zgodności używa
  `nomodeset nosplash`. Wyświetlenie grafiki zależy od obsługi ekranu
  przez firmware i sterownik.
- Źródłem grafiki jest `profile/includes.chroot/usr/share/pixmaps/piorko.png`.
  Skrypt branding.sh kopiuje grafikę do Plymouth. Dla GRUB-a zaktualizuj
  również ikonę PNG 128 × 128 w `profile/includes.chroot/usr/share/grub/themes/piorko/`.
  Po zmianie znaku przebuduj obraz. Do skryptów wewnętrznych kontenera
  należy również branding.sh.

## Logo i Fastfetch od 0.1.1

Pióro z przezroczystym tłem to adaptacja przesłanego znaku.
System udostępnia je jako ikonę `piorko` w /usr/share/pixmaps,
w motywie hicolor oraz przez LOGO w /etc/os-release. Znak jest użyty
w informacjach o systemie KDE i w motywie instalatora Calamares.

W Konsole wpisz `fastfetch` albo wyszukaj „Piórko Linux — Fastfetch”
w menu aplikacji. Polecenie nie uruchamia się automatycznie przy
starcie powłoki. Systemowa konfiguracja znajduje się w
`/etc/xdg/fastfetch/config.jsonc`. Plik użytkownika
`~/.config/fastfetch/config.jsonc` ma pierwszeństwo.
Aby wyświetlić wariant dystrybucji niezależnie od profilu, użyj
`fastfetch --config /etc/xdg/fastfetch/config.jsonc`.

Fastfetch 2.40.4 czyta oryginalne sekwencje ANSI z
`/usr/share/piorko/piorko.txt` w trybie `file-raw`. Pole OS korzysta
z nazwy PRETTY_NAME i architektury. Format CPU pomija częstotliwość.
Długość separatora jest stała, żeby nie urywać znaku UTF-8.

W rozpakowanym systemie sprawdzono działanie Fastfetch bez lokalnego
profilu użytkownika. Sesję graficzną 0.1.1 uruchomiono również w QEMU.
Dla wersji 0.1.1 nie sprawdzono instalacji na dysku. Aby sprawdzić pliki wewnątrz ISO, uruchom `./verify.sh`
z zainstalowanymi pakietami xorriso i squashfs-tools.

## Pierwsze uruchomienie

Najpierw wypróbuj ISO w maszynie wirtualnej bez podłączonych dysków.
Zacznij od 2 wirtualnych rdzeni i 4 GiB RAM. To konfiguracja testowa,
nie potwierdzone minimum. Od 0.1.6 Secure Boot może zostać włączony.
Wersje 0.1.5 i starsze wymagają jego wyłączenia. Przy problemach z grafiką wybierz
drugi wpis w menu (nomodeset).

Sesja Live loguje automatycznie użytkownika `user` (hasło `live`,
sudo bez hasła). Zmiany w sesji znikają po restarcie. Traktuj to konto
jako publiczne. Nie używaj go do przechowywania poufnych danych.

W katalogu `out/` umieść ISO i odpowiadający mu plik .sha256.
Na Debianie z graficznym QEMU można użyć:

```sh
sudo apt install qemu-system-x86 qemu-system-gui ovmf
./test.sh bios
./test.sh uefi
```

Skrypt weryfikuje sumę SHA-256 i uruchamia QEMU bez dysku.
Suma pozwala wykryć uszkodzone pobranie. Nie jest podpisem cyfrowym.

**Instalator Calamares jest eksperymentalny.** Używa części oznaczeń
Debiana. Zanim użyjesz go na sprzęcie, przetestuj instalację i ponowny
rozruch na pustym dysku wirtualnym, a następnie wykonaj kopię danych.
Nie testowano podwójnego rozruchu ani szyfrowania. Instalator może
potrzebować internetu. Nie dołączamy lokalnego repozytorium APT.

## Co zawiera profil

- Plasma, SDDM, Dolphin, Konsole, KWrite, Spectacle, Ark, KCalc i Discover
  (także jako „Aktualizacje systemu”).
- Firefox ESR po polsku, Okular, Gwenview i mpv. Pakiet biurowy jest
  opcjonalny, np. `sudo apt update && sudo apt install libreoffice-writer libreoffice-l10n-pl`.
- NetworkManager, Bluetooth, PipeWire, WirePlumber oraz wybrane pakiety
  firmware z sekcji non-free-firmware. Brak własnościowego sterownika NVIDIA.
- Polska klawiatura i język, strefa Europe/Warsaw. Na etapie budowy
  zachowywane są przede wszystkim tłumaczenia polskie i angielskie.
- Automatyczne aktualizacje bezpieczeństwa przez unattended-upgrades.
  W sesji Live aktualizacje nie przetrwają restartu.

Ograniczamy rozmiar przez jawny dobór pakietów bez automatycznych
rekomendacji APT podczas budowy. Po instalacji działa standardowa
polityka APT. Baloo domyślnie nie indeksuje plików, co ogranicza
wyszukiwanie po treści. Włączysz je w Ustawieniach systemowych.
KWin ma wyłączone rozmycie i skrócone animacje. Zram używa LZ4
i limitu logicznego 25% RAM. Nie rezerwuje tej pamięci z góry.

Po dwóch minutach od zalogowania uruchom w Konsole `piorko-info`.
Sprawdź pamięć, zram i usługi. Następnie przetestuj Wi-Fi, dźwięk,
odtwarzanie filmu w Firefoksie, uśpienie oraz wybudzenie. Porównuj
pomiary na tym samym sprzęcie, oddzielnie dla Live i instalacji.

## Budowanie

Wymagany Linux amd64, działający Docker z dostępem do sieci i około
10 GB wolnego miejsca. Skrypt nie potrzebuje trybu privileged.
Uruchom w katalogu źródłowym:

```sh
./build.sh
./verify.sh
```

Powstaną `out/piorko-<VERSION>-amd64.iso`, suma SHA-256 i lista wersji
pakietów. Kolejna budowa pobiera aktualne wersje z trixie, więc suma
może się zmienić. Budowa zastępuje poprzednie wyniki.

Edytuj listy w `profile/package-lists/` (jedna nazwa na linię),
ustawienia w `profile/includes.chroot/` i menu w `grub.cfg`.
Skrypty install, branding, fixes, prepare i pack są przeznaczone tylko dla jednorazowego
kontenera uruchamianego przez build.sh. Nie uruchamiaj ich na hoście.
Kontener korzysta z debian:trixie-slim. System zawiera oprogramowanie
na różnych licencjach. Przed redystrybucją sprawdź warunki licencji
w /usr/share/doc/*/copyright oraz obowiązki dotyczące kodu źródłowego.

## Zakres testów 0.1

W QEMU bez KVM (2 vCPU, 3584 MiB RAM, grafika std) sprawdzono menu GRUB
UEFI oraz start BIOS prototypu. Sesja Wayland zakończyła się błędem.
Po zmianie sesji na plasmax11.desktop i restarcie SDDM uruchomił się
pulpit KDE. W emulacji programowej start był bardzo wolny, a niektóre
usługi przekraczały limit czasu (m.in. KWin, KScreen i portal pulpitu).
Do kolejnych testów zalecana jest wirtualizacja sprzętowa.

W końcowym ISO ustawiono X11 dla sesji Live i poprawiono ścieżkę do
zramctl. Sprawdzono sumę, katalog rozruchowy BIOS/UEFI, obecność jądra,
initramfs i SquashFS oraz zgodność manifestu z listami pakietów.
Nie przeprowadzono pełnego testu od uruchomienia końcowego ISO po
instalację na dysku. Po załadowaniu pulpitu
polecenie `free -h` pokazało 1,0 GiB użytej pamięci i 2,3 GiB dostępnej.
Zram miał 854 MiB pojemności. To pojedynczy odczyt z prototypu Live,
nie minimalne wymagania ani wynik testu wydajności. Na końcu testu
pozostał błąd tworzenia skrótu Calamares na pulpicie. Instalatora
szukaj w menu aplikacji lub uruchom poleceniem `calamares-install-debian`.

## Test obrazu 0.1.2

Sprawdzono rozruch BIOS w QEMU, menu GRUB, ekran ładowania Plymouth
i automatyczne utworzenie panelu KDE z piórem w sesji Live. Wirtualizacja
programowa była wolna. Katalog rozruchowy zawiera również wpis UEFI.
Instalacja na dysku i uruchomienie na sprzęcie fizycznym pozostają
do sprawdzenia.
