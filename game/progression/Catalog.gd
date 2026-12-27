extends RefCounted

## Kolejność części jest częścią formatu zapisów v1. Nowe pozycje dopisuj na końcu grupy.
const COSTS = [
	[25, 60, 130, 280, 560, 1000, 1750, 2800, 4700, 7600],
	[30, 70, 145, 290, 600, 1150, 2100, 3600, 5900, 9100],
	[50, 95, 170, 325, 720, 1350, 2300, 3900, 6400, 9900]
]
const KIT = [
[
	{"id": "plank", "name": "Deska z płotu", "art": "board", "price": 0, "info": "+0 km/h  ·  automat", "desc": "Jedna drzazga na każdy kilometr. Na razie jedna wystarczy.", "type": "pasywny", "launch": 0, "kick": 0},
	{"id": "box", "name": "Skrzynka po jajach", "art": "crate", "price": 35, "info": "+13 km/h  ·  automat", "desc": "Z górki jedzie świetnie. Na szczęście górka jest w komplecie.", "type": "pasywny", "launch": 13, "kick": 0},
	{"id": "scoot", "name": "Hulajnoga", "art": "board", "price": 100, "info": "+18 km/h  ·  E daje +14", "desc": "Odepchnij się tuż przed końcem rampy.", "type": "aktywny", "launch": 18, "kick": 14},
	{"id": "cart", "name": "Taczka sąsiada", "art": "car", "price": 240, "info": "+30 km/h  ·  automat", "desc": "Zapomnij o hamowaniu. Sąsiad też zapomniał.", "type": "pasywny", "launch": 30, "kick": 0},
	{"id": "ski", "name": "Narty na smalcu", "art": "board", "price": 450, "info": "+27 km/h  ·  E daje +24", "desc": "Zeskocz tuż przy krawędzi. Smalec zrobi resztę.", "type": "aktywny", "launch": 27, "kick": 24},
	{"id": "race", "name": "Wózek pocztowy", "art": "crate", "price": 800, "info": "+42 km/h  ·  automat", "desc": "Ma tylko jeden adres. Jak najdalej stąd.", "type": "pasywny", "launch": 42, "kick": 0},
	{"id": "mower", "name": "Kosiarka turbo", "art": "car", "price": 1350, "info": "+40 km/h  ·  E daje +26", "desc": "W odpowiednim momencie puść sprzęgło.", "type": "aktywny", "launch": 40, "kick": 26},
	{"id": "sled", "name": "Ślizgacz z wanny", "art": "board", "price": 2200, "info": "+55 km/h  ·  automat", "desc": "W razie wodowania zatkaj odpływ.", "type": "pasywny", "launch": 55, "kick": 0},
	{"id": "tractor", "name": "Ciągnik bez kabiny", "art": "car", "price": 3700, "info": "+49 km/h  ·  E daje +32", "desc": "Wstrzel się w zielone pole i zostaw koła na rampie.", "type": "aktywny", "launch": 49, "kick": 32},
	{"id": "rail", "name": "Wagonik z kopalni", "art": "crate", "price": 5900, "info": "+69 km/h  ·  automat", "desc": "Na zakrętach gubi śrubki. Tu ich nie ma.", "type": "pasywny", "launch": 69, "kick": 0},
	{"id": "drag", "name": "Kurnik GT", "art": "car", "price": 9700, "info": "+65 km/h  ·  E daje +41", "desc": "Jeden dobry strzał ze sprzęgła i kogut znika.", "type": "aktywny", "launch": 65, "kick": 41},
	{"id": "express", "name": "Bocian Express", "art": "car", "price": 15200, "info": "+88 km/h  ·  automat", "desc": "Bilet w jedną stronę. Miejsce przy oknie.", "type": "pasywny", "launch": 88, "kick": 0},
	{"id": "omega_car", "name": "Omega • Proca", "art": "car", "price": 19600, "info": "+88 km/h  ·  E daje +54", "desc": "Załoga naciąga gumę do granic pastwiska. Wybij się na zielonym polu.", "type": "aktywny", "launch": 88, "kick": 54}
],
[
	{"id": "napkin", "name": "Papier po maśle", "art": "kite", "price": 0, "info": "+0 s  ·  limit 78 km/h", "desc": "Papier lekko koryguje tor lotu. Przytrzymaj strzałkę przez nieco ponad 3 s, żeby zrobić obrót.", "type": "szybowiec", "glide": 0, "cap": 78},
	{"id": "bag", "name": "Torba na chleb", "art": "kite", "price": 45, "info": "+2,2 s  ·  limit 94 km/h", "desc": "Lepiej trzyma kurs po obrocie i wolniej wytraca prędkość.", "type": "szybowiec", "glide": 1.8, "cap": 94},
	{"id": "kite", "name": "Latawiec", "art": "kite", "price": 130, "info": "+5 s  ·  limit 112 km/h", "desc": "Kij, sznurek i wczorajsza gazeta.", "type": "szybowiec", "glide": 4, "cap": 112},
	{"id": "mill", "name": "Wiatraczek", "art": "fan", "price": 245, "info": "Wirnik 8,3 s  ·  limit 102 km/h", "desc": "Trzymaj dziób poziomo, żeby powoli nabierać wysokości.", "type": "wirnik", "glide": 6, "cap": 102,
	 "prop": {"lift": 0.42, "keep_x": 0.995, "keep_y": 0.991, "fuel": 275, "decay": 25, "spin": 1.2, "spin_ratio": 1.0, "gravity": 0.4}},
	{"id": "bat", "name": "Parasol ogrodowy", "art": "glider", "price": 350, "info": "+8,7 s  ·  limit 138 km/h", "desc": "Szeroka czasza ułatwia pierwsze dłuższe loty.", "type": "szybowiec", "glide": 7, "cap": 138},
	{"id": "rotor", "name": "Wiatrak z kuchni", "art": "fan", "price": 570, "info": "Wirnik 16,7 s  ·  limit 128 km/h", "desc": "Lekko pochyl dziób w dół, żeby nabrać prędkości.", "type": "wirnik", "glide": 10, "cap": 128,
	 "prop": {"lift": 0.55, "keep_x": 0.998, "keep_y": 0.992, "fuel": 550, "decay": 35, "spin": 1.5, "spin_ratio": 1.0, "gravity": 0.4}},
	{"id": "cloth", "name": "Obrus w kratę", "art": "kite", "price": 880, "info": "+13,6 s  ·  limit 166 km/h", "desc": "Nie leć nad piknikiem. Mogą go rozpoznać.", "type": "szybowiec", "glide": 11, "cap": 166},
	{"id": "duck", "name": "Kacze lotki", "art": "glider", "price": 1350, "info": "+18,6 s  ·  limit 186 km/h", "desc": "W sam raz na wycieczkę do portu.", "type": "szybowiec", "glide": 15, "cap": 186},
	{"id": "gyro", "name": "Żyrokopter", "art": "fan", "price": 2100, "info": "Wirnik 25,8 s  ·  limit 167 km/h", "desc": "Unieś dziób, żeby wyhamować i polecieć do tyłu.", "type": "wirnik", "glide": 20, "cap": 167,
	 "prop": {"lift": 0.66, "keep_x": 0.99855, "keep_y": 0.9915, "fuel": 850, "decay": 42.5, "spin": 1.75, "spin_ratio": 1.0, "gravity": 0.4}},
	{"id": "dune", "name": "Skrzydło wydmowe", "art": "glider", "price": 3000, "info": "+26 s  ·  limit 209 km/h", "desc": "Lubi nurkowanie. Piasek trochę mniej.", "type": "szybowiec", "glide": 21, "cap": 209},
	{"id": "sail", "name": "Żagiel z kutra", "art": "kite", "price": 4100, "info": "+31 s  ·  limit 217 km/h", "desc": "Połowa masztu wystaje, ale ciągnie jak trzeba.", "type": "szybowiec", "glide": 25, "cap": 217},
	{"id": "mixer", "name": "Śmigłowiec", "art": "fan", "price": 5100, "info": "Wirnik 34,8 s  ·  limit 195 km/h", "desc": "Szybko się obraca. Wystarczy krótkie stuknięcie w strzałkę.", "type": "wirnik", "glide": 31, "cap": 195,
	 "prop": {"lift": 0.77, "keep_x": 0.9991, "keep_y": 0.991, "fuel": 1150, "decay": 50, "spin": 2.0, "spin_ratio": 1.0, "gravity": 0.4}},
	{"id": "alba", "name": "Albatros", "art": "glider", "price": 6800, "info": "+39,7 s  ·  limit 240 km/h", "desc": "Stworzony do przekraczania morza.", "type": "szybowiec", "glide": 32, "cap": 240},
	{"id": "dragon", "name": "Ważka", "art": "fan", "price": 8700, "info": "Wirnik 41,7 s  ·  limit 219 km/h", "desc": "Dwa wirniki. Pochyl je do przodu, żeby lecieć nisko i szybko.", "type": "wirnik", "glide": 39, "cap": 219,
	 "prop": {"lift": 0.88, "keep_x": 0.9994, "keep_y": 0.9925, "fuel": 1375, "decay": 55, "spin": 1.55, "spin_ratio": 0.875, "gravity": 0.5}},
	{"id": "ray", "name": "Płaszczka", "art": "glider", "price": 10600, "info": "+49,6 s  ·  limit 265 km/h", "desc": "Płaska, szybka i odporna na mewy.", "type": "szybowiec", "glide": 40, "cap": 265},
	{"id": "heli", "name": "Helikopter ratunkowy", "art": "fan", "price": 13400, "info": "Wirnik 48,5 s  ·  limit 232 km/h", "desc": "Najmocniejszy ciąg. Wyrównaj klawiszem S, żeby się wznieść.", "type": "wirnik", "glide": 50, "cap": 232,
	 "prop": {"lift": 0.99, "keep_x": 0.9997, "keep_y": 0.994, "fuel": 1600, "decay": 60, "spin": 1.1, "spin_ratio": 0.75, "gravity": 0.6}},
	{"id": "stork", "name": "Skrzydła bociana", "art": "glider", "price": 16900, "info": "+59,5 s  ·  limit 289 km/h", "desc": "Podpatrzone na dachu sąsiada.", "type": "szybowiec", "glide": 48, "cap": 289},
	{"id": "condor", "name": "Kondor polarny", "art": "glider", "price": 23000, "info": "+70,7 s  ·  limit 315 km/h", "desc": "Długodystansowe pióra na mroźny poranek.", "type": "szybowiec", "glide": 57, "cap": 315},
	{"id": "omega_wing", "name": "Omega • Orzeł", "art": "glider", "price": 28500, "info": "+83 s  ·  limit 365 km/h", "desc": "Pożyczyłem pióra od orła. Lećmy, zanim wróci.", "type": "szybowiec", "glide": 67, "cap": 365}
],
[
	{"id": "none_boost", "name": "Bez napędu", "art": "none", "price": 0, "info": "Paliwo nie jest potrzebne", "desc": "Tylko ty, wiatr i siła rozpędu.", "type": "brak", "mode": 0, "thrust": 0, "capacity": 0},
	{"id": "cola", "name": "Gazowana oranżada", "art": "soda", "price": 65, "info": "Dozuj  ·  +16/s przez 2.4 s", "desc": "Przytrzymaj spację. Puść, żeby oszczędzić paliwo.", "type": "dozowany", "mode": 1, "thrust": 16, "capacity": 2.4},
	{"id": "cork", "name": "Korek od szampana", "art": "soda", "price": 150, "info": "Impuls  ·  3 × +19 km/h", "desc": "Każde naciśnięcie spacji wystrzeliwuje jeden ładunek.", "type": "impuls", "mode": 3, "thrust": 19, "capacity": 3},
	{"id": "spark", "name": "Rakieta z odpustu", "art": "rocket", "price": 275, "info": "Trzymaj  ·  +27/s przez 3.8 s", "desc": "Trzymaj spację, żeby przyspieszać. Puść, by odciąć ciąg i zachować paliwo.", "type": "dozowany", "mode": 1, "thrust": 27, "capacity": 3.8},
	{"id": "pump", "name": "Pompka rowerowa", "art": "soda", "price": 470, "info": "Dozuj  ·  +20/s przez 4.6 s", "desc": "Przytrzymaj spację. Puść, żeby oszczędzić paliwo.", "type": "dozowany", "mode": 1, "thrust": 20, "capacity": 4.6},
	{"id": "lemon", "name": "Lemoniada XL", "art": "soda", "price": 740, "info": "Impuls  ·  4 × +29 km/h", "desc": "Każde naciśnięcie spacji wystrzeliwuje jeden ładunek.", "type": "impuls", "mode": 3, "thrust": 29, "capacity": 4},
	{"id": "powder", "name": "Fajerwerki z młyna", "art": "rocket", "price": 1120, "info": "Odpal raz  ·  +31/s przez 5.4 s", "desc": "Naciśnij spację raz. Fajerwerki płoną do końca zapasu.", "type": "fajerwerki", "mode": 2, "thrust": 31, "capacity": 5.4},
	{"id": "leaf", "name": "Dmuchawa do liści", "art": "jet", "price": 1600, "info": "Dozuj  ·  +23/s przez 6.6 s", "desc": "Przytrzymaj spację. Puść, żeby oszczędzić paliwo.", "type": "dozowany", "mode": 1, "thrust": 23, "capacity": 6.6},
	{"id": "pepper", "name": "Papryka chilli", "art": "rocket", "price": 2300, "info": "Impuls  ·  5 × +35 km/h", "desc": "Każde naciśnięcie spacji wystrzeliwuje jeden ładunek.", "type": "impuls", "mode": 3, "thrust": 35, "capacity": 5},
	{"id": "comet", "name": "Kometa z szopy", "art": "rocket", "price": 3200, "info": "Trzymaj  ·  +37/s przez 7.5 s", "desc": "Trzymaj spację, żeby przyspieszać. Puść, by odciąć ciąg i zachować paliwo.", "type": "dozowany", "mode": 1, "thrust": 37, "capacity": 7.5},
	{"id": "blower", "name": "Turbina z suszarki", "art": "jet", "price": 4300, "info": "Dozuj  ·  +25/s przez 8.5 s", "desc": "Przytrzymaj spację. Puść, żeby oszczędzić paliwo.", "type": "dozowany", "mode": 1, "thrust": 25, "capacity": 8.5},
	{"id": "corn", "name": "Wyrzutnia kolb", "art": "soda", "price": 5900, "info": "Impuls  ·  6 × +39 km/h", "desc": "Każde naciśnięcie spacji wystrzeliwuje jeden ładunek.", "type": "impuls", "mode": 3, "thrust": 39, "capacity": 6},
	{"id": "honey", "name": "Rakieta na miód", "art": "rocket", "price": 7400, "info": "Trzymaj  ·  +44/s przez 10 s", "desc": "Trzymaj spację, żeby przyspieszać. Puść, by odciąć ciąg i zachować paliwo.", "type": "dozowany", "mode": 1, "thrust": 44, "capacity": 10},
	{"id": "air", "name": "Odrzutowy piecyk", "art": "jet", "price": 9200, "info": "Dozuj  ·  +31/s przez 12 s", "desc": "Przytrzymaj spację. Puść, żeby oszczędzić paliwo.", "type": "dozowany", "mode": 1, "thrust": 31, "capacity": 12},
	{"id": "feather", "name": "Pióropusz", "art": "rocket", "price": 11500, "info": "Impuls  ·  7 × +46 km/h", "desc": "Każde naciśnięcie spacji wystrzeliwuje jeden ładunek.", "type": "impuls", "mode": 3, "thrust": 46, "capacity": 7},
	{"id": "sun", "name": "Rakieta słoneczna", "art": "rocket", "price": 14500, "info": "Trzymaj  ·  +55/s przez 14 s", "desc": "Trzymaj spację, żeby przyspieszać. Puść, by odciąć ciąg i zachować paliwo.", "type": "dozowany", "mode": 1, "thrust": 55, "capacity": 14},
	{"id": "jet", "name": "Silnik odrzutowy", "art": "jet", "price": 18200, "info": "Dozuj  ·  +39/s przez 16 s", "desc": "Przytrzymaj spację. Puść, żeby oszczędzić paliwo.", "type": "dozowany", "mode": 1, "thrust": 39, "capacity": 16},
	{"id": "pulse", "name": "Pulsar", "art": "jet", "price": 22600, "info": "Impuls  ·  9 × +57 km/h", "desc": "Każde naciśnięcie spacji wystrzeliwuje jeden ładunek.", "type": "impuls", "mode": 3, "thrust": 57, "capacity": 9},
	{"id": "omega_engine", "name": "Omega • Plazma", "art": "jet", "price": 26300, "info": "Dozuj  ·  +52/s przez 18 s", "desc": "Używaj krótkimi seriami. Zapas ciągu wystarczy na lot ku gwiazdom.", "type": "dozowany", "mode": 1, "thrust": 52, "capacity": 18}
],
[
	{"id": "none_load", "name": "Pusty hak", "art": "none", "price": 0, "info": "Siła ×1  ·  lot −0%", "desc": "Nic nie ciąży. Łatwiej pobić rekord odległości.", "type": "gadżet", "mass": 1, "loss": 0, "flat": 0},
	{"id": "cornbag", "name": "Worek kukurydzy", "art": "tank", "price": 40, "info": "Siła ×1.15  ·  lot −3%", "desc": "Lekki balast na pierwsze spotkanie ze słomą.", "type": "ładunek", "mass": 1.15, "loss": 3, "flat": 0},
	{"id": "parasol", "name": "Parasolka", "art": "umbrella", "price": 95, "info": "+15% czasu szybowania", "desc": "Rozkłada się w powietrzu. Przydaje się przy biciu rekordów.", "type": "gadżet", "mass": 1, "loss": 0, "flat": 0},
	{"id": "potato", "name": "Worek ziemniaków", "art": "tank", "price": 175, "info": "Siła ×1.3  ·  lot −6%", "desc": "Dwadzieścia kilo argumentów.", "type": "ładunek", "mass": 1.3, "loss": 6, "flat": 0},
	{"id": "spring", "name": "Sprężyna z łóżka", "art": "spring", "price": 330, "info": "Jedno odbicie od ziemi", "desc": "Po przyziemieniu masz drugą szansę na lot.", "type": "gadżet", "mass": 1, "loss": 0, "flat": 0},
	{"id": "brick", "name": "Paleta cegieł", "art": "tank", "price": 630, "info": "Siła ×1.5  ·  lot −10%", "desc": "Cegły z komina. Bociany już z niego nie korzystają.", "type": "ładunek", "mass": 1.5, "loss": 10, "flat": 0},
	{"id": "can", "name": "Dodatkowy zbiornik", "art": "tank", "price": 1100, "info": "+35% paliwa", "desc": "Większy bak albo więcej impulsów.", "type": "gadżet", "mass": 1, "loss": 0, "flat": 0},
	{"id": "pow", "name": "Petarda", "art": "rocket", "price": 1800, "info": "+75 siły na jedno trafienie", "desc": "Po wybuchu lecisz dalej z pustym hakiem.", "type": "gadżet", "mass": 1, "loss": 2, "flat": 75},
	{"id": "anvil", "name": "Kowadło", "art": "tank", "price": 3200, "info": "Siła ×1.75  ·  lot −15%", "desc": "Solidny wybór na spotkanie z Krakenem.", "type": "ładunek", "mass": 1.75, "loss": 15, "flat": 0},
	{"id": "diesel", "name": "Silnik traktora", "art": "tank", "price": 6900, "info": "Siła ×2  ·  lot −20%", "desc": "Sam silnik. Traktor za bardzo ciążył.", "type": "ładunek", "mass": 2, "loss": 20, "flat": 0},
	{"id": "bomb", "name": "Beczka prochu", "art": "rocket", "price": 10800, "info": "+165 siły na jedno trafienie", "desc": "Zapas prochu wystarczy na jednego przeciwnika.", "type": "gadżet", "mass": 1, "loss": 4, "flat": 165},
	{"id": "meteor", "name": "Fragment meteorytu", "art": "tank", "price": 16500, "info": "Siła ×2.5  ·  lot −30%", "desc": "Cała siła spadającej gwiazdy. W zestawie kratery.", "type": "ładunek", "mass": 2.5, "loss": 30, "flat": 0},
	{"id": "omega_load", "name": "Omega • Kometa", "art": "tank", "price": 22200, "info": "Siła ×3  ·  lot −20%", "desc": "Kawałek komety. Starczy na kilka przeszkód po drodze.", "type": "ładunek", "mass": 3, "loss": 20, "flat": 0}
]
]
