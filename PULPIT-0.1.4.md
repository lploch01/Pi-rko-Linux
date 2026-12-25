# Piórko 0.1.4 na laptopie z Piórkiem 0.1.3

## Aktualizacja wyglądu bez instalacji systemu

Rozpakuj archiwum piorko-0.1.4-pulpit.zip i otwórz folder Piorko w Dolphinie.
Naciśnij F4. Zapisz pracę i uruchom w sesji KDE jako zwykły użytkownik

```bash
bash odswiez-pulpit.sh
```

Skrypt poprosi o sudo dla plików systemowych. Zainstaluje motyw SDDM,
tapetę logowania i narzędzia jasności dla całego komputera. Dla bieżącego
użytkownika doda tapety i menu, zastąpi na panelach standardowe widżety
Kickoff, ustawi tapetę oraz skrót Alt+Shift+Esc. Na chwilę zniknie panel.
Uruchom ponownie komputer. Nie uruchamiaj tego skryptu na nośniku Live.

Pakiet nakłada wygląd i narzędzia na 0.1.3. Zachowuje numer wydania,
jądro, konta i ustawienia blokady. Zmiany instalatora i sesji Live
są w obrazie ISO. Przed zmianami skrypt zachowuje kopię konfiguracji
paneli i skrótów w katalogu piorko-kopia-* w Twoim katalogu domowym.
Nie stanowi ona pełnej kopii systemu.

Aby wrócić do klasycznego menu, w trybie edycji panelu wybierz alternatywny
widżet Uruchamiacz programów. Tapety zmienisz w ustawieniach pulpitu.
Aby wrócić do poprzedniego motywu logowania z czystej 0.1.3, zmień nazwę
/etc/sddm.conf.d/90-piorko.conf na 90-piorko.conf.off i zrestartuj komputer.

## Opóźniona jasność

Zdjęcie wskazuje HP Pavilion 17, AMD A8-5550M, Radeon HD 8550G,
Plasmę 6.3.6 i Wayland. Zdjęcie nie pozwala ustalić kontrolera matrycy.
Nie zmieniono parametrów ACPI, sterownika GPU ani obsługi klawiszy dźwięku.

1. W Konsoli wpisz `piorko-jasnosc test`. W ciągu 15 sekund naciśnij
   kilka razy klawisze jasności. Program wyświetla zmiany wartości zadanej
   i odczytanej z kontrolera. Nie mierzy momentu naciśnięcia klawisza.
2. Jeśli masz jeden kontroler, sprawdź `piorko-jasnosc +`, a potem
   `piorko-jasnosc -`. Polecenia zmieniają jasność o około 5% skali
   przez systemd-logind. Nie wymagają sudo.
3. Jeżeli reagują szybciej niż klawisze, uruchom `piorko-klawisze szybko`
   i zaloguj się ponownie. Zmienia to przypisania dwóch klawiszy dla
   obecnego użytkownika. W tym trybie pasek jasności KDE może się nie pojawiać.
   Przed przełączeniem zapisz własne skróty, jeżeli były zmieniane.
4. Powrót do standardowych przypisań KDE to `piorko-klawisze kde`
   oraz ponowne logowanie. W przypadku kilku kontrolerów lub braku uprawnień
   pozostań przy ustawieniach KDE i prześlij wynik pierwszego polecenia.

## Live

Nowa sesja Live nie blokuje się automatycznie po bezczynności ani wznowieniu.
Usypianie przy bezczynności jest wyłączone w Live. Ręczne zablokowanie
nadal wymaga hasła live dla konta user. Podczas instalacji zostaw otwartą
pokrywę i podłącz zasilanie. Nie zostawiaj komputera bez nadzoru.
