# Testy Piórka Linux 0.1.4

Testy wykonano na Windows w VirtualBox 7.2.24. Testowa instalacja
miała 4 vCPU, 5100 MiB RAM, VMSVGA i własny VDI 32 GiB.
Rozruch BIOS. Plik ISO ma 1 420 656 640 bajtów.

- verify.sh sprawdził sumę, manifest, wpisy BIOS i UEFI, tapety, menu,
  skrypty i motyw. Po eksporcie sprawdzono ponownie SHA-256.
- W Live X11 wyświetlono tapetę Zorza. Działały Meta, lista aplikacji
  i Alt+Shift+Esc. W prototypie sprawdzono wyszukiwanie i uruchomienie
  Kalkulatora. Lista procesów wyświetliła działające procesy.
- W Live odczytano wyłączone Autolock i LockOnResume oraz AutoSuspendAction=0
  dla AC, Battery i LowBattery. Brak sprzętowego testu pokrywy i wznawiania.
- Calamares zakończył instalację offline. Po odłączeniu obu płyt system
  wystartował z /dev/sda1. SDDM pokazał rozmytą tapetę i zachował widoczność
  pola hasła przez ponad minutę. Testowy podgląd motywu działał także
  przy 1600 × 900. Zalogowano się hasłem do Plasmy Wayland.
- Po instalacji nie ma nadpisań blokady i zasilania z sesji Live.
  Brak nieudanych usług systemowych i użytkownika oraz uwag dpkg --audit.
  Sprawdzono program uruchomiony z kafelka Konsoli. Po Alt+Shift+Esc działał
  Monitor systemu. Bez sieci widok Przegląd zgłaszał brak czujników sieciowych.
  Po podłączeniu NAT i ponownym otwarciu widok był kompletny.
- Na osobnym klonie instalacji 0.1.3 rozpakowano ZIP pulpitu i uruchomiono
  odswiez-pulpit.sh. Sprawdzono tapetę, menu, SDDM po restarcie i skrót.

VirtualBox nie udostępnia wewnętrznego kontrolera podświetlenia.
Sprawdzono obsługę jego braku. Reakcja na klawisze, przełączenie na logind
i rzeczywiste czasy wymagają próby na laptopie. Nie testowano instalacji
w UEFI, sprzętowego Wi-Fi ani pełnej kompilacji od zera w Dockerze.
