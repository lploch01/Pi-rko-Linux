# Aktualizacja pulpitu Piórko 0.1.4.1

Dla zainstalowanego Piórka 0.1.4 lub 0.1.3 z już dodanym Menu Piórka.
Rozpakuj ZIP, otwórz folder Piorko w Konsoli i uruchom jako zwykły użytkownik.

```bash
bash aktualizuj-menu.sh
```

Skrypt zapyta o hasło sudo. Zapisz pracę przed restartem komputera.
Skrypt kopiuje poprzednie pliki do katalogu piorko-kopia-… w katalogu domowym
i ponownie uruchamia powłokę Plasma. Menu dotyczy bieżącego konta.
Regulacja jasności i ustawienia KWallet są systemowe. Uruchom komputer ponownie.

## Obsługa

- Meta otwiera menu. Wpisz nazwę i naciśnij Enter.
- Prawy przycisk na pozycji listy pozwala przypiąć lub odpiąć aplikację.
- Prawy przycisk na kafelku daje też wybór rozmiaru. Lewym przeciągnij kafelek.
  Przy kolizji pozostałe kafelki trafiają na wolne pola. Układ jest zapisany
  w ustawieniach tego widżetu. Możesz odpiąć wszystkie programy.
- Jeśli masz już włączone `piorko-klawisze szybko`, skróty zostają.
  Pasek KDE pokazuje poziom zadany sterownikowi. Dolna granica to jeden krok
  (zwykle 5%). Polecenie `piorko-jasnosc test` przez 15 sekund porównuje
  wartości zadane i odczytane. Powrót do obsługi KDE przez `piorko-klawisze kde`
  i ponowne logowanie.

## Portfel KDE

W /etc/xdg/kwalletrc ustawienie Enabled[$i]=false wyłącza portfel dla wszystkich kont.
W /etc/pam.d/sddm wyłączone są tylko opcjonalne wiersze pam_kwallet5.so.
Dane portfela pozostają na dysku. Aplikacje mogą ponownie zapytać o hasła.
Aktualizacja nie zmienia profili Wi-Fi ani sposobu zapisu ich haseł.

Aby przywrócić obsługę portfela, uruchom w Konsoli poniższe polecenia,
a następnie uruchom komputer ponownie. Jeśli w kopii jest wcześniejszy
kwalletrc, możesz zamiast pierwszego polecenia przywrócić jego ustawienia.

```bash
sudo sed -i '/^\[Wallet\]$/,/^\[/s/^Enabled\[\$i\]=false$/Enabled=true/' /etc/xdg/kwalletrc
sudo sed -i 's/^# piorko-wallet //' /etc/pam.d/sddm
```
