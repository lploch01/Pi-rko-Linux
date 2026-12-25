# Piórko Linux 0.1.5 na Windows 10 i 11

## Pierwsze uruchomienie

Pakiet przygotowano dla PC z procesorem Intel lub AMD x86-64.
W Menedżerze zadań w sekcji Wydajność → Procesor sprawdź, czy
wirtualizacja jest włączona. Do testu przydzielamy 2 wirtualne rdzenie
i 4 GB RAM. Zostaw też pamięć dla Windows.

1. Rozpakuj cały ZIP, np. do `C:\Projekty`. Powstanie folder `Piorko`.
   W małym pakiecie pobierz oddzielnie ISO 0.1.5 i zapisz je jako
   `Piorko\out\piorko-0.1.5-amd64.iso`. W pełnym pakiecie jest już na miejscu.
2. Zainstaluj [VirtualBox 7 dla Windows](https://www.virtualbox.org/wiki/Downloads).
   Extension Pack nie jest potrzebny. WSL2 jest opcjonalny.
3. Uruchom `Start-Piorko.cmd` z rozpakowanego folderu. Działa na zwykłym
   koncie Windows. Sprawdza sumę ISO, tworzy maszynę Piorko-0.1.5-Live
   bez dysku, podłącza dwie płyty ISO, sieć NAT i port szeregowy COM1.
   Plik sumy w archiwum służy wykrywaniu uszkodzeń, nie jest podpisem.
4. Wybierz pierwszy wpis GRUB. Domyślna sesja Live loguje użytkownika
   `user` (hasło `live`). W terminalu wpisz `fastfetch`. Zmiany w sesji
   znikną po restarcie. System nie instaluje się na komputerze.
5. Kolejne uruchomienia wykonuj w VirtualBox. Nie przenoś katalogu z ISO
   po zarejestrowaniu maszyny. Skrypt nie nadpisuje istniejącej maszyny.

Jeśli skrypt nie znajdzie VBoxManage albo przerwie tworzenie maszyny,
sprawdź jej stan w VirtualBox. Możesz skonfigurować ją ręcznie.
Wybierz Debian 64-bit, pomiń instalację automatyczną, ustaw VMSVGA,
128 MB pamięci wideo i wyłącz akcelerację 3D na czas pierwszego testu.
Podłącz obraz systemu i `debug\narzedzia.iso` jako osobne napędy DVD.
Dla logów włącz COM1 w trybie pliku (Raw File) i podaj pełną ścieżkę
do `build\serial.log`. Utwórz folder build, jeżeli go nie ma.
Test w VirtualBox wykonano przez VBoxManage. Plik CMD tworzy tylko maszynę Live.

## Diagnozowanie problemów

Zanotuj wersję, tryb BIOS lub UEFI, ustawienia grafiki, czynności
odtwarzające problem oraz oczekiwany i rzeczywisty wynik. Zmieniaj
jeden parametr na próbę.

### Czarny ekran lub zawieszony rozruch

- Naciśnij Esc w czasie ładowania, aby odsłonić komunikaty Plymouth.
- Do dokładniejszej próby wybierz trzeci wpis GRUB (Diagnostyka COM1). Alternatywnie wybierz pierwszy wpis GRUB, naciśnij
  `e`, znajdź wiersz zaczynający się od `linux` i zamień `quiet splash`
  na `nosplash systemd.show_status=1 console=ttyS0,115200 console=tty0`.
  Resztę parametrów pozostaw bez zmian. Uruchom przez Ctrl+X lub F10.
  Zmiana dotyczy tylko tej próby. Komunikaty jądra trafiają też na COM1.
  W Windows zajrzyj do `build\serial.log`. Zarchiwizuj plik przed następną próbą.
- Osobno sprawdź drugi wpis GRUB z `nomodeset nosplash`. Jeżeli działa,
  zacznij diagnostykę od grafiki. W razie braku pulpitu spróbuj Ctrl+Alt+F3
  lub skorzystaj z menu wprowadzania klawiatury w VirtualBox.

### KDE, usługi i zużycie pamięci

W Konsole jako zwykły użytkownik uruchom:

```bash
piorko-info
systemctl --user --failed
sudo journalctl -b -u sddm -u live-config --no-pager
journalctl --user -b -p warning --no-pager
sudo journalctl -b -k -p warning --no-pager
systemd-analyze critical-chain
```

Porównuj wyniki `free -h` po takim samym czasie od zalogowania.
Rozruch Live, zainstalowany system i emulacja programowa dają różne wyniki.

### Raport na komputerze z Windows

Druga płyta ma etykietę PIORKO_DIAG. Otwórz ją w Dolphin, otwórz
tam terminal klawiszem F4 i uruchom `bash raport.sh`. W konsoli tekstowej
możesz także użyć poniższych poleceń, gdy płyta nie jest jeszcze zamontowana.

```bash
sudo mkdir -p /mnt/diag
sudo mount -o ro /dev/disk/by-label/PIORKO_DIAG /mnt/diag
bash /mnt/diag/raport.sh
```

Skrypt zapisuje tekst w katalogu domowym i podaje pełną nazwę pliku.
Nie wysyła danych. Gdy wirtualny COM1 jest skonfigurowany jak wyżej,
możesz przesłać ostatni raport do pliku `build\serial.log` na hoście:

```bash
sudo stty -F /dev/ttyS0 115200
sudo tee /dev/ttyS0 < "$(ls -t "$HOME"/piorko-raport-*.txt | head -1)" >/dev/null
```

Zrób to przed restartem Live. Przed udostępnieniem usuń prywatne
informacje z logów, w tym nazwy kont, adresy IP i identyfikatory urządzeń.

### Test instalacji Calamares

Utwórz oddzielną maszynę z nowym pustym wirtualnym dyskiem VDI
o pojemności np. 32 GB, dynamicznie przydzielanym. Zrób migawkę
przed instalacją. Nie podłączaj fizycznego dysku Windows.
Po instalacji odłącz ISO i sprawdź rozruch z VDI, logowanie i aktualizacje.
W razie błędu sprawdź dziennik instalatora, zwykle w
`/root/.cache/calamares/session.log` lub `/var/log/Calamares.log`.
[Ustawienia pulpitu i wersja dla laptopa](PULPIT-0.1.4.md).

## Rozwijanie dystrybucji na tym samym PC

Do modyfikacji obrazu użyj WSL2 z Debianem oraz Docker Desktop
z włączoną integracją dla Debiana i kontenerami Linux. Do uruchomienia
samego ISO wystarczy VirtualBox. W aktualnym Windows 10/11 WSL można
zainstalować w PowerShell administratora przez `wsl --install -d Debian`.
Po restarcie i inicjalizacji sprawdź `wsl -l -v` (wersja 2).
[Instrukcja Microsoft](https://learn.microsoft.com/windows/wsl/install)
i [integracja Docker Desktop](https://docs.docker.com/desktop/features/wsl/).

Zachowaj oryginalny obraz. Przenieś kopię źródeł do systemu plików
Linuksa. Poniższe polecenia wykonaj w Debianie WSL przy założeniu,
że katalog projektu to `C:\Projekty\Piorko`. Zarezerwuj około 10 GB
wolnego miejsca na budowę. Jeśli katalog docelowy już istnieje,
wybierz inną nazwę, żeby nie nadpisać swoich zmian.

```bash
docker version
mkdir ~/piorko-dev && cd ~/piorko-dev || exit
cp -r /mnt/c/Projekty/Piorko/{*.sh,*.py,*.md,profile,debug,grub.cfg,.gitignore} .
chmod +x build.sh verify.sh test.sh
bash build.sh && bash verify.sh
cp out/piorko-0.1.5-amd64.iso /mnt/c/Projekty/Piorko/out/piorko-test.iso
```

W VirtualBox podłącz `piorko-test.iso` jako pierwszy napęd DVD
wyłączonej maszyny. Plików w `out/` i `build/` nie trzeba dodawać do Git.
Skrypt build.sh pobiera bieżące pakiety Debiana, więc nowy obraz może
mieć inną sumę. Nie uruchamiaj install.sh, branding.sh, fixes.sh, bootloader-config.sh, prepare.sh ani
pack.sh na hoście. Skrypty budowy wywołuje build.sh w kontenerze.
Plik bootloader-config.sh jest przeznaczony dla Calamares.

Listy pakietów znajdują się w `profile/package-lists/`, ustawienia
i grafika w `profile/includes.chroot/`, a parametry rozruchu w `grub.cfg`.
Dalszą pracę w lokalnym Codex rozpocznij w katalogu źródłowym.
Lokalna kopia i projekt w chmurze nie synchronizują się automatycznie.
