# Piórko Debug

Wymaga openssh-server i kluczy hosta. Sam plik polecenia w profilu nie uruchamia serwera.
Na koncie użytkownika katalog ~/.config/piorko-debug zawiera windows.pub (pojedynczy
klucz publiczny Ed25519) oraz client-ip (IPv4 komputera z Windows). Sprawdź odcisk
klucza przed uruchomieniem. Nie kopiuj klucza prywatnego na laptop.

- piorko-debug start uruchamia przez sudo osobny proces sshd na porcie 2222.
  Akceptuje klucz z podanego adresu dla konta uruchamiającego. Daje dostęp
  do powłoki tego użytkownika. Limit działania usługi wynosi godzinę.
- piorko-debug status pokazuje stan obu usług i adresy IP.
- piorko-debug raport zapisuje raport systemowy i graficzny w katalogu domowym.
  Uruchom w Konsoli na pulpicie po wystąpieniu problemu, przed restartem.
  Sprawdź treść przed udostępnieniem.
- piorko-debug stop zatrzymuje usługę na porcie 2222. Zamknij też powłoki przez exit.
  Zwykła usługa SSH na porcie 22 działa niezależnie.

Po zmianie adresu Windows zaktualizuj client-ip na laptopie i uruchom sesję ponownie.

## Pomiar obciążenia

W katalogu projektu na Linuksie polecenie `python3 debug/wydajnosc.py`
mierzy obciążenie całego komputera przez 20 sekund bez sudo. Opcja
`--seconds 60` wydłuża próbę do minuty. Zapisz osobno informację o stanie
ekranu, otwartych aplikacjach i zasilaniu. [Procedura testu wideo](PLAN-0.1.5.md)
opisuje porównanie dostępnych wyjść mpv i dekoderów na Waylandzie.
Po zmianie adresu HP zweryfikuj klucz hosta i popraw adres w skrótach Windows.

## Trwały dziennik i testy wybudzania

Na zainstalowanym Piórku uruchom `sudo bash instaluj-debug.sh` w katalogu
z profilem. Skrypt zachowuje starsze pliki w /var/backups, instaluje
narzędzia i aktywuje dziennik systemd na dysku. Pliki journald mają
budżet 200 MiB i rotację po 16 MiB. To limit archiwizacji journald,
a nie gwarancja maksymalnego rozmiaru wszystkich logów systemu.

- `piorko-debug sen` pokazuje końcówkę dziennika uśpienia. Wpisy pre i post
  zapisują sesję seat0, typ snu, identyfikator rozruchu, liczniki wznowień,
  stan SATA, ekrany i jasność. Wpis post oznacza powrót z próby, więc
  sprawdź też liczniki i stan ekranu. Plik /var/log/piorko-debug/sleep.log
  jest obracany przy następnym wpisie po przekroczeniu 1 MiB. Zachowywana
  jest jedna kopia. Do odczytu uprawnione są root i grupa sudo.
- `piorko-debug poprzedni` filtruje wpisy jądra poprzedniego rozruchu.
  Listę zachowanych rozruchów wyświetla `sudo journalctl --list-boots`.
  Po utracie zasilania końcówka logu może nie przetrwać. Dziennik
  nie odzyska informacji sprzed włączenia zapisu na dysku.
- `sudo journalctl -t piorko-debug --no-pager` pokazuje znaczniki testów.
- Kontrolowany test na HP Pavilion 17 wykonuje test-hp.sh. Wymaga trybu
  deep, zasilacza, SSD sda i partycji ext4 sda2, wolnego alarmu RTC,
  pakietu smartmontools i potwierdzenia po zapisaniu pracy. Testy
  przeprowadź z terminala użytkownika, w sesji wskazanej jako argument
  wayland lub x11. Zmiana sesji wymaga wylogowania i wyboru w SDDM.
