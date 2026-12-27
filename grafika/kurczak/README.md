# Kurczak • główny bohater „Jeszcze dolecę!”

Bociany już odleciały, a Kurczak wciąż próbuje wystartować z farmy. Po długich nogach, czerwonym grzebieniu i czarnych końcówkach skrzydeł poznasz go nawet w locie do góry nogami.

**[Pobierz postać w PNG](Kurczak.png?raw=1)** · **[Pobierz 18 póz w ZIP](Kurczak_18_poz.zip?raw=1)** · [Otwórz planszę w pełnym rozmiarze](Pozy.png)

[![Plansza wszystkich 18 póz Kurczaka. Zielone numery oznaczają grę i menu, pomarańczowe rozbieg bez pojazdu, a fioletowe pozy zapasowe.](Pozy.png)](Pozy.png)

## Który plik wybrać?

| Potrzebujesz | Plik | Co zawiera |
| --- | --- | --- |
| Postaci na okładkę lub do grafiki | [Kurczak.png](Kurczak.png) | Poza 00 w rozmiarze 1016 × 1150 px, z przezroczystym tłem. Ten sam obraz jest w paczce jako `Kurczak_00.png`. |
| Materiałów do animacji | [Kurczak_18_poz.zip](Kurczak_18_poz.zip) | 18 osobnych plików PNG z przezroczystością. Każda poza ma 24 px marginesu wokół sylwetki. |
| Grafik wczytywanych przez grę | [game/bird](../../game/bird) | Lekkie wersje od `0.png` do `17.png`. Dłuższy bok ma 350 px. |
| Zmiany wyglądu lub ruchu | [zrodla/kurczak.cjs](zrodla/kurczak.cjs) | Kod rysujący grzebień, oczy, dziób, tułów, skrzydła i nogi oraz ustawiający je w kolejnych pozach. |

## Jak gra wybiera pozę

Numery na planszy odpowiadają nazwom plików. Przykładowo **07** to `Kurczak_07.png` w paczce i [7.png](../../game/bird/7.png) w Godocie. Gra dobiera pozę do sytuacji. Przy miękkim lądowaniu kolejność to **16 → 14 → 12 → 00**.

| Nr | Poza | Gdzie ją zobaczysz |
| --- | --- | --- |
| [00](../../game/bird/0.png) | Gotów do startu | Na pojeździe, po odzyskaniu równowagi i po zwycięstwie. To również ikona gry. |
| [01](../../game/bird/1.png) | Rozbieg I | Na karcie postaci i miniaturach skórek. Otwiera też cykl biegu. |
| [02](../../game/bird/2.png) | Rozbieg II | Wyciągnięta noga podczas długiego kroku. |
| [03](../../game/bird/3.png) | Rozbieg III | Nogi uginają się przed kolejnym wybiciem. |
| [04](../../game/bird/4.png) | Rozbieg IV | Drugi długi krok zamyka cykl biegu. |
| [05](../../game/bird/5.png) | Wybicie | Dwa radosne podskoki na ekranie wyników po zwycięstwie, rekordzie lub pokonaniu bossa. |
| [06](../../game/bird/6.png) | Mrugnięcie | Zapasowy rysunek. Od v11 powieki poruszają się na pozie 07. |
| [07](../../game/bird/7.png) | Szybowanie | Podstawa animacji lotu od oderwania od rampy do lądowania. Tej samej pozy używa partner w LAN. |
| [08](../../game/bird/8.png) | Machnięcie I | Zapasowa poza ze schowanymi skrzydłami i nogami w rozkroku. |
| [09](../../game/bird/9.png) | Machnięcie II | Zapasowa poza ze skrzydłem w dół. Do v10 gra przełączała pozy 08 i 09 przy przeciągnięciu. |
| [10](../../game/bird/10.png) | Dziób w dół | Zapasowa poza do pikowania. |
| [11](../../game/bird/11.png) | Kraksa | Po twardym lądowaniu i na początku animacji z gwiazdkami na karcie wyników. |
| [12](../../game/bird/12.png) | Łapanie równowagi | Ostatnia faza miękkiego lądowania przed powrotem do pozycji stojącej. |
| [13](../../game/bird/13.png) | Nosem w górę | Zapasowa poza z wyciągniętą szyją i uniesionym dziobem. |
| [14](../../game/bird/14.png) | Przysiad | Kurczak ugina nogi, gdy kończy ślizg. |
| [15](../../game/bird/15.png) | Uderzenie | Zapasowa poza z dziobem przy ziemi i podniesionymi łapami. |
| [16](../../game/bird/16.png) | Ślizg | Pierwszy kontakt z podłożem przy łagodnym lądowaniu. |
| [17](../../game/bird/17.png) | Podnoszenie się | Kurczak wstaje po kraksie na [karcie wyników](../../game/ui/ResultPilot.gd). |

**Rozbieg bez pojazdu** wykorzystuje sekwencję 01 → 02 → 03 → 04 w tempie 12 klatek na sekundę. Obecnie każdy pojazd, łącznie z deską startową, ma własną grafikę. Dlatego w zwykłej rozgrywce na rampie widzisz pozę 00. Pozy 10, 13 i 15 czekają na wykorzystanie.

W [warsztacie](../../game/ui/PilotRig.gd) kurczak jest złożony z osobnych części. Przy zmianie sprzętu ugina nogi i porusza głową, trzymając łapy na pojeździe. Te gesty powstają w grze i nie mają osobnych numerów na planszy.

## Stabilność w locie

Od v25 [PilotMotion.gd](../../game/render/PilotMotion.gd) nakłada rysunek 07 na siatkę 12 × 8 punktów. Głowa porusza się razem z oczami, a grzebień, końcówki skrzydeł i nogi reagują osobno na ruch powietrza, dopalacz i przeciągnięcie. Środek tułowia pozostaje w miejscu. Siatka służy wyłącznie do rysowania postaci.

Pozy 05, 06, 08 i 09 mają inny obrys oraz inne położenie głowy względem tułowia. Od v11 podczas lotu gra zachowuje jedną sylwetkę, więc zmiana wyrazu oczu nie przesuwa nóg, grzebienia ani dzioba. Współrzędne powiek są dopasowane do rysunku 07 o szerokości 243 jednostek przed skalowaniem. Przy wymianie grafiki sprawdź pozycję źrenic i mrugnięcie. Ustawienia importu dla 00 i 07 zawierają mipmapy, żeby drobne linie mniej migotały w małym oknie.

## Zmiana postaci

- W [kodzie rysunku](zrodla/kurczak.cjs) funkcja `pose` ustawia sylwetkę, `face` odpowiada za mimikę, `plume` za ruch grzebienia, a `wing` i `leg` za skrzydła i nogi. Tablica `KLATKI` przypisuje numerom z planszy momenty z animacji źródłowej.
- W [FlightView.gd](../../game/FlightView.gd) funkcja `_pilot` rysuje w locie pozę 07 i powieki, `_touchdown` steruje lądowaniem, a `_bird` ustala położenie sylwetki. Podczas obrotu o 360° gra obraca całą maszynę razem z postacią.
- [Meta.gd](../../game/Meta.gd) wyświetla skórki, a [Workshop.gd](../../game/Workshop.gd) dobiera ilustrację wyniku. Kolory skórek gra nakłada podczas rysowania.

### Eksport 18 plików PNG

Do odtworzenia grafik wystarczy Node.js z npm. W głównym katalogu repozytorium wykonaj poniższe polecenia.

```sh
cd grafika/kurczak/zrodla
npm install --no-package-lock
npm run export
```

Skrypt zapisuje pliki w `zrodla/eksport/`. Kolejny eksport nadpisuje pliki w tym folderze. Paczka ZIP i grafiki gry pozostają bez zmian.

Przy podmianie pozy w grze zachowaj jej numer, proporcje i położenie w kadrze. Dopasuj margines do wersji z [game/bird](../../game/bird), aby przy zmianie klatki łapy nie przesuwały się po pojeździe. Po zmianie rysunku odśwież również paczkę ZIP i planszę. Gdy zmieniasz pozę 00, zaktualizuj też `Kurczak.png`.
