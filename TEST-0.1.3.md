# Test instalacji Piórko Linux 0.1.3

Obraz `piorko-0.1.3-amd64.iso`, 1 416 081 408 bajtów.
SHA-256 `fe06b642c764bf0d97061d937dfd47ae55349e23700648d3b1f23e81c616c85f`.

## Przygotowanie

Obraz powstał w pomocniczej maszynie VirtualBox z rozpakowanego systemu
0.1.2, skryptów projektu i pakietów trixie. Wykonano verify.sh z xorriso
i unsquashfs oraz sprawdzono sumę po skopiowaniu pliku do Windows.
Sprawdzono składnię skryptów powłoki. Nie wykonano pełnej budowy w Dockerze.

## Instalacja na VDI

VirtualBox 7.2.24, BIOS, VMSVGA, 4 vCPU, 5100 MiB RAM, 32 GiB VDI.
Pierwsza próba ujawniła brak pakietu grub-pc, druga dwa nieobecne pakiety
live-task-localisation i live-task-recommended w poleceniu APT.
Obie poprawki uwzględniono w końcowym ISO.

1. Uruchomiono Live X11 z odłączoną siecią. Skrót Calamares działał
   na polskim Pulpicie. W Live kwalletrc zawierał Enabled=false.
2. Wybrano język polski, Europe/Warsaw, polską klawiaturę i wyczyszczenie
   wyłącznie testowego VDI. Calamares zaplanował 23,2 GiB ext4 i 8,8 GiB swap.
3. Calamares przyjął 20-znakowe hasło testowe. Podczas budowania libpwquality
   przyjęła losowe próbki 16, 32 i 64 znaków oraz odrzuciła próbkę trzyznakową.
4. Instalator zakończył 37 etapów bez internetu. Odłączono obie płyty DVD
   i uruchomiono system z VDI. Po wpisaniu hasła SDDM uruchomił Plasmę Wayland.
5. System plików / na /dev/sda1, ext4. Zainstalowany grub-pc.
   Brak zainstalowanych pakietów live-* i calamares*. Polecenie dpkg --audit
   nie zwróciło uwag. Brak nieudanych usług systemowych oraz użytkownika.
6. Portfel kdewallet otworzył się bez interakcji. Sprawdzono to poleceniem
   `busctl --user call org.kde.kwalletd6 /modules/kwalletd6 org.kde.KWallet isOpen s kdewallet`.
   Odpowiedź `b true`. Nie wpisywano adresu e-mail.
7. systemd-analyze podał 16,225 s dla jądra i przestrzeni użytkownika.
   Podczas startu były widoczne komunikaty vmwgfx o hipernadzorcy.
   W tej próbie nie uniemożliwiły logowania.

## Zakres dalszych prób

Na komputerze z fizycznym Wi-Fi sprawdź połączenie w Live, brak kreatora
GPG i brak profilu po restarcie. Po instalacji połącz się na nowo
i sprawdź zapamiętanie hasła po następnym logowaniu.
Obraz ma wpis UEFI, ale test instalacji obejmował tylko BIOS.
Nie testowano Secure Boot, szyfrowania dysku, podwójnego rozruchu,
aktualizacji ani instalacji na sprzęcie fizycznym.
