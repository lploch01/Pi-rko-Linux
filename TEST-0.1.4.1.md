# Test instalacyjny Piórko Linux 0.1.4.1

Obraz amd64 ma 1 420 656 640 bajtów. Suma SHA-256 po eksporcie jest zgodna.

```
f44eccc4976a4532eb14105c749112ada59959aec26863bc09d1393238365e4d
```

W VirtualBox rozpakowano oryginalny system plików 0.1.3 w pamięci RAM,
nałożono aktualny profil 0.1.4.1, konfigurację pulpitu i ustawienia KWallet.
Zachowano jądro 6.12.122 i initramfs bazy. Przebudowano SquashFS i obraz GRUB.
Skrypt verify.sh sprawdził manifest, wpisy BIOS i UEFI, motywy, tapety,
menu, skrypty i konfigurację KWallet. Testy libpwquality przeszły dla
16, 32 i 64 znaków. Budowy od zera przez Docker nie testowano.

## Instalacja w VirtualBox

- BIOS, 4 vCPU, 5100 MiB RAM, VMSVGA 128 MiB, nowy VDI 32 GiB.
- Live wystartował z polskim pulpitem, tapetą i skrótem Calamares.
  Potwierdzono menu rozmiarów kafelków, wyłączony KWallet, blokadę
  automatyczną i blokadę po wznowieniu ustawione na false.
- Instalacja offline. Strefa początkowa America/New_York wymagała
  zmiany na Europe/Warsaw. Układ Polish, automatyczne partycjonowanie,
  ext4 i swap. Długie hasło zostało zaakceptowane. Autologowanie wyłączone.
- Calamares zakończył instalację. Oba napędy DVD były puste podczas
  rozruchu z /dev/sda1. SDDM wyświetlił rozmytą tapetę. Logowanie
  do Plasmy 6.3.6 Wayland i uruchomienie Konsoli z kafelka powiodły się.
- System pokazał Piórko Linux 0.1.4.1 i Europe/Warsaw. Brak nieudanych
  usług systemowych i użytkownika oraz komunikatów dpkg --audit.
  passwd -S root zwróciło L. sudo -i id -u zwróciło 0 po uwierzytelnieniu
  hasłem użytkownika. KWallet wyłączony także po podłączeniu NAT.
- Alt+Shift+Esc otwiera Monitor systemu. Bez połączenia widok Przegląd
  ostrzega o brakujących czujnikach sieci. Po podłączeniu NAT i ponownym
  otwarciu widok był kompletny. Maszynę wyłączono z systemu gościa.

## Grafika i ograniczenia

piorko-grafika wykryło vmwgfx w VirtualBox. W dzienniku vmwgfx zgłaszał
nieobsługiwany hypervisor. Obraz zawiera radeon.ko, amdgpu.ko, firmware
AMD (w tym pliki ARUBA) oraz Mesa 25.0.7. Nie sprawdzono fizycznego
Radeona, wznawiania na HP, regulacji matrycy ani Wi-Fi. Test instalacji
dotyczy BIOS. Dla UEFI potwierdzono obecność wpisu rozruchowego.
