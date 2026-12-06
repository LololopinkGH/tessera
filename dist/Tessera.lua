-- core.lua
--[[
	Tessera UI
	A Roblox interface library with a hand-drawn pixel sprite set.

	Plain Lua 5.1 syntax, so it runs from an executor through loadstring
	and also as a ModuleScript in Studio.

		local Library = loadstring(game:HttpGet(URL))()
		local Window = Library:CreateWindow({ Title = "My hub" })
		local Tab = Window:AddTab({ Title = "Combat", Icon = "auto" })
]]

local SpriteData = {
	alarm = "@11101101C110D1014261338024478442A4271653A63338842D10BD10",
	alien = "@5253339224B11503E50362342702721BD7023802C80249026934B9025A52",
	anchor = "@6130521192116432741A35912A11CA113B11BB114C11AC116D31",
	anvil = "@14D024C14492645759723AB1",
	apple = "@A11182307310442294293591261126055685181148A148253993",
	arrow = "@A140B131C123E104B401A50196018701780169011A115A012B221D014D11",
	arrow_down = "@721B2711C7113811B8114911A9115A516A32",
	arrow_left = "@7211631154114515362327B16A025B207C11",
	arrow_right = "@721183119411A515A62327B19A028B207C11",
	arrow_up = "@721B633254514511A5113611B6112711C711",
	axe = "@B11D32172335245325A1",
	backpack = "@52504314A31424B31517D51749742CB1",
	ball = "@514142603310635824063301544954761514459436854567",
	ban = "@613142703322A320B311C3022407D407650216135620D6137711881199113A02AA223B113C204D706D31",
	bank = "@72135352349115D0271357139713C7131CD0",
	baseball = "@5142612C42612420A42015245541B52458412A20AA204B615B42",
	basketball = "@51158115422182212412B4121521B521182158158815B8212812B8124B218B21",
	bat = "@130563029302E30524067417D4062514C5141642A64257526733",
	battery = "@14B11417B63347411AB1",
	beachball = "@514133136123A3132422A4221541710C954167201841984128226A23A813A82238135C41",
	bee = "@541794124570555185063730A723A7142812A83119503932A940",
	bell = "@711952584377349628B219D16C307C11",
	belloff = "@111022107212331093134410A4135510854036156610B5133724771038338810295299101A71AA10BB10CC107D11DD10",
	bicycle = "@B210B20543205305A413556075014611C602273087118704D7041810180368032B015B019B01CB012C309C30",
	bird = "@83217414A415A5309614373318A028415A4167058A02",
	boat = "@7309741465335652476138801AD02AB13A92",
	bolt = "@715062505350445235907532269068306821680359214B113D10",
	bomb = "@D102C220833083214540361066372710270557551813487348463A63",
	bone = "@2515C5151633B63317D1",
	book = "@32A052825219B229231956853DA0",
	bookmark = "@3198312A31399139A12A311BB11B310CC10C",
	boom = "@711432016233C2014308B3084416A41625B0165096501850985029B0693379143B01CB01",
	boots = "@733815201730786319206982",
	bow = "@1150226031027330440094205500A5206600B5117700C71188009900D914AA00BB00CC20E905",
	bowling = "@5141420AA20A33187104A3182426A426155415C095445845",
	box = "@13D11342A34227B12735A7352AB2",
	bread = "@4471642225B0A5311634B6342734772428B3",
	brush = "@D110C210B310A41095127622673158314A132B411C22",
	bucket = "@43703400C4002505D50516D13696",
	bug = "@4200A200530193015440462686263734873428428842",
	bulb = "@6238437134046464430226115654568147725C506C31",
	bullet = "@71166235530BA30B59554D71",
	burger = "@4171614322B01331C32114D01601361166119611C61117D019D11CD02CB1",
	butterfly = "@231363009300C31334137417B4134515A5153912B9122A30AA30",
	cactus = "@721B633A2513C613386169614D70",
	cake = "@41018101C10132107210B21034157415B41516D116033623A623E60319D01BD2",
	calendar = "@5202A20223B126B0260646167616A616D60628B02AB07A622CB0",
	camera = "@5332143714D15303A4427712B43768301A41AA411BD0",
	candy = "@1515D51516235653C62317D1",
	car = "@545074164510A5103613B61317D217236733C7234B10AB10",
	card = "@24B115D017D117137704B7332AB1",
	cards = "@328123412332232983419332A329382578009825294089403B82",
	carrot = "@A111B106D211B3128432841575236632585049224A403B112C201D10",
	cart = "@12203203449344A2548454065A806C11BC11",
	cash = "@14D014074471E407363096301741A741393099304A711BD0",
	castle = "@13194319A319D3191442A4427513462396231844A844",
	cat = "@2208D2083308C3082422B42225B165344913A913650595057B114C70",
	chart = "@C218841646141CC0",
	chat = "@22B21315D3155217921727B2371452083705",
	check = "@C311B411A51126119611371187114811781159216902",
	cheese = "@B333D3198434559165522621261417157870C824193169335A425B911CD0",
	chess = "@622B5341466058454A633B822CA1",
	chest = "@329323B214D11745A74578101AD2",
	chevron_down = "@3511B5114611A6115711971168317812",
	chevron_left = "@9311841175116613572189027A209B11",
	chevron_right = "@5311641175118613872179026A205B11",
	chevron_up = "@75126631571197114811A8113911B911",
	chicken = "@4212330653185424D5131660C61337B14624B7135A617A03AA036D109D10",
	chip = "@420A62028202A20A338124A03318A31826206622A6202820A8202AA03A816A028A02",
	clipboard = "@633234183491B4183790399099333B91",
	clock = "@5151323B82442349B3291555B53538955856",
	close = "@3311B3114411A4025511952066335902A9024A209A203B11BB11",
	cloud = "@44363555A52516C407E2",
	clover = "@613452522525B5251643711DA64317D16A345B52C516DC10",
	code = "@84112511B51116137611C6130721C72168112911B9115A11",
	coffee = "@4201820133017301169417B0C8111AB0268536671DA0",
	coin = "@51513211B2112311C311545715154575D5152B11CB113C11BC115D51",
	coins = "@22A213C026A217C02AA21BC0",
	compass = "@61314211A2113311B3112411C411951195041613664066028611D613590179202A115A10CA113B11BB114C11AC116D31",
	cone = "@72126331565149743B921CD1",
	cookie = "@514261344251330824161562152495149643B614672349137B404C605C41",
	copy = "@6361A3262666",
	cow = "@2210C2103310B310447164382521B52147723912B9124B71",
	crab = "@2310C31014114401B401D4112511C511660596053710B71048725804A80419D039912B10CB101C10DC10",
	crosshair = "@711453514407B4073515B51517417711A7417A145B51",
	crown = "@13057315E30514146434D41415235553C52316D21AD1",
	cursor = "@410A42184326740785084652476148708C11",
	dagger = "@711C623748716C31",
	database = "@339224B127B12AB13A92",
	dice = "@32912319C31962342643964369343C91",
	dino = "@92089240830AB3318433866017027715280268238424C800297149134904",
	dislike = "@23155365547455805781632673188309",
	dog = "@4371535253077315A30734902514C514670497046A31",
	donut = "@5133514142603304A31324329432151451148550C5144408A20758059805B812294189147A2339227B404C605C41",
	door = "@311D3191711DB11D3762379039903D91",
	dot = "@65355653",
	dots = "@27117711C711",
	dots_vertical = "@721177117C11",
	download = "@72183511B5114611A611575167322B12CB122CB1",
	dragon = "@31014209434134702523656216D156373961B902D9023AB04A91",
	drop = "@711D623C5456457336066666281368734B024C71",
	dumbbell = "@3417B4171633B63317D1",
	egg = "@623B53514470350644016566566627B34775",
	eightball = "@51414211A2023311932024167400B416152465008500B52476006700870038137800A804491399225A43",
	error = "@613242703309C30924247113B4242532A532162316509650C623781669352AB14A73",
	exit = "@1251121B9311B407A520B6235791AA209B111C51",
	expand = "@2231A2312213C2132A13CA132C31AC31",
	external = "@A240C22214191451B411A511E203961187117811D8151CD1",
	eye = "@53413416A4161534A53466220740A7405A41",
	eyeoff = "@011012102310341074214510A51316245610C6143714671078108910B5049A105B31AB10BC10CD10DE10",
	factory = "@23198507D5077614C6166705B7255814A83229B189132CB0",
	feather = "@C122A21293128412D1147512C5116612B6115712A7119801491189107A003B002C001D00",
	file = "@32633372B408B517321A3790399099333B91",
	filter = "@23B0339143725353633663186327",
	fire = "@710662068305B30A5405A40A45722606963327321833A8333C219C304D61",
	fish = "@544154163580E5111622866207603732E81139805941",
	fist = "@42127212A212330753148314B317B42536A19634271249725954",
	flag = "@111D1264B21513C312258344",
	flashlight = "@A544164216D0767218D0",
	flower = "@613152502333A33314417411A4415750673177163A204B40AB207C40",
	folder = "@134214D117D5",
	football = "@54517402940235902630B6201731C721382278039803B81229B05952",
	footprints = "@312422423721972488429D20",
	frog = "@3320A320241354149414C41345731613D6132911C9113A91",
	gamepad = "@3491545264352511C5111614D614B70028135802A802C8132922B922",
	gear = "@602170042211B21133323323833293230612D6120740A74038239823393289327A042B11BB116D21",
	gem = "@427033126233B3122421B42115D017D027B137924773575467357716",
	ghost = "@515332922318C31815176136D5174725972519D2150857169716E508",
	gift = "@4220922033107311B31044701551955128459845",
	globe = "@5141421192113313A31324067402C40615146521C514381368217802A8134B119B115C41",
	golf = "@71035240620943019311340354128412B40346047607961448626823",
	grenade = "@622053038320A3016429455136802724A72428A02AA03C804C61",
	grid = "@2244924429449944",
	grip = "@A4117711A7114A117A11AA11",
	gun = "@13D213281333730467011850",
	halo = "@41702220B2204370653356514A733B922CB1",
	hammer = "@2173218212C1D312C212512C",
	hand = "@511D423A9519C615576729B139A2C606",
	hashtag = "@5313931325A14515851529A139137913",
	headphones = "@53513411B4112515C5153823A823",
	heart = "@322692262344834414C25446446564277408",
	heartbreak = "@322692262344834114529442156086502750933453178830493092178A1063088A017C00",
	heartplus = "@32239223234283421432A43227403731874087314960594169227903",
	helicopter = "@03C063163570E5132612669138616543480395061BA0",
	helmet = "@6234437334922615C615383498343B91",
	hoe = "@5171A12332213212A231952086107710681059104A103B102C101D10",
	home = "@72176336545545743637963727B118D0",
	hourglass = "@21B13113B113447154526434591099104A107A14AA103B136B33BB133C922DB1",
	icecream = "@711552544373349226B038904822882488324A7058146C317C12",
	image = "@13D11319D319961168045923A9034A721BD1",
	inbox = "@1417D4171843A843195299521AD1",
	infinity = "@2421B42115155501A501D5156603960367315901A9012A21BA21",
	info = "@6130422292273329A32924B02437A437165396534B726B33",
	joystick = "@62335351721B381529341AC22AA3",
	key = "@25311613561357912931A713D713",
	keyboard = "@14D014063402540274029402B402D412E4061614460266028602A602C60218D0D8121AD0",
	lantern = "@6130521392135352447125B03519B5198704781369312DB03D91",
	layers = "@71165254339214D01730B7303830983059501A307911BA303B309B305C507C11",
	leaf = "@91527224631454149123D11645149114C513B61337139713880379126A2137045B302C001D00",
	levelup = "@72126331541194114511A5113611B611781269315A119A114B11AB113C11BC11",
	like = "@8309741866262715577457815A805765",
	link = "@25319531161356138613C613574129319931",
	list = "@13115391171157911B115B91",
	lock = "@52504319A31926B1264696462A522BB1",
	log = "@04260470A43144339504E5040644A402D402B7106416A802D8020971A931",
	login = "@9251D21B431164075520662317815A204B119C51",
	mace = "@A118933584537571785069105A104B103C102D101E10",
	magnet = "@2231A2312533A5334823982339916933",
	mail = "@13D013093391E30915174372D51716265353C62617356334B7351844A84419D3",
	map = "@1239B2326439B209D213B610E209D714B833",
	maximize = "@22B2221AC21A2BB1",
	meat = "@814562735355447349103A122B021C11",
	medal = "@2120B1203220A220432093205450643456524771383398334B715B52",
	menu = "@23B127B12BB1",
	mic = "@613652542512C5123810B8104970693179145D50",
	minus = "@3791",
	moneybag = "@6120710563224461358095212641A6351843786098341A602C408C403D80",
	monitor = "@13D11317D31719D179135C50",
	moon = "@411B32292337164147257805497329B139927914",
	mountain = "@54114530361576153754B71428B329C21AD10BF0",
	mouse = "@521382134322832234318431378347645745",
	mushroom = "@5250333093302431A431150245229522E502467117D059536934",
	music = "@42914219C2192923A9231A419A41",
	mute = "@6309541745258510C51016539630A61399308A10CA10",
	next = "@2319B31924372555267327A1",
	octopus = "@5252721743713413B4134772571497143901C9012A01DA014C10AC10",
	ore = "@633144218431350495312632C61127418720D713188018125950C9126A712B105B80",
	owl = "@2201D2013302C3023490643174142506D5064611A61138046830C804294199415A527A134C01BC01",
	palette = "@5351633634902512C5121604D61317D047622A51AA302B904B61",
	palm = "@422192212321230263327314B321D3021402E4025501A5014601B60188127B124D70",
	parachute = "@5253721A33924313A31324B11501E5012700D7003800C8004900B9005A00AA006B31",
	pause = "@323B923B",
	paw = "@53129312442194212612C6122720B7206833591399134A71",
	pencil = "@B112C103A230B22193048422754066225722481339312B022C101D10",
	percent = "@3213C2102331B310A41095108610771068105910B9134A10AA313B102C10",
	phone = "@42613318A3184A223A808A224C60",
	pickaxe = "@5241331183312401C411D40215017520E502662057204820392039022A201B11",
	pig = "@2311C3113412B41255522614C6143813B813690099004B71",
	piggybank = "@535034268440B41515842516B52306E016D126949615",
	pin = "@5252432293223424A42467049704487158527814",
	pine = "@711D623A535144705656477138904A723B912CB0",
	pizza = "@11D124B0242174527461341357244742B405B41399126B317B12",
	plane = "@721A63365552369117D05B51",
	planet = "@6333447235910611E6111711D71118D03A904A716A32",
	play = "@221B233924572575269327A1",
	plus = "@73193791",
	podium = "@721363039303545058551924CA23",
	poison = "@61317117545245713616B616393049149930A9147A134B72",
	portal = "@51513211B2112319C31954505407A40776135B503C11BC115D51",
	potion = "@6131610491045250452095203610B6102715C71528B119326981B9323B623C915C52",
	power = "@73144401B4013505C5052613C6134A01BA014B706B31",
	previous = "@2319B31994377555567327A1",
	pumpkin = "@7210631344716432741425212513B521C5131713D71318D02A115A129A12CA114B71",
	puzzle = "@6317540784072527952727B1",
	question = "@61304210A21033197311B31924512447B427A51816539653962718D04B726B33",
	rabbit = "@4215A21566333713B713492299225B51",
	racket = "@514151037103910332803202B2022403440464048404A404C40326A03801580278069802B8014A606A24",
	radar = "@613142703320A32024118413C411852216138631D613771149112A11CA113C20AC204D706D31",
	radiation = "@2125A1251341934105417502A541662069245A424C60",
	rain = "@42343353A31314C124A248109810391089102B107B10CB101C106C10BC10",
	redo = "@A315A4234591361128123A114B21",
	refresh = "@5341C31334119441A4322515C9113A11BA115B51",
	rifle = "@D40205F1052405527514053305150506",
	ring = "@515242706133467037154611A720B7154C11AC115D51",
	robot = "@730915C115266524B52619C0590399032BA1",
	rock = "@643145703650A625275497402863A84219D129B2",
	rocket = "@7113620892085407A407771549713A12BA126D009D007E10",
	rod = "@C210B310E309A410951086107710681059104A10DA123B112C014C111D10",
	run = "@922164404520854036107622C6106801A8015901B9014A10CA013B102C10",
	sad = "@5142611842613308B3082416A4261524A53416C326245B424C60",
	safe = "@122912D1123292526513A219A2435631D219C814193299521AD1221A",
	save = "@131913C01324A44316D1D4181CD0",
	saw = "@150515405692184256138603A603C603E603",
	scissors = "@2211C2113311B3114411A41165079507565066325850492199213A03CA032B11CB113D20AD20",
	screwdriver = "@D110C210B310A410951086107712582249223A222B131C31",
	scroll = "@21B212D03193310CA12C3690963238903A932BB21CD0",
	scythe = "@4181B113223122122203B2211303A511971189117B116D11",
	search = "@42413311831124149416381188224961BA02AB20CC11",
	send = "@D214B33194217540750656506614C61237604732B712B7031870A8039903",
	server = "@23B123136343C31326B028B028136843C8132AB1",
	share = "@C104B222A340943175212651174129505A40CA047B60BB229C50",
	shark = "@73096417552646333790F7011811589209E018023902EA113B807715",
	shield = "@21B1214391432116C116472397233108C1085B506B317B12",
	shieldcheck = "@228322B12292D205C50422155244B60437126225A704481272069804591289046A327A13",
	shirt = "@422A922A23B314D14379",
	shoppingbag = "@6230530AA30A25B73598",
	shovel = "@A113A140D112A3409510861077038601383329241A42",
	shrink = "@4213A2132431A4312A31AA314A13AA13",
	shuriken = "@7104622354411520B5202640362286409622284088401920594169237904B920",
	skateboard = "@1510D51026B036913911B911",
	skull = "@52546237620B920B339324B21514D514291159129912C9114A03BA033B904D70",
	skullbones = "@51514203B20371135511951176115502A5021811D8111920C9204A10AA106B304C10AC101D111D20CD20DD11",
	sliders = "@411322B1961327B16B132CB1",
	slime = "@6333731844703516656126B02625B6251832B83229B2",
	smile = "@514242613308A31424166118B4161524B52416C1564249036623A9125A039A125B42",
	snake = "@62405330A310442156506750B8214A803B802C211D30",
	snow = "@710C62203300B3004400A4005500950026026622C60217C0590099004A00AA003B00BB006C20",
	soccer = "@511281124203A2033312A31224309430652416135642C6133704B7042921A9215B424C60",
	sort = "@421BA21B33322451151175117911D9118A519A32",
	sparkles = "@B104A2229340640A5626386219A0",
	spear = "@C121A223934095018601B2047701680159014A013B012C011D01",
	speedometer = "@53523490257125622543C516B6251744A74498501B509B50",
	spider = "@2210C21043017318B301643615105554D510369038901910D9104A01BA012C10CC10",
	spring = "@23B0C31225B0251227B0C71229B029122BB0",
	sprout = "@1321A3312421942135218530762067143A712B90",
	staff = "@A1309203B2329342850176016701580149013A012B011C01",
	star = "@7119633715D025B13592452695263A12BA122C01DC01",
	stop = "@3399",
	stopwatch = "@61307113535134499439265596455955",
	store = "@22B213D12203420362038203A203C203E30227B0271577157761C7152A62",
	storm = "@42343353A31314C124A27813782069215A406C106C01",
	success = "@6134610742715225339024802462D407C5071613B633A71638049825292289344A137A436B33",
	sun = "@71113311B311653556531711D7113B11BB117D11",
	swap = "@A115A22323B1481539232AB1",
	sword = "@D111C211B311A411951186112701771138016804492277023B027B022C021D11",
	swords = "@1111D1112211C2113311B3114411A41165049504565066325802A80229014903B903D9013A03CA032C30AC301D11DD11",
	tag = "@5392440635142622737817305893",
	target = "@51513211B2112311C311643115155505A505D5154613A61377116A312B11CB113C11BC115D51",
	tennis = "@51007129420162473301635524105429547415004547459226741792D900BA103655AB10AB019D00",
	tent = "@731364325551462196213820A8202920B9201A21CA211BD0",
	terminal = "@13D1131843A2162253931730638558134922B3381AD1",
	thermometer = "@6111520C820CA210A4105638A61049543A72",
	ticket = "@13D013326378638215D0232827B01833688319D01BD0",
	tomb = "@3172223282321328A328174487441AB10DE0",
	toolbox = "@53085350A308154615D17516A54618D3",
	torch = "@71046205A2056321A31354129421671097104970595169327915",
	tower = "@211251188118B1123282322B922B37812DA0",
	train = "@42713314B3142405D405467439914209B2093C00CC00",
	trash = "@623223B1362636907617A6264C71",
	tree = "@5158329723B515D2711C5D50",
	trident = "@2104711DD1043204C2044502B5024671",
	trophy = "@329313D01303E30326014274D60127105256C7106237721B5C514D70",
	truck = "@0484A504A520D603A74148610415D7122A10BA10",
	turtle = "@3450541425108510161446329612C620D61207B1A71308E0",
	ufo = "@63317316545074334515A51536911711D71129B03B10BB10",
	undo = "@431534232591B611C812BA018B21",
	unlock = "@5250431AA31127B1274697462B522CB1",
	upload = "@7217633254514511A5113611B6112B12CB122CB1",
	user = "@6235535359543A932BB2",
	useradd = "@32352353C515A75129540A93",
	userremove = "@32352353A75129540A93",
	users = "@32352353A33494522954A9341A73AA43",
	video = "@1496D514C62217D0",
	volleyball = "@514042349216331493252404C4061504A5348651582539522A705A433B804B61",
	volume = "@6309A3105417B41045258510C515165396138A10BB10AC10",
	wallet = "@538134A0168616D1E606B9101BD1",
	wand = "@B106A322846086017701680159014A013B012C011D01",
	warning = "@711362325419941946279627383598352AB02A439A431C519C511DD0",
	wateringcan = "@3330240774070585D510C61007C007911566",
	wave = "@534134219421A413253016367711084468040963D9130A82BA320BE1",
	wheat = "@711D62303311B3114411A41145703611B6114711A71148703911B9114A11AA114B70",
	whistle = "@5391730334412521162386038711292179013A31",
	wifi = "@535134902510C51016105651D61047703810B81069315A507913",
	wind = "@9220A32004B004A107D1B72208E0AA200C71",
	window = "@13D01308330253027372151615D0D3181BD0",
	wings = "@1303E3032407D4073507C5073616B6162734A73418509842985028421A509A50",
	wrench = "@B104E102A213D202A3319402850276026702580249023A022B021C11",
	zombie = "@3242329023183251A33194407513B32827B13A126A038A03AA225B52",
	zzz = "@9140C111B310A41195401661562249203A202B221C61",
}
local PaletteData = {
	K = "16161D",
	D = "3B3B47",
	G = "6E6E7C",
	g = "A9A9B6",
	W = "EDEDF2",
	M = "6B1F2A",
	R = "C8323C",
	r = "F0646A",
	T = "5C3520",
	t = "925A2F",
	n = "D29A5E",
	s = "F2C29A",
	Y = "B9781E",
	y = "F5CF47",
	L = "FFF1A8",
	o = "F08A32",
	F = "1F5B35",
	E = "3BA24B",
	e = "8ED34F",
	N = "1E2A5C",
	B = "3463C8",
	b = "6FB2F0",
	c = "9FE8F0",
	A = "2A8F8A",
	V = "4A2A73",
	P = "8A4FC9",
	p = "F08AC0",
}

local cloneref = cloneref or function(o) return o end

local function GetService(name)
	return cloneref(game:GetService(name))
end

local Players = GetService("Players")
local TweenService = GetService("TweenService")
local UserInputService = GetService("UserInputService")
local RunService = GetService("RunService")
local HttpService = GetService("HttpService")
local GuiService = GetService("GuiService")
local LocalPlayer = Players.LocalPlayer

local Library = {
	Name = "Tessera",
	Version = "1.0.0",
	Flags = {},
	Toggles = {},
	Options = {},
	Windows = {},
	Connections = {},
	Refreshers = {},
	UnloadCallbacks = {},
	Popups = {},
	ReducedMotion = false,
	IconRenderer = "Frames", -- "Frames" works everywhere; "Image" uses EditableImage when the game allows it
	AutoIcons = true,
	UseCanvasGroup = true,
	Folder = "Tessera",
	Scale = 1,
	Roundness = 1,
	Unloaded = false,
}

local Util = {}
local Motion = {}
local Fonts = {}
local Theme = {}
local Icons = {}

------------------------------------------------------------------------
-- Util
------------------------------------------------------------------------

local FontRoles = { "Regular", "Medium", "SemiBold", "Mono", "MonoMedium" }

function Util.Create(class, props, children)
	local inst = Instance.new(class)
	local themeMap, parent
	if props then
		for k, v in pairs(props) do
			if k == "Theme" then
				themeMap = {}
				for prop, key in pairs(v) do
					themeMap[prop] = key
				end
			elseif k == "Parent" then
				parent = v
			else
				inst[k] = v
			end
		end
		-- Text drawn in one of the library fonts follows Library:SetFont.
		local face = props.FontFace
		if face then
			for i = 1, #FontRoles do
				if face == Fonts[FontRoles[i]] then
					themeMap = themeMap or {}
					themeMap.FontFace = Fonts.Binders[FontRoles[i]]
					break
				end
			end
		end
	end
	if inst:IsA("GuiObject") and not (props and props.BorderSizePixel) then
		inst.BorderSizePixel = 0
	end
	if themeMap then
		Theme.Bind(inst, themeMap)
	end
	if children then
		for i = 1, #children do
			children[i].Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

-- Corners follow Library.Roundness (1 is the designed radius, 0 is square).
function Util.Corner(parent, radius)
	radius = radius or 6
	return Util.Create("UICorner", {
		Theme = {
			CornerRadius = function()
				return UDim.new(0, math.floor(radius * Library.Roundness + 0.5))
			end,
		},
		Parent = parent,
	})
end

function Util.Stroke(parent, key, transparency, thickness)
	return Util.Create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		Theme = { Color = key or "Border" },
		Parent = parent,
	})
end

function Util.Padding(parent, top, right, bottom, left)
	return Util.Create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or top or 0),
		PaddingBottom = UDim.new(0, bottom or top or 0),
		PaddingLeft = UDim.new(0, left or right or top or 0),
		Parent = parent,
	})
end

function Util.List(parent, padding, horizontal, halign, valign)
	return Util.Create("UIListLayout", {
		Padding = UDim.new(0, padding or 0),
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = valign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent,
	})
end

-- Makes `child` take the space left over in a horizontal list.
function Util.Fill(child)
	local ok = pcall(function()
		Util.Create("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill, Parent = child })
	end)
	return ok
end

function Util.Label(props)
	local p = {
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextSize = 13,
		FontFace = Fonts.Medium,
		Text = "",
		RichText = false,
		Theme = { TextColor3 = "Text" },
	}
	for k, v in pairs(props) do
		p[k] = v
	end
	return Util.Create("TextLabel", p)
end

function Util.Clamp(x, a, b)
	if x < a then return a end
	if x > b then return b end
	return x
end

function Util.Round(x, step)
	if not step or step <= 0 then return x end
	return math.floor(x / step + 0.5) * step
end

-- Decimal places a number needs: 2.5 -> 1, 0.05 -> 2, 10 -> 0.
function Util.Decimals(n)
	if not n then return 0 end
	local s = string.format("%.6f", math.abs(n))
	s = string.gsub(s, "0+$", "")
	local dot = string.find(s, ".", 1, true)
	if not dot then return 0 end
	return #s - dot
end

function Util.FromHex(hex)
	hex = string.gsub(tostring(hex), "#", "")
	if #hex == 3 then
		hex = string.sub(hex, 1, 1) .. string.sub(hex, 1, 1) .. string.sub(hex, 2, 2)
			.. string.sub(hex, 2, 2) .. string.sub(hex, 3, 3) .. string.sub(hex, 3, 3)
	end
	local r = tonumber(string.sub(hex, 1, 2), 16)
	local g = tonumber(string.sub(hex, 3, 4), 16)
	local b = tonumber(string.sub(hex, 5, 6), 16)
	if not (r and g and b) then return nil end
	return Color3.fromRGB(r, g, b)
end

function Util.ToHex(c)
	return string.format("%02X%02X%02X",
		math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

function Util.Luminance(c)
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

function Util.Fire(fn, ...)
	if type(fn) ~= "function" then return end
	local args = { ... }
	local n = select("#", ...)
	task.spawn(function()
		local ok, err = pcall(fn, unpack(args, 1, n))
		if not ok then
			warn("[Tessera] callback error: " .. tostring(err))
		end
	end)
end

function Util.Connect(signal, fn)
	local c = signal:Connect(fn)
	Library.Connections[#Library.Connections + 1] = c
	return c
end

function Util.Signal()
	local handlers = {}
	local s = {}
	function s:Connect(fn)
		handlers[#handlers + 1] = fn
		return {
			Disconnect = function()
				for i = #handlers, 1, -1 do
					if handlers[i] == fn then
						table.remove(handlers, i)
					end
				end
			end,
		}
	end
	function s:Fire(...)
		for i = 1, #handlers do
			Util.Fire(handlers[i], ...)
		end
	end
	return s
end

-- Pointer position in AbsolutePosition space. In a PlayerGui, AbsolutePosition is
-- measured from below the top bar even for an IgnoreGuiInset ScreenGui, while
-- GetMouseLocation is measured from the real top of the screen. Our full-screen
-- ScreenGui's own AbsolutePosition is where the real top sits in that space
-- ((0, -58) in a PlayerGui), so this also holds under gethui() or CoreGui.
function Util.Pointer(input)
	local inset = GuiService:GetGuiInset()
	local screen
	if input and input.UserInputType == Enum.UserInputType.Touch then
		screen = Vector2.new(input.Position.X, input.Position.Y) + inset
	else
		screen = UserInputService:GetMouseLocation()
	end
	local gui = Library.Gui
	local origin = gui and gui.Parent and gui.AbsolutePosition or -inset
	return screen + origin
end

-- Converts an AbsolutePosition-space point into offsets for a child of `container`.
function Util.ToLocal(container, point)
	return point - container.AbsolutePosition
end

function Util.Inside(gui, pos)
	if not gui or not gui.Parent then return false end
	local p, s = gui.AbsolutePosition, gui.AbsoluteSize
	return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

function Util.IsPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

function Util.IsMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- Starts a pointer drag; onMove(pos, input) runs until the press ends.
function Util.Drag(input, onMove, onEnd)
	local moveConn, endConn
	moveConn = UserInputService.InputChanged:Connect(function(i)
		if Util.IsMove(i) then
			onMove(Util.Pointer(i), i)
		end
	end)
	endConn = UserInputService.InputEnded:Connect(function(i)
		if Util.IsPress(i) then
			moveConn:Disconnect()
			endConn:Disconnect()
			if onEnd then onEnd() end
		end
	end)
	onMove(Util.Pointer(input), input)
end

-- Accepts (flag, opts) or (opts) and returns flag, opts.
function Util.Opts(a, b)
	if type(a) == "table" then
		return a.Flag or a.Idx or a.Id, a
	end
	return a, b or {}
end

function Util.HasTitle(o)
	return o.Title ~= nil or o.Text ~= nil or o.Name ~= nil
end

function Util.Title(o, fallback)
	return o.Title or o.Text or o.Name or fallback or ""
end

------------------------------------------------------------------------
-- Motion
------------------------------------------------------------------------

Motion.Style = Enum.EasingStyle.Quint
Motion.Direction = Enum.EasingDirection.Out
Motion.Fast = 0.12
Motion.Base = 0.18
Motion.Slow = 0.26

-- Running tweens per instance, so a later instant change can stop an older tween
-- from finishing afterwards and painting a stale value back.
Motion.Active = {}

local function trackTween(inst, tween, props)
	local list = Motion.Active[inst]
	if not list then
		list = {}
		Motion.Active[inst] = list
	end
	list[tween] = props
	tween.Completed:Connect(function()
		list[tween] = nil
		if next(list) == nil and Motion.Active[inst] == list then
			Motion.Active[inst] = nil
		end
	end)
end

-- Stops running tweens on `inst` that animate any of the properties in `props`.
function Motion.Cancel(inst, props)
	local list = Motion.Active[inst]
	if not list then return end
	for tween, tweened in pairs(list) do
		local hit = false
		for k in pairs(props) do
			if tweened[k] ~= nil then
				hit = true
				break
			end
		end
		if hit then tween:Cancel() end
	end
end

function Motion.Tween(inst, props, duration, style, direction)
	duration = duration or Motion.Base
	if Library.ReducedMotion then
		duration = duration * 0.6
	end
	if duration <= 0 then
		Motion.Cancel(inst, props)
		for k, v in pairs(props) do
			inst[k] = v
		end
		return nil
	end
	local tween = TweenService:Create(inst, TweenInfo.new(duration, style or Motion.Style, direction or Motion.Direction), props)
	trackTween(inst, tween, props)
	tween:Play()
	return tween
end

-- Distance for small entrance offsets; calmer when reduced motion is on.
function Motion.Offset(px)
	if Library.ReducedMotion then
		return math.floor(px / 3)
	end
	return px
end

------------------------------------------------------------------------
-- Fonts
------------------------------------------------------------------------

-- Display name -> Enum.Font name, for the interface font picker.
Fonts.Choices = {
	{ "Builder Sans", "BuilderSans" }, { "Gotham", "Gotham" }, { "Montserrat", "Montserrat" },
	{ "Nunito", "Nunito" }, { "Ubuntu", "Ubuntu" }, { "Roboto", "Roboto" },
	{ "Source Sans", "SourceSansPro" }, { "Arimo", "Arimo" },
}

-- Accepts an Enum.Font name ("Gotham"), a display name from Fonts.Choices or a family path.
function Fonts.Family(name, fallback)
	if type(name) ~= "string" then return fallback end
	if string.find(name, "rbxasset", 1, true) then return name end
	for i = 1, #Fonts.Choices do
		if Fonts.Choices[i][1] == name then name = Fonts.Choices[i][2] end
	end
	local ok, fam = pcall(function()
		return Font.fromEnum(Enum.Font[name]).Family
	end)
	if ok and fam then return fam end
	return fallback
end

function Fonts.Build(sans, mono)
	Fonts.SansFamily = sans or Fonts.SansFamily
	Fonts.MonoFamily = mono or Fonts.MonoFamily
	Fonts.Regular = Font.new(Fonts.SansFamily, Enum.FontWeight.Regular)
	Fonts.Medium = Font.new(Fonts.SansFamily, Enum.FontWeight.Medium)
	Fonts.SemiBold = Font.new(Fonts.SansFamily, Enum.FontWeight.SemiBold)
	Fonts.Mono = Font.new(Fonts.MonoFamily, Enum.FontWeight.Regular)
	Fonts.MonoMedium = Font.new(Fonts.MonoFamily, Enum.FontWeight.Medium)
end

Fonts.Binders = {}
for i = 1, #FontRoles do
	local role = FontRoles[i]
	Fonts.Binders[role] = function() return Fonts[role] end
end

Fonts.SansName = "Builder Sans"
Fonts.Build(
	Fonts.Family("BuilderSans", "rbxasset://fonts/families/GothamSSm.json"),
	Fonts.Family("RobotoMono", "rbxasset://fonts/families/RobotoMono.json")
)

------------------------------------------------------------------------
-- Theme
------------------------------------------------------------------------

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

Theme.Presets = {
	Graphite = {
		Background = rgb(21, 21, 24), Sidebar = rgb(16, 16, 19), Surface = rgb(27, 27, 31),
		Control = rgb(36, 36, 41), ControlHover = rgb(45, 45, 51), Slot = rgb(32, 32, 37),
		Border = rgb(42, 42, 48), BorderStrong = rgb(60, 60, 68),
		Text = rgb(236, 236, 239), TextSecondary = rgb(161, 161, 170), TextMuted = rgb(108, 108, 118),
		Accent = rgb(242, 181, 68), AccentText = rgb(28, 21, 6),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Ink = {
		Background = rgb(15, 17, 23), Sidebar = rgb(11, 13, 18), Surface = rgb(21, 24, 32),
		Control = rgb(29, 33, 44), ControlHover = rgb(37, 42, 55), Slot = rgb(26, 30, 40),
		Border = rgb(36, 41, 54), BorderStrong = rgb(54, 61, 79),
		Text = rgb(230, 235, 244), TextSecondary = rgb(150, 160, 181), TextMuted = rgb(96, 105, 126),
		Accent = rgb(94, 200, 240), AccentText = rgb(5, 22, 31),
		Success = rgb(80, 200, 150), Warning = rgb(236, 170, 70), Danger = rgb(235, 86, 96),
	},
	Moss = {
		Background = rgb(18, 20, 18), Sidebar = rgb(13, 15, 13), Surface = rgb(25, 28, 25),
		Control = rgb(34, 38, 34), ControlHover = rgb(42, 47, 42), Slot = rgb(30, 34, 30),
		Border = rgb(40, 45, 40), BorderStrong = rgb(58, 65, 58),
		Text = rgb(232, 238, 230), TextSecondary = rgb(156, 166, 152), TextMuted = rgb(102, 112, 99),
		Accent = rgb(155, 209, 91), AccentText = rgb(15, 24, 6),
		Success = rgb(110, 205, 130), Warning = rgb(228, 170, 70), Danger = rgb(226, 86, 80),
	},
	Ember = {
		Background = rgb(22, 19, 18), Sidebar = rgb(17, 14, 13), Surface = rgb(30, 26, 24),
		Control = rgb(40, 35, 32), ControlHover = rgb(49, 43, 39), Slot = rgb(36, 31, 28),
		Border = rgb(48, 42, 38), BorderStrong = rgb(68, 60, 55),
		Text = rgb(240, 234, 230), TextSecondary = rgb(172, 160, 152), TextMuted = rgb(116, 106, 99),
		Accent = rgb(240, 127, 60), AccentText = rgb(31, 12, 2),
		Success = rgb(96, 196, 130), Warning = rgb(240, 180, 70), Danger = rgb(232, 80, 72),
	},
	Rose = {
		Background = rgb(22, 18, 21), Sidebar = rgb(17, 13, 16), Surface = rgb(30, 24, 28),
		Control = rgb(40, 32, 37), ControlHover = rgb(49, 40, 46), Slot = rgb(36, 29, 34),
		Border = rgb(48, 39, 45), BorderStrong = rgb(68, 56, 64),
		Text = rgb(242, 233, 238), TextSecondary = rgb(174, 158, 168), TextMuted = rgb(118, 104, 113),
		Accent = rgb(240, 128, 168), AccentText = rgb(36, 8, 20),
		Success = rgb(90, 196, 140), Warning = rgb(236, 174, 74), Danger = rgb(232, 80, 90),
	},
	Mono = {
		Background = rgb(18, 18, 18), Sidebar = rgb(13, 13, 13), Surface = rgb(25, 25, 25),
		Control = rgb(35, 35, 35), ControlHover = rgb(44, 44, 44), Slot = rgb(30, 30, 30),
		Border = rgb(42, 42, 42), BorderStrong = rgb(62, 62, 62),
		Text = rgb(238, 238, 238), TextSecondary = rgb(160, 160, 160), TextMuted = rgb(106, 106, 106),
		Accent = rgb(236, 236, 236), AccentText = rgb(18, 18, 18),
		Success = rgb(120, 200, 150), Warning = rgb(230, 180, 90), Danger = rgb(230, 95, 95),
	},
	Paper = {
		Background = rgb(244, 243, 240), Sidebar = rgb(235, 234, 230), Surface = rgb(255, 255, 255),
		Control = rgb(240, 239, 235), ControlHover = rgb(230, 229, 224), Slot = rgb(236, 235, 231),
		Border = rgb(222, 220, 214), BorderStrong = rgb(200, 198, 191),
		Text = rgb(28, 27, 31), TextSecondary = rgb(88, 86, 94), TextMuted = rgb(138, 136, 144),
		Accent = rgb(191, 92, 40), AccentText = rgb(255, 255, 255),
		Success = rgb(36, 150, 96), Warning = rgb(196, 128, 20), Danger = rgb(200, 50, 56),
	},
	Slate = {
		Background = rgb(18, 20, 26), Sidebar = rgb(13, 15, 21), Surface = rgb(24, 26, 32),
		Control = rgb(33, 35, 41), ControlHover = rgb(42, 44, 50), Slot = rgb(29, 31, 37),
		Border = rgb(39, 41, 47), BorderStrong = rgb(57, 59, 65),
		Text = rgb(234, 236, 240), TextSecondary = rgb(159, 161, 165), TextMuted = rgb(106, 108, 112),
		Accent = rgb(138, 150, 255), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Abyss = {
		Background = rgb(7, 8, 9), Sidebar = rgb(3, 4, 5), Surface = rgb(13, 14, 15),
		Control = rgb(22, 23, 24), ControlHover = rgb(31, 32, 33), Slot = rgb(18, 19, 20),
		Border = rgb(26, 27, 28), BorderStrong = rgb(44, 45, 46),
		Text = rgb(236, 237, 238), TextSecondary = rgb(161, 162, 163), TextMuted = rgb(108, 109, 110),
		Accent = rgb(52, 211, 186), AccentText = rgb(16, 16, 18),
		Success = rgb(70, 210, 140), Warning = rgb(240, 170, 60), Danger = rgb(240, 80, 86),
	},
	Dusk = {
		Background = rgb(24, 19, 28), Sidebar = rgb(19, 14, 23), Surface = rgb(30, 25, 34),
		Control = rgb(39, 34, 43), ControlHover = rgb(48, 43, 52), Slot = rgb(35, 30, 39),
		Border = rgb(45, 40, 49), BorderStrong = rgb(63, 58, 67),
		Text = rgb(238, 234, 241), TextSecondary = rgb(163, 159, 166), TextMuted = rgb(110, 106, 113),
		Accent = rgb(186, 160, 255), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Ocean = {
		Background = rgb(12, 19, 30), Sidebar = rgb(7, 14, 25), Surface = rgb(18, 25, 36),
		Control = rgb(27, 34, 45), ControlHover = rgb(36, 43, 54), Slot = rgb(23, 30, 41),
		Border = rgb(33, 40, 51), BorderStrong = rgb(51, 58, 69),
		Text = rgb(230, 236, 242), TextSecondary = rgb(155, 161, 167), TextMuted = rgb(102, 108, 114),
		Accent = rgb(70, 160, 255), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Crimson = {
		Background = rgb(24, 20, 20), Sidebar = rgb(19, 15, 15), Surface = rgb(30, 26, 26),
		Control = rgb(39, 35, 35), ControlHover = rgb(48, 44, 44), Slot = rgb(35, 31, 31),
		Border = rgb(45, 41, 41), BorderStrong = rgb(63, 59, 59),
		Text = rgb(239, 235, 235), TextSecondary = rgb(164, 160, 160), TextMuted = rgb(111, 107, 107),
		Accent = rgb(236, 72, 96), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(236, 166, 64), Danger = rgb(255, 118, 86),
	},
	Mint = {
		Background = rgb(18, 23, 21), Sidebar = rgb(13, 18, 16), Surface = rgb(24, 29, 27),
		Control = rgb(33, 38, 36), ControlHover = rgb(42, 47, 45), Slot = rgb(29, 34, 32),
		Border = rgb(39, 44, 42), BorderStrong = rgb(57, 62, 60),
		Text = rgb(234, 238, 236), TextSecondary = rgb(159, 163, 161), TextMuted = rgb(106, 110, 108),
		Accent = rgb(96, 226, 170), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Dune = {
		Background = rgb(25, 23, 18), Sidebar = rgb(20, 18, 13), Surface = rgb(31, 29, 24),
		Control = rgb(40, 38, 33), ControlHover = rgb(49, 47, 42), Slot = rgb(36, 34, 29),
		Border = rgb(46, 44, 39), BorderStrong = rgb(64, 62, 57),
		Text = rgb(240, 238, 233), TextSecondary = rgb(165, 163, 158), TextMuted = rgb(112, 110, 105),
		Accent = rgb(226, 190, 124), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Frost = {
		Background = rgb(240, 243, 247), Sidebar = rgb(230, 234, 240), Surface = rgb(255, 255, 255),
		Control = rgb(234, 238, 244), ControlHover = rgb(223, 228, 236), Slot = rgb(231, 235, 241),
		Border = rgb(216, 222, 231), BorderStrong = rgb(188, 196, 209),
		Text = rgb(19, 24, 33), TextSecondary = rgb(74, 84, 101), TextMuted = rgb(116, 126, 143),
		Accent = rgb(37, 99, 235), AccentText = rgb(255, 255, 255),
		Success = rgb(22, 150, 92), Warning = rgb(196, 124, 10), Danger = rgb(214, 48, 64),
	},
	Latte = {
		Background = rgb(246, 241, 232), Sidebar = rgb(238, 231, 219), Surface = rgb(252, 249, 243),
		Control = rgb(240, 234, 223), ControlHover = rgb(230, 222, 208), Slot = rgb(236, 229, 217),
		Border = rgb(224, 215, 200), BorderStrong = rgb(196, 184, 164),
		Text = rgb(38, 31, 24), TextSecondary = rgb(94, 82, 68), TextMuted = rgb(132, 119, 102),
		Accent = rgb(88, 120, 50), AccentText = rgb(255, 255, 255),
		Success = rgb(36, 140, 88), Warning = rgb(190, 120, 20), Danger = rgb(196, 52, 52),
	},
	Contrast = {
		Background = rgb(0, 0, 0), Sidebar = rgb(0, 0, 0), Surface = rgb(10, 10, 10),
		Control = rgb(28, 28, 28), ControlHover = rgb(44, 44, 44), Slot = rgb(20, 20, 20),
		Border = rgb(84, 84, 84), BorderStrong = rgb(140, 140, 140),
		Text = rgb(255, 255, 255), TextSecondary = rgb(214, 214, 214), TextMuted = rgb(168, 168, 168),
		Accent = rgb(255, 214, 10), AccentText = rgb(0, 0, 0),
		Success = rgb(64, 224, 128), Warning = rgb(255, 170, 0), Danger = rgb(255, 86, 86),
	},
}

Theme.Keys = {
	"Background", "Sidebar", "Surface", "Control", "ControlHover", "Slot", "Border", "BorderStrong",
	"Text", "TextSecondary", "TextMuted", "Accent", "AccentText", "Success", "Warning", "Danger",
}
Theme.BuiltIn = {}
for name in pairs(Theme.Presets) do Theme.BuiltIn[name] = true end

Theme.Order = {
	"Graphite", "Ink", "Slate", "Ocean", "Abyss", "Moss", "Mint", "Ember", "Dune", "Crimson", "Rose", "Dusk",
	"Mono", "Contrast", "Paper", "Frost", "Latte",
}
Theme.Name = "Graphite"
Theme.Current = {}
-- Strong keys on purpose: Roblox can drop a weak-table entry for an Instance that is
-- still on screen once Lua holds no other reference to it. Destroyed ones are pruned.
Theme.Registry = {}
Theme.Changed = Util.Signal()

for k, v in pairs(Theme.Presets.Graphite) do
	Theme.Current[k] = v
end

function Theme.Apply(inst, map)
	local cur = Theme.Current
	if Motion.Active[inst] then
		Motion.Cancel(inst, map)
	end
	for prop, key in pairs(map) do
		local v
		if type(key) == "function" then
			v = key(cur)
		else
			v = cur[key]
		end
		if v ~= nil then
			inst[prop] = v
		end
	end
end

function Theme.Bind(inst, map)
	local existing = Theme.Registry[inst]
	if existing then
		for k, v in pairs(map) do
			existing[k] = v
		end
	else
		Theme.Registry[inst] = map
	end
	Theme.Apply(inst, map)
end

function Theme.Unbind(inst, prop)
	local map = Theme.Registry[inst]
	if map then
		if prop then
			map[prop] = nil
		else
			Theme.Registry[inst] = nil
		end
	end
end

function Theme.Set(theme)
	local base = Theme.Presets.Graphite
	local src
	if type(theme) == "string" then
		src = Theme.Presets[theme]
		if not src then
			warn("[Tessera] unknown theme " .. theme)
			return
		end
		Theme.Name = theme
	elseif type(theme) == "table" then
		src = theme
		Theme.Name = theme.Name or "Custom"
	else
		return
	end
	if Theme.Presets[Theme.Name] and src ~= Theme.Presets[Theme.Name] then
		base = Theme.Presets[Theme.Name]
	end
	for k, v in pairs(base) do
		Theme.Current[k] = v
	end
	for k, v in pairs(src) do
		if type(v) == "string" and k ~= "Name" then v = Util.FromHex(v) end
		if typeof(v) == "Color3" then
			Theme.Current[k] = v
		end
	end
	Theme.Refresh()
end

-- color: a Color3 or a hex string ("#4F8CFF"). batched: repaint once at the end of the
-- frame, for colour pickers that change a key many times a second.
function Theme.SetColor(key, color, batched)
	if type(color) == "string" then color = Util.FromHex(color) end
	if typeof(color) ~= "Color3" then
		warn("[Tessera] " .. tostring(key) .. " needs a Color3 or hex string")
		return
	end
	Theme.Current[key] = color
	if not batched then
		Theme.Refresh()
	elseif not Theme.RefreshQueued then
		Theme.RefreshQueued = true
		task.defer(function()
			Theme.RefreshQueued = false
			Theme.Refresh()
		end)
	end
end

-- Forgets instances and icons that have been destroyed.
function Theme.Prune()
	for inst in pairs(Theme.Registry) do
		if inst.Parent == nil then Theme.Registry[inst] = nil end
	end
	for icon in pairs(Icons.Live) do
		if icon.Frame.Parent == nil then Icons.Live[icon] = nil end
	end
end

function Theme.Refresh()
	Theme.Prune()
	for inst, map in pairs(Theme.Registry) do
		Theme.Apply(inst, map)
	end
	for icon in pairs(Icons.Live) do
		icon:Recolor()
	end
	for i = 1, #Library.Refreshers do
		local ok, err = pcall(Library.Refreshers[i], true)
		if not ok then warn("[Tessera] refresh error: " .. tostring(err)) end
	end
	Theme.Changed:Fire(Theme.Name)
end

------------------------------------------------------------------------
-- Icons
------------------------------------------------------------------------

Icons.Palette = {}
Icons.Sprites = {}
Icons.RectCache = {}
Icons.TemplateCache = {}
Icons.ImageCache = {}
Icons.Live = {} -- every icon on screen, so theme changes can recolour it

for ch, hex in pairs(PaletteData) do
	Icons.Palette[ch] = Util.FromHex(hex)
end

-- A glyph is drawn in white only (arrows, check, menu...). Glyphs take a tint even in
-- colour mode, otherwise they would vanish on a light theme.
local function isGlyph(data)
	return string.find(data, "[^%.W]") == nil
end

-- Built-in sprites ship as "@" plus four hex digits per rectangle (x, y, w-1, h-1).
-- The build works out the fewest rectangles, so drawing one needs no pixel work here.
local function decodeRects(packed)
	local rects = {}
	for i = 2, #packed - 3, 4 do
		rects[#rects + 1] = {
			tonumber(string.sub(packed, i, i), 16) + 1,
			tonumber(string.sub(packed, i + 1, i + 1), 16) + 1,
			tonumber(string.sub(packed, i + 2, i + 2), 16) + 1,
			tonumber(string.sub(packed, i + 3, i + 3), 16) + 1,
			1,
		}
	end
	return rects
end

for name, data in pairs(SpriteData) do
	if string.sub(data, 1, 1) == "@" then
		Icons.Sprites[name] = { W = 16, H = 16, Packed = data, Glyph = true }
	else
		Icons.Sprites[name] = { W = 16, H = 16, Data = data, Glyph = isGlyph(data) }
	end
end

-- Pixel string for a sprite (only the image renderer and colour styles need it).
function Icons.Data(sp)
	if not sp.Data then
		local W = sp.W
		local cells = {}
		for i = 1, W * sp.H do cells[i] = "." end
		local rects = decodeRects(sp.Packed)
		for r = 1, #rects do
			local q = rects[r]
			for y = q[2], q[2] + q[4] - 1 do
				for x = q[1], q[1] + q[3] - 1 do
					cells[(y - 1) * W + x] = "W"
				end
			end
		end
		sp.Data = table.concat(cells)
	end
	return sp.Data
end

Icons.Aliases = {
	-- combat
	combat = "swords", fight = "swords", pvp = "swords", battle = "swords", duel = "swords", war = "swords",
	attack = "sword", weapon = "sword", weapons = "sword", melee = "sword", blade = "sword", katana = "sword",
	knife = "dagger", stab = "dagger", assassin = "dagger",
	kill = "skull", killaura = "skull", aura = "skull", death = "skull", dead = "skull", die = "skull", deaths = "skull",
	aim = "crosshair", aimbot = "crosshair", silentaim = "crosshair", triggerbot = "crosshair", aimlock = "crosshair",
	hitbox = "target", hitboxes = "target", lockon = "target", targeting = "target",
	esp = "eye", visual = "eye", visuals = "eye", wallhack = "eye", chams = "eye", tracers = "eye", render = "eye",
	view = "eye", spectate = "eye", see = "eye", hide = "eyeoff", hidden = "eyeoff", invisible = "eyeoff",
	defense = "shield", defence = "shield", armor = "shield", armour = "shield", protect = "shield",
	protection = "shield", block = "shield", parry = "shield", antikick = "shield", antiban = "shield",
	godmode = "halo", god = "halo", invincible = "halo", immortal = "halo", heaven = "halo",
	gun = "gun", guns = "gun", shoot = "gun", shooting = "gun", pistol = "gun", rifle = "gun", ammo = "gun",
	ranged = "bow", archery = "bow", archer = "bow", arrows = "arrow", lance = "spear",
	explode = "boom", explosion = "boom", damage = "boom", dmg = "boom", crit = "boom", nuke = "bomb",
	explosive = "bomb", explosives = "bomb", reaper = "scythe", wizard = "staff", mage = "staff",
	magic = "wand", spell = "wand", spells = "wand", enchant = "wand", enchanting = "wand",
	-- player and movement
	player = "user", me = "user", self = "user", character = "user", avatar = "user",
	profile = "user", account = "user", humanoid = "user",
	players = "users", team = "users", teams = "users", friends = "users", social = "users", party = "users",
	fly = "wings", flight = "wings", flying = "wings", wing = "wings",
	speed = "boots", walkspeed = "boots", sprint = "boots", run = "boots", walk = "boots", movement = "boots", move = "boots",
	jump = "levelup", jumppower = "levelup", infjump = "levelup", highjump = "levelup",
	noclip = "ghost", phase = "ghost", spirit = "ghost",
	float = "feather", glide = "feather", gravity = "feather", light = "feather",
	teleport = "portal", teleports = "portal", tp = "portal", warp = "portal", travel = "portal",
	waypoint = "pin", waypoints = "pin", location = "pin", locations = "pin", place = "pin", places = "pin",
	tracker = "radar", tracking = "radar", nearby = "radar", scan = "radar", scanner = "radar", detect = "radar",
	boost = "rocket", launch = "rocket", fast = "rocket", turbo = "rocket",
	-- stats and status
	health = "heart", hp = "heart", heal = "heart", healing = "heart", life = "heart", lives = "heart", love = "heart",
	energy = "bolt", stamina = "bolt", lightning = "bolt", electric = "bolt", charge = "bolt",
	mana = "potion", elixir = "potion", potions = "potion", buff = "potion", buffs = "potion", effects = "potion",
	poison = "poison", toxic = "poison", debuff = "poison", venom = "poison",
	xp = "levelup", exp = "levelup", level = "levelup", levels = "levelup", upgrade = "levelup",
	upgrades = "levelup", rebirth = "levelup", prestige = "levelup",
	stats = "chart", statistics = "chart", analytics = "chart", graph = "chart", data = "chart",
	fire = "fire", burn = "fire", flame = "fire", hot = "fire",
	time = "clock", clock = "clock", timer = "clock", schedule = "clock",
	cooldown = "hourglass", wait = "hourglass", delay = "hourglass", loading = "hourglass",
	afk = "zzz", antiafk = "zzz", idle = "zzz", sleep = "zzz",
	-- economy and items
	shop = "cart", store = "cart", buy = "cart", sell = "cart", merchant = "cart", market = "cart", purchase = "cart",
	price = "tag", prices = "tag", sale = "tag", deal = "tag", deals = "tag",
	codes = "ticket", redeem = "ticket", promo = "ticket", tickets = "ticket", pass = "ticket",
	money = "moneybag", cash = "cash", currency = "coins", coin = "coin", gold = "coin", bank = "moneybag",
	gems = "gem", diamond = "gem", diamonds = "gem", crystal = "gem", crystals = "gem", rare = "gem",
	rubies = "ruby", emeralds = "emerald",
	loot = "chest", treasure = "chest", rewards = "chest", crate = "chest", crates = "chest", chests = "chest",
	daily = "gift", gift = "gift", gifts = "gift", free = "gift", reward = "gift", present = "gift",
	inventory = "backpack", bag = "backpack", items = "backpack", item = "backpack", storage = "backpack",
	trade = "swap", trading = "swap", exchange = "swap", switch = "swap",
	vip = "crown", premium = "crown", owner = "crown", admin = "crown", king = "crown", royal = "crown", boss = "crown",
	rank = "trophy", ranks = "trophy", leaderboard = "podium", win = "trophy", wins = "trophy", champion = "trophy",
	achievement = "medal", achievements = "medal", badge = "medal", badges = "medal",
	quest = "scroll", quests = "scroll", mission = "scroll", missions = "scroll", task = "scroll", tasks = "scroll",
	lore = "scroll", story = "scroll", contract = "scroll", contracts = "scroll",
	raid = "flag", raids = "flag", capture = "flag", ctf = "flag", checkpoint = "flag", goal = "flag",
	dungeon = "tomb", grave = "tomb", graveyard = "tomb", respawn = "tomb", cemetery = "tomb",
	event = "star", events = "star", favorite = "star", favorites = "star", fav = "star", featured = "star",
	-- gathering and world
	farm = "wheat", farming = "wheat", autofarm = "wheat", harvest = "wheat", crops = "wheat", crop = "wheat",
	mine = "pickaxe", mining = "pickaxe", miner = "pickaxe", ores = "ore", minerals = "ore",
	chop = "axe", lumber = "axe", woodcutting = "axe", wood = "log",
	fishing = "rod", fisher = "rod", dig = "shovel", digging = "shovel",
	craft = "anvil", crafting = "anvil", forge = "anvil", smith = "anvil", smithing = "anvil",
	build = "hammer", building = "hammer", repair = "wrench",
	tools = "wrench", tool = "wrench", utility = "wrench", utilities = "wrench", fix = "wrench",
	world = "globe", earth = "globe", global = "globe", region = "globe",
	maps = "map", minimap = "map", compass = "compass", navigation = "compass", direction = "compass",
	climb = "mountain", mountains = "mountain", stone = "rock", rocks = "rock",
	nature = "tree", trees = "tree", forest = "pine", plants = "flower", garden = "flower", flowers = "flower",
	food = "apple", eat = "apple", hunger = "apple", fruit = "apple", fruits = "apple",
	cook = "meat", cooking = "meat", meal = "meat",
	water = "drop", swim = "drop", ocean = "drop", sea = "drop", liquid = "drop",
	night = "moon", dark = "moon", darkmode = "moon",
	day = "sun", fullbright = "sun", brightness = "sun", lighting = "sun", bright = "sun",
	weather = "cloud", sky = "cloud", rainy = "rain", storm = "rain",
	snow = "snow", winter = "snow", ice = "snow", freeze = "snow", frozen = "snow", cold = "snow",
	-- creatures
	pets = "paw", pet = "paw", animals = "paw", animal = "paw", companion = "paw",
	eggs = "egg", hatch = "egg", hatching = "egg", spawn = "egg",
	monster = "slime", monsters = "slime", mobs = "slime", mob = "slime", enemies = "slime", enemy = "slime",
	npc = "robot", npcs = "robot", bot = "robot", bots = "robot", auto = "robot", automation = "robot", ai = "robot",
	zombies = "zombie", undead = "zombie", aliens = "alien", ufo = "alien",
	dragons = "dragon", spiders = "spider", bats = "bat", vampire = "bat",
	birds = "bird", cats = "cat", dogs = "dog", bugs = "bug", debug = "bug", debugging = "bug",
	snakes = "snake", frogs = "frog", bees = "bee", honey = "bee",
	bones = "bone", skeleton = "skullbones", pirate = "skullbones", pirates = "skullbones",
	-- interface
	home = "home", main = "home", dashboard = "home", hub = "home", general = "home", start = "home", overview = "home",
	settings = "gear", setting = "gear", config = "gear", configuration = "gear", options = "gear",
	preferences = "gear", setup = "gear", manage = "gear", system = "gear",
	theme = "palette", themes = "palette", colors = "palette", colours = "palette", appearance = "palette",
	ui = "palette", customize = "palette", customise = "palette", style = "palette", skins = "palette", skin = "palette",
	save = "save", saves = "save", configs = "save", profiles = "save", presets = "save",
	files = "folder", folders = "folder", directory = "folder",
	credits = "info", about = "info", info = "info", details = "info", changelog = "info",
	help = "question", faq = "question", support = "question",
	notifications = "bell", notification = "bell", alerts = "bell", alert = "bell", notify = "bell",
	chat = "chat", discord = "chat", messages = "chat", message = "chat", community = "chat", say = "chat",
	mail = "mail", inbox = "mail", email = "mail",
	webhook = "link", webhooks = "link", links = "link", url = "link",
	script = "code", scripts = "code", executor = "code", lua = "code", luau = "code", source = "code",
	console = "terminal", commands = "terminal", cmds = "terminal", cmd = "terminal", logs = "terminal", output = "terminal",
	keybinds = "keyboard", keybind = "keyboard", controls = "keyboard", hotkeys = "keyboard", binds = "keyboard",
	clicker = "mouse", autoclicker = "mouse", click = "mouse", clicks = "mouse",
	game = "gamepad", games = "gamepad", gaming = "gamepad", minigames = "gamepad",
	camera = "camera", cam = "camera", fov = "camera", freecam = "camera", zoom = "camera",
	music = "music", audio = "music", sound = "music", sounds = "music", songs = "music", radio = "music",
	images = "image", screenshot = "image", screenshots = "image", gallery = "image", decals = "image",
	security = "lock", locked = "lock", private = "lock", keysystem = "key", license = "key", whitelist = "key",
	unlocked = "unlock", public = "unlock",
	danger = "warning", risky = "warning", caution = "warning", unsafe = "warning", warn = "warning",
	fail = "error", failed = "error", success = "success", done = "success", complete = "success", ok = "success",
	delete = "trash", remove = "trash", clear = "trash", trash = "trash", wipe = "trash",
	edit = "pencil", rename = "pencil", write = "pencil", draw = "brush", paint = "brush",
	find = "search", lookup = "search",
	adjust = "sliders", tune = "sliders", tweaks = "sliders", tweak = "sliders", modifiers = "sliders",
	destroy = "power", unload = "power", shutdown = "power", toggle = "power",
	leave = "exit", quit = "exit", logout = "exit", kick = "exit",
	network = "wifi", ping = "wifi", connection = "wifi", internet = "wifi",
	fps = "chip", cpu = "chip", performance = "chip", optimize = "chip", optimization = "chip", lag = "chip", hardware = "chip",
	random = "dice", luck = "clover", gamble = "dice", gambling = "dice", roll = "dice", rng = "dice", casino = "dice",
	server = "server", servers = "server", serverhop = "server", hop = "server", hosting = "server",
	rejoin = "refresh", reset = "refresh", reload = "refresh", restart = "refresh", refresh = "refresh",
	misc = "dots", miscellaneous = "dots", other = "dots", extra = "dots", extras = "dots", more = "dots",
	library = "book", books = "book", docs = "book", wiki = "book", tutorial = "book", guide = "book", manual = "book",
	calendar = "calendar", date = "calendar", dates = "calendar",
	ideas = "bulb", idea = "bulb", tips = "bulb", tip = "bulb", hint = "bulb", hints = "bulb",
	cursor = "cursor", pointer = "cursor", select = "cursor",
	bookmark = "bookmark", bookmarks = "bookmark", saved = "bookmark",
	share = "link", copy = "copy", paste = "clipboard", clipboard = "clipboard",
	download = "download", downloads = "download", import = "download", upload = "upload", export = "upload",
	list = "list", lists = "list", grid = "grid", layout = "grid", filters = "filter", sort = "filter",
	media = "play", stream = "play",

	-- Icons added with the solid set. Later keys win, so some words above are re-pointed here.
	ruby = "gem", rubies = "gem", emerald = "gem", emeralds = "gem", sapphire = "gem", jewel = "gem", jewels = "gem",
	sniper = "rifle", snipers = "rifle", rifles = "rifle", ammo = "bullet", bullets = "bullet", projectile = "bullet",
	grenades = "grenade", ninja = "shuriken", throwing = "shuriken", trident = "trident", punch = "fist",
	punches = "fist", brawl = "fist", boxing = "fist", strength = "fist", strong = "fist",
	regen = "heartplus", regeneration = "heartplus", heal = "heartplus", healing = "heartplus", medkit = "heartplus",
	temperature = "thermometer", heat = "thermometer", temp = "thermometer",
	speedrun = "stopwatch", stopwatch = "stopwatch", timer = "stopwatch", race = "stopwatch",
	alarm = "alarm", reminder = "alarm", reminders = "alarm", wake = "alarm",
	wallet = "wallet", balance = "wallet", store = "store", stores = "store", stand = "store",
	box = "box", boxes = "box", package = "box", packages = "box", delivery = "box", crate = "box", crates = "box",
	safe = "safe", vault = "safe", savings = "piggybank", piggy = "piggybank", bag = "shoppingbag",
	discount = "percent", percent = "percent", chance = "percent", odds = "percent",
	card = "card", credit = "card", payment = "card", pay = "card",
	-- sports and games
	ball = "ball", balls = "ball", sport = "ball", sports = "ball", orb = "ball", orbs = "ball",
	soccer = "soccer", futbol = "soccer",
	basketball = "basketball", hoops = "basketball", dunk = "basketball",
	baseball = "baseball", tennis = "tennis", volleyball = "volleyball", bowling = "bowling",
	golf = "golf", pool = "eightball", billiards = "eightball", beach = "beachball",
	racket = "racket", badminton = "racket", whistle = "whistle", referee = "whistle",
	cards = "cards", poker = "cards", blackjack = "cards", deck = "cards",
	chess = "chess", strategy = "chess", puzzle = "puzzle", puzzles = "puzzle", quiz = "puzzle",
	arcade = "joystick", joystick = "joystick", skate = "skateboard", skateboard = "skateboard",
	obby = "cone", parkour = "cone", obstacle = "cone", obstacles = "cone",
	-- world
	thunder = "storm", lightningstorm = "storm", wind = "wind", air = "wind", breeze = "wind",
	desert = "cactus", tropical = "palm", island = "palm", islands = "palm",
	surf = "wave", ocean = "wave", sea = "wave", waves = "wave", tide = "wave",
	space = "planet", galaxy = "planet", universe = "planet", planets = "planet", orbit = "planet",
	seed = "sprout", seeds = "sprout", grow = "sprout", growing = "sprout", plant = "sprout", sapling = "sprout",
	-- food
	cake = "cake", birthday = "cake", pizza = "pizza", burger = "burger", burgers = "burger",
	dessert = "icecream", icecream = "icecream", cookie = "cookie", cookies = "cookie",
	candy = "candy", sweets = "candy", sugar = "candy", coffee = "coffee", drink = "coffee",
	drinks = "coffee", cafe = "coffee", donut = "donut", donuts = "donut", cheese = "cheese",
	-- tools
	saw = "saw", sawing = "saw", screwdriver = "screwdriver", toolbox = "toolbox", kit = "toolbox",
	lantern = "lantern", lamp = "lantern", flashlight = "flashlight", torchlight = "flashlight",
	hoe = "hoe", till = "hoe", tilling = "hoe", watering = "wateringcan", sprinkler = "wateringcan",
	-- creatures
	rabbit = "rabbit", rabbits = "rabbit", bunny = "rabbit", bunnies = "rabbit", pig = "pig", pigs = "pig",
	cow = "cow", cows = "cow", cattle = "cow", chicken = "chicken", chickens = "chicken", hen = "chicken",
	owl = "owl", owls = "owl", butterfly = "butterfly", butterflies = "butterfly",
	turtle = "turtle", turtles = "turtle", crab = "crab", crabs = "crab", octopus = "octopus",
	kraken = "octopus", shark = "shark", sharks = "shark", dino = "dino", dinosaur = "dino",
	dinosaurs = "dino", trex = "dino",
	-- movement
	speed = "speedometer", velocity = "speedometer", run = "run", running = "run", sprint = "run",
	bounce = "spring", trampoline = "spring", footprints = "footprints", steps = "footprints", trail = "footprints",
	anchor = "anchor", dock = "anchor", harbor = "anchor", anchored = "anchor",
	parachute = "parachute", skydive = "parachute", fall = "parachute", nofall = "parachute",
	-- travel and places
	car = "car", cars = "car", vehicle = "car", vehicles = "car", drive = "car", driving = "car",
	bike = "bicycle", bicycle = "bicycle", cycling = "bicycle", plane = "plane", planes = "plane",
	airplane = "plane", airport = "plane", jet = "plane", boat = "boat", boats = "boat", ship = "boat",
	ships = "boat", sail = "boat", sailing = "boat", train = "train", trains = "train", rail = "train",
	truck = "truck", trucks = "truck", helicopter = "helicopter", heli = "helicopter",
	castle = "castle", castles = "castle", kingdom = "castle", fortress = "castle", base = "castle",
	tent = "tent", camp = "tent", camping = "tent", door = "door", doors = "door", enter = "door",
	bank = "bank", banks = "bank", factory = "factory", factories = "factory", industry = "factory",
	production = "factory", tycoon = "factory", tower = "tower", towers = "tower", lighthouse = "tower",
	-- people
	invite = "useradd", addfriend = "useradd", recruit = "useradd", unfriend = "userremove", kickplayer = "userremove",
	mutenotifications = "belloff", silent = "belloff", dnd = "belloff",
	like = "like", likes = "like", upvote = "like", thumbsup = "like", dislike = "dislike", downvote = "dislike",
	smile = "smile", happy = "smile", emote = "smile", emotes = "smile", emoji = "smile", mood = "smile",
	sad = "sad", unhappy = "sad",
	-- interface
	database = "database", db = "database", datastore = "database", layers = "layers", layer = "layers",
	monitor = "monitor", screen = "monitor", display = "monitor", pc = "monitor", desktop = "monitor",
	phone = "phone", mobile = "phone", device = "phone", headphones = "headphones", headset = "headphones",
	mic = "mic", microphone = "mic", voice = "mic", voicechat = "mic",
	video = "video", videos = "video", record = "video", recording = "video", replay = "video",
	send = "send", sent = "send", inbox = "inbox", hashtag = "hashtag", tags = "hashtag", trending = "hashtag",
	window = "window", windows = "window", app = "window", apps = "window",
	verified = "shieldcheck", antiban = "shieldcheck", anticheat = "shieldcheck", bypass = "shieldcheck",
	undo = "undo", redo = "redo", external = "external", open = "external", next = "next", skip = "next",
	previous = "previous", back = "previous", fullscreen = "expand", expand = "expand", shrink = "shrink",
	collapse = "shrink", sort = "sort", login = "login", join = "login", signin = "login",
	sparkle = "sparkles", shiny = "sparkles", glow = "sparkles", particles = "sparkles", glitter = "sparkles", twinkle = "sparkles",
	lucky = "clover", fourleaf = "clover", shamrock = "clover", fortune = "clover",
	interact = "hand", grab = "hand", tap = "hand", press = "hand", touch = "hand", poke = "hand",
	banned = "ban", unban = "ban", forbidden = "ban", prohibited = "ban", denied = "ban", blacklist = "ban",
	gym = "dumbbell", muscle = "dumbbell", lift = "dumbbell", workout = "dumbbell", weights = "dumbbell", fitness = "dumbbell",
	ranking = "podium", rankings = "podium", winners = "podium", placement = "podium", standings = "podium",
	infinite = "infinity", unlimited = "infinity", endless = "infinity", inf = "infinity", forever = "infinity",
	tshirt = "shirt", clothing = "shirt", clothes = "shirt", outfit = "shirt", cosmetic = "shirt", apparel = "shirt",
	halloween = "pumpkin", jackolantern = "pumpkin", spooky = "pumpkin", autumn = "pumpkin",
	knight = "helmet", headgear = "helmet", spartan = "helmet", warrior = "helmet", helm = "helmet",
}

function Icons.Exists(name)
	return Icons.Sprites[name] ~= nil
end

local function lookup(word)
	if Icons.Sprites[word] then return word end
	local a = Icons.Aliases[word]
	if a and Icons.Sprites[a] then return a end
	return nil
end

-- Turns a sprite name, alias or free text ("Auto Farm") into a sprite name.
function Icons.Resolve(text)
	if type(text) ~= "string" or text == "" then return nil end
	local key = string.lower(text)
	local hit = lookup(key)
	if hit then return hit end
	local squashed = string.gsub(key, "[%s%-_]", "")
	hit = lookup(squashed)
	if hit then return hit end
	local words = {}
	for w in string.gmatch(key, "%a+") do
		words[#words + 1] = w
	end
	for i = #words, 1, -1 do
		local w = words[i]
		hit = lookup(w)
		if not hit and #w > 3 and string.sub(w, -1) == "s" then
			hit = lookup(string.sub(w, 1, -2))
		end
		if hit then return hit end
	end
	return nil
end

function Icons.IsAsset(name)
	if type(name) == "number" then return true end
	if type(name) ~= "string" then return false end
	return string.find(name, "rbxassetid://", 1, true) ~= nil or string.find(name, "rbxasset://", 1, true) ~= nil
		or string.find(name, "http", 1, true) == 1 or string.match(name, "^%d+$") ~= nil
end

local function outlineRows(rows)
	local w = 0
	for i = 1, #rows do
		if #rows[i] > w then w = #rows[i] end
	end
	w = w + 2
	local grid = {}
	grid[1] = string.rep(".", w)
	for i = 1, #rows do
		grid[#grid + 1] = "." .. rows[i] .. string.rep(".", w - 1 - #rows[i] - 1) .. "."
	end
	grid[#grid + 1] = string.rep(".", w)
	local out = {}
	for y = 1, #grid do
		local line = {}
		for x = 1, w do
			local ch = string.sub(grid[y], x, x)
			if ch == "." then
				local function filled(xx, yy)
					if yy < 1 or yy > #grid or xx < 1 or xx > w then return false end
					local c = string.sub(grid[yy], xx, xx)
					return c ~= "." and c ~= "K"
				end
				if filled(x + 1, y) or filled(x - 1, y) or filled(x, y + 1) or filled(x, y - 1) then
					ch = "K"
				end
			end
			line[x] = ch
		end
		out[y] = table.concat(line)
	end
	return out
end

-- Adds a sprite at runtime. `art` is rows of palette characters ("." is empty),
-- one row per line; start with an "outline" line to get a drawn outline.
function Icons.Register(name, art)
	local rows = {}
	for line in string.gmatch(art, "[^\r\n]+") do
		line = string.gsub(line, "%s", "")
		if line ~= "" then
			rows[#rows + 1] = string.gsub(line, "_", ".")
		end
	end
	if rows[1] == "outline" then
		table.remove(rows, 1)
		rows = outlineRows(rows)
	end
	local w = 0
	for i = 1, #rows do
		if #rows[i] > w then w = #rows[i] end
	end
	for i = 1, #rows do
		rows[i] = rows[i] .. string.rep(".", w - #rows[i])
	end
	name = string.lower(name)
	local data = table.concat(rows)
	Icons.Sprites[name] = { W = w, H = #rows, Data = data, Glyph = isGlyph(data) }
	for k in pairs(Icons.RectCache) do
		if string.find(k, name .. "\0", 1, true) == 1 then
			Icons.RectCache[k] = nil
			Icons.TemplateCache[k] = nil
		end
	end
end

function Icons.Alias(word, name)
	Icons.Aliases[string.lower(word)] = name
end

function Icons.SetPaletteColor(ch, color)
	Icons.Palette[ch] = typeof(color) == "Color3" and color or Util.FromHex(color)
	Icons.RectCache = {}
	Icons.TemplateCache = {}
	Icons.ImageCache = {}
	for icon in pairs(Icons.Live) do
		icon:SetIcon(icon.Name)
	end
end

function Icons.List()
	local names = {}
	for name in pairs(Icons.Sprites) do
		names[#names + 1] = name
	end
	table.sort(names)
	return names
end

-- Mono keeps the sprite's light and shade as opacity, so one tint colours it.
local function pixelKey(col, style, maxL)
	if style == "Color" then
		return col
	elseif style == "Silhouette" then
		return 1
	end
	local a = 0.2 + 0.8 * (Util.Luminance(col) / maxL)
	return math.floor(a * 20 + 0.5) / 20
end

-- Covers every `must` cell with rectangles that stay inside `allowed`, growing each
-- rectangle right-then-down and down-then-right and keeping whichever covers more.
local function coverRects(W, H, must, allowed, rects, key)
	local covered = {}
	for y = 1, H do
		for x = 1, W do
			local i = (y - 1) * W + x
			if must[i] and not covered[i] then
				local bestGain, bx2, by2 = -1, x, y
				for pass = 1, 2 do
					local x2, y2 = x, y
					local grow = true
					if pass == 1 then
						while x2 < W and allowed[(y - 1) * W + x2 + 1] do x2 = x2 + 1 end
						while grow and y2 < H do
							for xx = x, x2 do
								if not allowed[y2 * W + xx] then
									grow = false
									break
								end
							end
							if grow then y2 = y2 + 1 end
						end
					else
						while y2 < H and allowed[y2 * W + x] do y2 = y2 + 1 end
						while grow and x2 < W do
							for yy = y, y2 do
								if not allowed[(yy - 1) * W + x2 + 1] then
									grow = false
									break
								end
							end
							if grow then x2 = x2 + 1 end
						end
					end
					local gain = 0
					for yy = y, y2 do
						for xx = x, x2 do
							local j = (yy - 1) * W + xx
							if must[j] and not covered[j] then gain = gain + 1 end
						end
					end
					if gain > bestGain then
						bestGain, bx2, by2 = gain, x2, y2
					end
				end
				for yy = y, by2 do
					for xx = x, bx2 do
						covered[(yy - 1) * W + xx] = true
					end
				end
				rects[#rects + 1] = { x, y, bx2 - x + 1, by2 - y + 1, key }
			end
		end
	end
end

-- Opaque sprites are painted colour by colour, most common first. A rectangle may
-- run over pixels of colours painted later, since those get painted over it.
-- About a third fewer frames than merging each colour on its own.
local function painterRects(W, H, data, palette)
	local counts, chars = {}, {}
	for i = 1, W * H do
		local ch = string.sub(data, i, i)
		if palette[ch] then
			if not counts[ch] then
				counts[ch] = 0
				chars[#chars + 1] = ch
			end
			counts[ch] = counts[ch] + 1
		end
	end
	local byCount = {}
	local outlineFirst = {}
	for i = 1, #chars do
		byCount[i] = chars[i]
		outlineFirst[i] = chars[i]
	end
	table.sort(byCount, function(a, b)
		if counts[a] ~= counts[b] then return counts[a] > counts[b] end
		return a < b
	end)
	table.sort(outlineFirst, function(a, b)
		if (a == "K") ~= (b == "K") then return a == "K" end
		if counts[a] ~= counts[b] then return counts[a] > counts[b] end
		return a < b
	end)
	local best
	local orders = { byCount, outlineFirst }
	for o = 1, 2 do
		local order = orders[o]
		local rects = {}
		for oi = 1, #order do
			local ch = order[oi]
			local later = {}
			for j = oi + 1, #order do
				later[order[j]] = true
			end
			local must, allowed = {}, {}
			for i = 1, W * H do
				local c = string.sub(data, i, i)
				if c == ch then
					must[i] = true
					allowed[i] = true
				elseif later[c] then
					allowed[i] = true
				end
			end
			coverRects(W, H, must, allowed, rects, palette[ch])
		end
		if not best or #rects < #best then best = rects end
	end
	return best
end

-- Rectangles for a sprite: one Frame per merged block instead of one per pixel.
function Icons.Rects(name, style)
	local cacheKey = name .. "\0" .. style
	local cached = Icons.RectCache[cacheKey]
	if cached then return cached end
	local sp = Icons.Sprites[name]
	if not sp then return nil end
	if sp.Packed then
		local rects = decodeRects(sp.Packed)
		if style == "Color" then
			for i = 1, #rects do rects[i][5] = Icons.Palette.W end
		end
		local result = { W = sp.W, H = sp.H, Rects = rects }
		Icons.RectCache[cacheKey] = result
		return result
	end
	local W, H, data = sp.W, sp.H, Icons.Data(sp)
	local palette = Icons.Palette
	if style == "Color" then
		local painted = { W = W, H = H, Rects = painterRects(W, H, data, palette) }
		Icons.RectCache[cacheKey] = painted
		return painted
	end
	local maxL = 0
	for i = 1, W * H do
		local col = palette[string.sub(data, i, i)]
		if col then
			local l = Util.Luminance(col)
			if l > maxL then maxL = l end
		end
	end
	if maxL <= 0 then maxL = 1 end
	-- Semi-transparent levels must not overlap, so each level is covered on its own.
	local groups, order = {}, {}
	for i = 1, W * H do
		local col = palette[string.sub(data, i, i)]
		if col then
			local k = pixelKey(col, style, maxL)
			local g = groups[k]
			if not g then
				g = {}
				groups[k] = g
				order[#order + 1] = k
			end
			g[i] = true
		end
	end
	local rects = {}
	for i = 1, #order do
		local g = groups[order[i]]
		coverRects(W, H, g, g, rects, order[i])
	end
	local result = { W = W, H = H, Rects = rects }
	Icons.RectCache[cacheKey] = result
	return result
end

function Icons.Template(name, style)
	local cacheKey = name .. "\0" .. style
	local tpl = Icons.TemplateCache[cacheKey]
	if tpl then return tpl end
	local r = Icons.Rects(name, style)
	if not r then return nil end
	tpl = Instance.new("Frame")
	tpl.Name = "Sprite"
	tpl.BackgroundTransparency = 1
	tpl.BorderSizePixel = 0
	tpl.Size = UDim2.fromScale(1, 1)
	local white = Color3.new(1, 1, 1)
	for i = 1, #r.Rects do
		local q = r.Rects[i]
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.Position = UDim2.fromScale((q[1] - 1) / r.W, (q[2] - 1) / r.H)
		f.Size = UDim2.fromScale(q[3] / r.W, q[4] / r.H)
		if style == "Color" then
			f.BackgroundColor3 = q[5]
			f.BackgroundTransparency = 0
		elseif style == "Silhouette" then
			f.BackgroundColor3 = white
			f.BackgroundTransparency = 0
		else
			f.BackgroundColor3 = white
			f.BackgroundTransparency = 1 - q[5]
		end
		f.Parent = tpl
	end
	Icons.TemplateCache[cacheKey] = tpl
	return tpl
end

-- Optional renderer: one EditableImage per sprite. Only used when Library.IconRenderer == "Image".
function Icons.ImageContent(name, style)
	local cacheKey = name .. "\0" .. style
	local hit = Icons.ImageCache[cacheKey]
	if hit ~= nil then return hit or nil end
	local ok, content = pcall(function()
		local sp = Icons.Sprites[name]
		local W, H = sp.W, sp.H
		local maxL = 0
		for i = 1, W * H do
			local col = Icons.Palette[string.sub(Icons.Data(sp), i, i)]
			if col and Util.Luminance(col) > maxL then maxL = Util.Luminance(col) end
		end
		if maxL <= 0 then maxL = 1 end
		local img = GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(W, H) })
		local buf = buffer.create(W * H * 4)
		for i = 1, W * H do
			local col = Icons.Palette[string.sub(Icons.Data(sp), i, i)]
			local o = (i - 1) * 4
			if col then
				local a = 1
				if style == "Color" then
					buffer.writeu8(buf, o, math.floor(col.R * 255 + 0.5))
					buffer.writeu8(buf, o + 1, math.floor(col.G * 255 + 0.5))
					buffer.writeu8(buf, o + 2, math.floor(col.B * 255 + 0.5))
				else
					buffer.writeu8(buf, o, 255)
					buffer.writeu8(buf, o + 1, 255)
					buffer.writeu8(buf, o + 2, 255)
					if style ~= "Silhouette" then a = pixelKey(col, style, maxL) end
				end
				buffer.writeu8(buf, o + 3, math.floor(a * 255 + 0.5))
			end
		end
		img:WritePixelsBuffer(Vector2.zero, Vector2.new(W, H), buf)
		return Content.fromObject(img)
	end)
	if not ok then
		Icons.ImageCache[cacheKey] = false
		if Library.IconRenderer == "Image" then
			warn("[Tessera] EditableImage is not available here, drawing icons with frames: " .. tostring(content))
			Library.IconRenderer = "Frames"
		end
		return nil
	end
	Icons.ImageCache[cacheKey] = content
	return content
end

local IconObject = {}
IconObject.__index = IconObject

-- opts: Parent, Icon, Size (px, best as a multiple of the sprite size), Style ("Mono", "Color",
-- "Silhouette"), Color (Color3) or ColorKey (theme key), Position, AnchorPoint, ZIndex
function Icons.new(opts)
	local self = setmetatable({}, IconObject)
	local size = opts.Size or 16
	self.Style = opts.Style or "Mono"
	self.Color = opts.Color
	self.ColorKey = opts.ColorKey or (opts.Color == nil and "TextSecondary" or nil)
	self.Frame = Util.Create("Frame", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size),
		Position = opts.Position or UDim2.new(),
		AnchorPoint = opts.AnchorPoint or Vector2.new(),
		ZIndex = opts.ZIndex or 1,
		LayoutOrder = opts.LayoutOrder or 0,
		Parent = opts.Parent,
	})
	Icons.Live[self] = true
	self:SetIcon(opts.Icon)
	return self
end

function IconObject:SetIcon(name)
	if self.Sprite then
		self.Sprite:Destroy()
		self.Sprite = nil
	end
	self.Name = name
	self.Resolved = nil
	self.DrawStyle = nil
	if name == nil or name == false or name == "" then
		self.Frame.Visible = false
		return
	end
	self.Frame.Visible = not self.Hidden
	if Icons.IsAsset(name) then
		local image = name
		if type(image) == "number" or string.match(image, "^%d+$") then
			image = "rbxassetid://" .. tostring(image)
		end
		self.Sprite = Util.Create("ImageLabel", {
			Name = "Sprite",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = self.Frame.ZIndex,
			Parent = self.Frame,
		})
		self.IsImage = true
		self:Recolor()
		return
	end
	self.IsImage = false
	local resolved = Icons.Resolve(name)
	self.Resolved = resolved
	if not resolved then
		self.Frame.Visible = false
		return
	end
	local style = self.Style
	if style == "Color" and Icons.Sprites[resolved].Glyph then
		style = "Mono"
	end
	self.DrawStyle = style
	if Library.IconRenderer == "Image" then
		local content = Icons.ImageContent(resolved, style)
		if content then
			local label = Instance.new("ImageLabel")
			label.Name = "Sprite"
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.ResampleMode = Enum.ResamplerMode.Pixelated
			label.ZIndex = self.Frame.ZIndex
			label.ImageContent = content
			label.Parent = self.Frame
			self.Sprite = label
			self.IsImage = true
			self:Recolor()
			return
		end
	end
	local tpl = Icons.Template(resolved, style)
	if tpl then
		self.Sprite = tpl:Clone()
		local z = self.Frame.ZIndex
		if z ~= 1 then
			self.Sprite.ZIndex = z
			local kids = self.Sprite:GetChildren()
			for i = 1, #kids do
				kids[i].ZIndex = z
			end
		end
		self.Sprite.Parent = self.Frame
	end
	self:Recolor()
end

function IconObject:CurrentColor()
	if self.Color then return self.Color end
	if self.ColorKey then return Theme.Current[self.ColorKey] end
	return Color3.new(1, 1, 1)
end

function IconObject:Recolor()
	if not self.Sprite then return end
	local draw = self.DrawStyle or self.Style
	local tint
	if draw == "Color" then
		tint = Color3.new(1, 1, 1)
	elseif self.Style == "Color" and not self.Color then
		tint = Theme.Current.Text -- a glyph asked for in colour mode
	else
		tint = self:CurrentColor()
	end
	if self.IsImage then
		self.Sprite.ImageColor3 = tint
		return
	end
	if draw == "Color" then return end
	local kids = self.Sprite:GetChildren()
	for i = 1, #kids do
		kids[i].BackgroundColor3 = tint
	end
end

function IconObject:SetColor(color)
	self.Color = color
	self.ColorKey = nil
	self:Recolor()
end

function IconObject:SetColorKey(key)
	self.ColorKey = key
	self.Color = nil
	self:Recolor()
end

function IconObject:SetStyle(style)
	if style == self.Style then return end
	self.Style = style
	self:SetIcon(self.Name)
end

function IconObject:SetSize(px)
	self.Frame.Size = UDim2.fromOffset(px, px)
end

-- Hides or shows the icon; SetIcon and palette changes keep this choice.
function IconObject:SetVisible(visible)
	self.Hidden = not visible
	self.Frame.Visible = visible and self.Sprite ~= nil
end

function IconObject:Destroy()
	Icons.Live[self] = nil
	self.Frame:Destroy()
end

Library.Icons = Icons
Library.Theme = Theme
Library.Util = Util
Library.Motion = Motion
Library.Fonts = Fonts

-- window.lua
------------------------------------------------------------------------
-- Screen root, popups
------------------------------------------------------------------------

Library.MinColumnWidth = 220
Library.SelectedIconStyle = "Mono"

-- Tween properties to theme colours and keep them bound for later theme changes.
function Theme.Tween(inst, props, duration)
	local map = Theme.Registry[inst]
	if not map then
		map = {}
		Theme.Registry[inst] = map
	end
	local target = {}
	for prop, key in pairs(props) do
		map[prop] = key
		target[prop] = Theme.Current[key]
	end
	return Motion.Tween(inst, target, duration)
end

local function ProtectGui(gui)
	local hidden
	pcall(function()
		if gethui then hidden = gethui() end
	end)
	if typeof(hidden) == "Instance" then
		gui.Parent = hidden
		return
	end
	pcall(function()
		if syn and syn.protect_gui then syn.protect_gui(gui) end
	end)
	local ok = pcall(function()
		gui.Parent = GetService("CoreGui")
	end)
	if ok and gui.Parent then return end
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

function Library:_Root()
	if self.Gui and self.Gui.Parent then return self.Gui end
	local gui = Util.Create("ScreenGui", {
		Name = self.GuiName or ("T" .. string.sub(HttpService:GenerateGUID(false), 1, 8)),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 10000,
	})
	ProtectGui(gui)
	self.Gui = gui
	self.Overlay = Util.Create("Frame", {
		Name = "Overlay", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = gui,
	})
	self.OverlayScale = Util.Create("UIScale", { Scale = self.Scale, Parent = self.Overlay })

	Util.Connect(UserInputService.InputBegan, function(input, processed)
		if Util.IsPress(input) and #self.Popups > 0 then
			local pos = Util.Pointer(input)
			for i = #self.Popups, 1, -1 do
				local p = self.Popups[i]
				if p and not Util.Inside(p.Frame, pos) and not (p.Anchor and Util.Inside(p.Anchor, pos)) then
					p:Close()
				end
			end
		end
		if self._OnInput then
			self:_OnInput(input, processed)
		end
	end)
	Util.Connect(UserInputService.InputEnded, function(input, processed)
		if self._OnInputEnded then
			self:_OnInputEnded(input, processed)
		end
	end)
	return gui
end

function Library:ClosePopups(except)
	for i = #self.Popups, 1, -1 do
		local p = self.Popups[i]
		if p and p ~= except then
			p:Close()
		end
	end
end

-- A floating panel next to `anchor`. Call popup:Place(height) then popup:Show().
function Library:_Popup(anchor, width, align)
	self:_Root()
	self:ClosePopups()
	local canvas = self.UseCanvasGroup
	local frame = Util.Create(canvas and "CanvasGroup" or "Frame", {
		Name = "Popup", BackgroundTransparency = 1, Size = UDim2.fromOffset(width, 10), ZIndex = 1, Parent = self.Overlay,
	})
	local body = Util.Create("Frame", {
		Name = "Body", Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2),
		Theme = { BackgroundColor3 = "Surface" }, Parent = frame,
	})
	Util.Corner(body, 8)
	Util.Stroke(body, "BorderStrong")
	local popup = { Frame = frame, Body = body, Anchor = anchor, Open = true, Up = false }
	local lib = self

	function popup:Place(height)
		local scale = lib.Scale
		local a = Util.ToLocal(lib.Overlay, anchor.AbsolutePosition) / scale
		local s = anchor.AbsoluteSize / scale
		local vp = lib.Overlay.AbsoluteSize / scale
		local x = a.X
		if align == "Right" then
			x = a.X + s.X - width
		end
		x = Util.Clamp(x, 8, math.max(8, vp.X - width - 8))
		local y = a.Y + s.Y + 6
		self.Up = false
		if y + height > vp.Y - 8 and a.Y - 6 - height > 8 then
			y = a.Y - 6 - height
			self.Up = true
		end
		frame.Size = UDim2.fromOffset(width, height + 2)
		frame.Position = UDim2.fromOffset(x, y)
	end

	function popup:Show()
		local target = frame.Position
		local d = Motion.Offset(6)
		frame.Position = target + UDim2.fromOffset(0, self.Up and d or -d)
		if canvas then
			frame.GroupTransparency = 1
			Motion.Tween(frame, { GroupTransparency = 0 }, Motion.Base)
		end
		Motion.Tween(frame, { Position = target }, Motion.Base)
	end

	function popup:Close()
		if not self.Open then return end
		self.Open = false
		for i = #lib.Popups, 1, -1 do
			if lib.Popups[i] == self then
				table.remove(lib.Popups, i)
			end
		end
		if self.OnClose then
			Util.Fire(self.OnClose)
		end
		if canvas then
			Motion.Tween(frame, { GroupTransparency = 1 }, Motion.Fast)
		end
		Motion.Tween(frame, { Position = frame.Position + UDim2.fromOffset(0, self.Up and 4 or -4) }, Motion.Fast)
		task.delay(Motion.Fast + 0.02, function()
			frame:Destroy()
			Theme.Prune()
		end)
	end

	self.Popups[#self.Popups + 1] = popup
	return popup
end

function Library:SetScale(scale)
	self.Scale = Util.Clamp(scale, 0.4, 2)
	if self.OverlayScale then self.OverlayScale.Scale = self.Scale end
	if self.ToastScale then self.ToastScale.Scale = self.Scale end
	for i = 1, #self.Windows do
		local w = self.Windows[i]
		if w.ScaleTween then w.ScaleTween:Cancel() end
		if w.UIScale then w.UIScale.Scale = self.Scale end
	end
end

------------------------------------------------------------------------
-- Classes
------------------------------------------------------------------------

local WindowClass = {}
WindowClass.__index = WindowClass

local Container = {}
Container.__index = Container

local SectionClass = setmetatable({}, { __index = Container })
SectionClass.__index = SectionClass

local TabClass = {}
TabClass.__index = function(t, k)
	local v = rawget(TabClass, k)
	if v ~= nil then return v end
	-- Elements added straight to a tab go into its default section.
	if type(Container[k]) == "function" and string.sub(k, 1, 1) ~= "_" then
		return function(self, ...)
			local section = self:_DefaultSection()
			return section[k](section, ...)
		end
	end
	return nil
end

Library.Classes = { Window = WindowClass, Tab = TabClass, Section = SectionClass, Container = Container }

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------

local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

function Library:CreateWindow(opts)
	opts = opts or {}
	-- the same Library table can build a new window after Unload (Studio caches require)
	self.Unloaded = false
	if opts.Theme then Theme.Set(opts.Theme) end
	if opts.Accent then Theme.SetColor("Accent", opts.Accent) end
	if opts.Font then
		local fam = Fonts.Family(opts.Font, nil)
		if fam then
			Fonts.SansName = opts.Font
			Fonts.Build(fam)
		end
	end
	if opts.Roundness then self.Roundness = opts.Roundness end
	-- windows that already exist pick up the new font and corners too
	if opts.Font or opts.Roundness then Theme.Refresh() end
	if opts.ReducedMotion ~= nil then self.ReducedMotion = opts.ReducedMotion end
	if opts.Folder or opts.ConfigFolder then self.Folder = opts.Folder or opts.ConfigFolder end
	-- the player's own theme, font, corners and scale from last time win over the script's defaults
	if opts.RememberInterface ~= nil then self.RememberInterface = opts.RememberInterface end
	if self.RememberInterface ~= false then
		self:LoadSavedThemes()
		self:LoadInterface()
	end
	if opts.IconRenderer then self.IconRenderer = opts.IconRenderer end
	if opts.AutoIcons ~= nil then self.AutoIcons = opts.AutoIcons end
	if opts.UseCanvasGroup ~= nil then self.UseCanvasGroup = opts.UseCanvasGroup end
	local gui = self:_Root()

	local W = setmetatable({}, WindowClass)
	W.Library = self
	W.Title = opts.Title or opts.Name or "Tessera"
	W.Subtitle = opts.Subtitle or opts.SubTitle or ""
	W.Tabs = {}
	W.TabCount = 0
	W.Visible = true
	W.SearchQuery = ""
	W.ToggleKey = opts.ToggleKey or opts.MinimizeKey or opts.Keybind or Enum.KeyCode.RightShift
	W.SidebarWidth = opts.SidebarWidth or opts.TabWidth or 196
	W.MinSize = opts.MinSize or Vector2.new(560, 360)
	W.ConfirmClose = opts.ConfirmClose ~= false
	local size = opts.Size or UDim2.fromOffset(720, 480)
	if typeof(size) == "Vector2" then size = UDim2.fromOffset(size.X, size.Y) end
	W.Size = Vector2.new(size.X.Offset, size.Y.Offset)
	local sw = W.SidebarWidth
	local emblem = opts.Icon
	if emblem == nil or emblem == "auto" or emblem == true then
		emblem = Icons.Resolve(W.Title) or "gem"
	end

	local holder = Util.Create("Frame", {
		Name = "Window", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W.Size.X, W.Size.Y), ZIndex = 10, Parent = gui,
	})
	W.Holder = holder
	W.UIScale = Util.Create("UIScale", { Scale = self.Scale, Parent = holder })
	W.Shadow = Util.Create("ImageLabel", {
		Name = "Shadow", BackgroundTransparency = 1, Image = "rbxassetid://6014261993",
		ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.5, ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450), Size = UDim2.new(1, 56, 1, 56), Position = UDim2.fromOffset(-28, -22),
		ZIndex = 1, Parent = holder,
	})
	local canvas = self.UseCanvasGroup
	local root = Util.Create(canvas and "CanvasGroup" or "Frame", {
		Name = "Root", Size = UDim2.fromScale(1, 1), Theme = { BackgroundColor3 = "Background" }, ZIndex = 2, Parent = holder,
	})
	Util.Corner(root, 10)
	W.Root = root
	W.Canvas = canvas
	local outline = Util.Create("Frame", { Name = "Outline", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = holder })
	Util.Corner(outline, 10)
	Util.Stroke(outline, "Border")

	-- Sidebar ------------------------------------------------------------
	local sidebar = Util.Create("Frame", {
		Name = "Sidebar", Size = UDim2.new(0, sw, 1, 0), Theme = { BackgroundColor3 = "Sidebar" }, Parent = root,
	})
	Util.Corner(sidebar, 10)
	Util.Create("Frame", { Name = "Square", Size = UDim2.new(0, 12, 1, 0), Position = UDim2.new(1, -12, 0, 0), Theme = { BackgroundColor3 = "Sidebar" }, Parent = sidebar })
	Util.Create("Frame", { Name = "Divider", Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), Theme = { BackgroundColor3 = "Border" }, Parent = sidebar })
	W.Sidebar = sidebar

	local brand = Util.Create("Frame", { Name = "Brand", BackgroundTransparency = 1, Size = UDim2.new(1, -24, 0, 36), Position = UDim2.fromOffset(12, 14), Parent = sidebar })
	W.Brand = brand
	local mark = Util.Create("Frame", {
		Name = "Mark", Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
		Theme = { BackgroundColor3 = "Accent" }, Parent = brand,
	})
	Util.Corner(mark, 8)
	W.Emblem = Icons.new({ Parent = mark, Icon = emblem, Size = 16, Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ColorKey = "AccentText" })
	W.TitleLabel = Util.Label({
		Text = W.Title, TextSize = 14, Position = UDim2.fromOffset(42, W.Subtitle ~= "" and 1 or 10),
		Size = UDim2.new(1, -42, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = brand,
	})
	W.SubtitleLabel = Util.Label({
		Text = W.Subtitle, TextSize = 12, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" },
		Position = UDim2.fromOffset(42, 19), Size = UDim2.new(1, -42, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = W.Subtitle ~= "", Parent = brand,
	})

	local search = Util.Create("Frame", { Name = "Search", Size = UDim2.new(1, -24, 0, 32), Position = UDim2.fromOffset(12, 62), Theme = { BackgroundColor3 = "Control" }, Parent = sidebar })
	Util.Corner(search, 6)
	local searchStroke = Util.Stroke(search, "Border")
	Icons.new({ Parent = search, Icon = "search", Size = 16, Position = UDim2.new(0, 9, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ColorKey = "TextMuted" })
	local searchBox = Util.Create("TextBox", {
		Name = "Box", BackgroundTransparency = 1, Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(32, 0),
		Text = "", PlaceholderText = opts.SearchPlaceholder or "Search", ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, TextSize = 13, FontFace = Fonts.Regular,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" }, Parent = search,
	})
	searchBox.Focused:Connect(function() Theme.Tween(searchStroke, { Color = "Accent" }, Motion.Fast) end)
	searchBox.FocusLost:Connect(function() Theme.Tween(searchStroke, { Color = "Border" }, Motion.Fast) end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function() W:Search(searchBox.Text) end)
	W.SearchBox = searchBox

	local showProfile = opts.Profile ~= false and LocalPlayer ~= nil
	local listBottom = showProfile and 66 or 8
	local tabList = Util.Create("ScrollingFrame", {
		Name = "Tabs", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 106), Size = UDim2.new(1, 0, 1, -(106 + listBottom)),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y, Parent = sidebar,
	})
	-- One highlight slides between tabs instead of each tab fading its own background.
	local indicator = Util.Create("Frame", {
		Name = "Indicator", Size = UDim2.new(1, -24, 0, 32), Position = UDim2.fromOffset(12, 0),
		Theme = { BackgroundColor3 = "Control" }, Visible = false, ZIndex = 1, Parent = tabList,
	})
	Util.Corner(indicator, 6)
	local pip = Util.Create("Frame", {
		Name = "Pip", Size = UDim2.fromOffset(3, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Accent" }, ZIndex = 2, Parent = indicator,
	})
	Util.Corner(pip, 2)
	W.Indicator = indicator
	W.IndicatorPip = pip
	local rows = Util.Create("Frame", {
		Name = "Rows", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 3, Parent = tabList,
	})
	Util.Padding(rows, 0, 0, 8, 0)
	Util.List(rows, 2)
	rows:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if W.ActiveTab then W:_MoveIndicator(W.ActiveTab, true) end
	end)
	W.TabScroll = tabList
	W.TabList = rows

	if showProfile then
		Util.Create("Frame", { Name = "Rule", Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 1, -60), Theme = { BackgroundColor3 = "Border" }, Parent = sidebar })
		local profile = Util.Create("Frame", { Name = "Profile", BackgroundTransparency = 1, Size = UDim2.new(1, -24, 0, 36), Position = UDim2.new(0, 12, 1, -48), Parent = sidebar })
		local avatar = Util.Create("ImageLabel", {
			Name = "Avatar", Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
			Theme = { BackgroundColor3 = "Slot" }, Image = "", Parent = profile,
		})
		Util.Corner(avatar, 6)
		task.spawn(function()
			local ok, img = pcall(function()
				return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
			end)
			if ok and img then avatar.Image = img end
		end)
		Util.Label({ Text = LocalPlayer.DisplayName, TextSize = 13, Position = UDim2.fromOffset(42, 1), Size = UDim2.new(1, -42, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile })
		Util.Label({ Text = "@" .. LocalPlayer.Name, TextSize = 12, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" }, Position = UDim2.fromOffset(42, 18), Size = UDim2.new(1, -42, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile })
	end

	-- Content ------------------------------------------------------------
	local content = Util.Create("Frame", { Name = "Content", BackgroundTransparency = 1, Position = UDim2.fromOffset(sw, 0), Size = UDim2.new(1, -sw, 1, 0), Parent = root })
	local header = Util.Create("Frame", { Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), Parent = content })
	W.Header = header
	W.PageTitle = Util.Label({ Text = "", TextSize = 16, Position = UDim2.fromOffset(20, 10), Size = UDim2.new(1, -120, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, Parent = header })
	W.PageDesc = Util.Label({ Text = "", TextSize = 12, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextMuted" }, Position = UDim2.fromOffset(20, 31), Size = UDim2.new(1, -120, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = header })
	local buttons = Util.Create("Frame", { Name = "Buttons", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, Parent = header })
	Util.List(buttons, 4, true, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	W.HeaderButtons = buttons
	W:_HeaderButton("minus", 1, function() W:Minimize() end)
	W:_HeaderButton("close", 2, function() W:Close() end)

	local pages = Util.Create("Frame", { Name = "Pages", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 1, -56), ClipsDescendants = true, Parent = content })
	W.Pages = pages
	W.Cover = Util.Create("Frame", { Name = "Cover", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20, Theme = { BackgroundColor3 = "Background" }, Parent = pages })

	local grip = Util.Create("TextButton", { Name = "Grip", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -18, 1, -18), ZIndex = 30, Parent = root })
	Icons.new({ Parent = grip, Icon = "grip", Size = 16, ColorKey = "TextMuted", ZIndex = 30 })
	W.Resizable = opts.Resizable ~= false
	grip.Visible = W.Resizable

	-- Dragging and resizing ------------------------------------------------
	local function beginDrag(input)
		if not Util.IsPress(input) then return end
		local start = Util.Pointer(input)
		if Util.Inside(buttons, start) then return end
		self:ClosePopups()
		local startCenter = Util.ToLocal(gui, holder.AbsolutePosition + holder.AbsoluteSize / 2)
		Util.Drag(input, function(pos)
			local c = startCenter + (pos - start)
			local vp = gui.AbsoluteSize
			local half = holder.AbsoluteSize / 2
			c = Vector2.new(Util.Clamp(c.X, 80 - half.X, vp.X - 80 + half.X), Util.Clamp(c.Y, half.Y - 20, vp.Y + half.Y - 48))
			holder.Position = UDim2.fromOffset(c.X, c.Y)
		end)
	end
	header.InputBegan:Connect(beginDrag)
	brand.InputBegan:Connect(beginDrag)

	grip.InputBegan:Connect(function(input)
		if not Util.IsPress(input) or not W.Resizable then return end
		local start = Util.Pointer(input)
		local startSize = W.Size
		local startCenter = Util.ToLocal(gui, holder.AbsolutePosition + holder.AbsoluteSize / 2)
		self:ClosePopups()
		Util.Drag(input, function(pos)
			local s = self.Scale
			local d = (pos - start) / s
			local vp = gui.AbsoluteSize / s
			local nw = Util.Clamp(startSize.X + d.X, W.MinSize.X, math.max(W.MinSize.X, vp.X - 16))
			local nh = Util.Clamp(startSize.Y + d.Y, W.MinSize.Y, math.max(W.MinSize.Y, vp.Y - 16))
			local c = startCenter + Vector2.new(nw - startSize.X, nh - startSize.Y) * s / 2
			holder.Position = UDim2.fromOffset(c.X, c.Y)
			W:SetSize(Vector2.new(nw, nh))
		end)
	end)

	-- Fit small screens -----------------------------------------------------
	if opts.AutoScale ~= false then
		local function fit()
			if self.ManualScale then return end
			local vp = viewport()
			-- the camera reports a tiny viewport for a moment while the game starts
			if vp.X < 300 or vp.Y < 200 then return end
			local s = math.min((vp.X - 24) / W.Size.X, (vp.Y - 24) / W.Size.Y, opts.MaxScale or 1)
			self:SetScale(math.max(s, 0.45))
		end
		local camConn
		local function hook()
			if camConn then camConn:Disconnect() end
			local cam = workspace.CurrentCamera
			if cam then
				camConn = Util.Connect(cam:GetPropertyChangedSignal("ViewportSize"), fit)
			end
			fit()
		end
		hook()
		Util.Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), hook)
	end

	self.Windows[#self.Windows + 1] = W
	self.MainWindow = self.MainWindow or W

	if (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) or opts.MobileButton == true then
		if self._MobileButton then
			self:_MobileButton(W, emblem)
		end
	end

	if canvas then
		root.GroupTransparency = 1
		Motion.Tween(root, { GroupTransparency = 0 }, Motion.Slow)
	end
	W.UIScale.Scale = self.Scale * 0.97
	W.ScaleTween = Motion.Tween(W.UIScale, { Scale = self.Scale }, Motion.Slow)
	-- the autoload config goes on once the script has built its elements; values for
	-- elements made later still apply when they appear (Library.PendingFlags)
	if opts.AutoLoad ~= false and opts.AutoLoadConfig ~= false then
		task.defer(function()
			if not self.Unloaded then self:LoadAutoload(true) end
		end)
	end
	return W
end

function WindowClass:_HeaderButton(icon, order, onClick)
	local b = Util.Create("TextButton", {
		Name = icon, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1,
		Theme = { BackgroundColor3 = "Control" }, LayoutOrder = order, Parent = self.HeaderButtons,
	})
	Util.Corner(b, 6)
	local ic = Icons.new({ Parent = b, Icon = icon, Size = 16, Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ColorKey = "TextSecondary" })
	b.MouseEnter:Connect(function()
		Motion.Tween(b, { BackgroundTransparency = 0 }, Motion.Fast)
		ic:SetColorKey("Text")
	end)
	b.MouseLeave:Connect(function()
		Motion.Tween(b, { BackgroundTransparency = 1 }, Motion.Fast)
		ic:SetColorKey("TextSecondary")
	end)
	b.MouseButton1Click:Connect(onClick)
	return b
end

function WindowClass:SetSize(size)
	if typeof(size) == "UDim2" then size = Vector2.new(size.X.Offset, size.Y.Offset) end
	self.Size = size
	self.Holder.Size = UDim2.fromOffset(size.X, size.Y)
	if self.ActiveTab then self.ActiveTab:Reflow() end
end

function WindowClass:SetTitle(title, subtitle)
	self.Title = title or self.Title
	self.TitleLabel.Text = self.Title
	if subtitle ~= nil then
		self.Subtitle = subtitle
		self.SubtitleLabel.Text = subtitle
		self.SubtitleLabel.Visible = subtitle ~= ""
		self.TitleLabel.Position = UDim2.fromOffset(42, subtitle ~= "" and 1 or 10)
	end
end

function WindowClass:SetIcon(icon)
	self.Emblem:SetIcon(icon)
end

function WindowClass:SetVisible(visible)
	if visible == self.Visible then return end
	self.Visible = visible
	local lib = self.Library
	lib:ClosePopups()
	local holder, root = self.Holder, self.Root
	if visible then
		holder.Visible = true
		self.UIScale.Scale = lib.Scale * 0.96
		self.ScaleTween = Motion.Tween(self.UIScale, { Scale = lib.Scale }, Motion.Slow)
		if self.Canvas then
			root.GroupTransparency = 1
			Motion.Tween(root, { GroupTransparency = 0 }, Motion.Slow)
		end
		self.Shadow.ImageTransparency = 1
		Motion.Tween(self.Shadow, { ImageTransparency = 0.5 }, Motion.Slow)
	else
		self.ScaleTween = Motion.Tween(self.UIScale, { Scale = lib.Scale * 0.97 }, Motion.Fast)
		if self.Canvas then
			Motion.Tween(root, { GroupTransparency = 1 }, Motion.Fast)
		end
		Motion.Tween(self.Shadow, { ImageTransparency = 1 }, Motion.Fast)
		task.delay(Motion.Fast + 0.02, function()
			if not self.Visible then holder.Visible = false end
		end)
	end
end

function WindowClass:Toggle()
	self:SetVisible(not self.Visible)
end

function WindowClass:Minimize()
	self:SetVisible(false)
	if not self.HintShown and self.Library.Notify then
		self.HintShown = true
		local key = typeof(self.ToggleKey) == "EnumItem" and self.ToggleKey.Name or tostring(self.ToggleKey)
		local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		self.Library:Notify({
			Title = "Interface hidden",
			Content = touch and "Tap the floating button to bring it back" or ("Press " .. key .. " to bring it back"),
			Icon = "keyboard",
			Duration = 4,
		})
	end
end

function WindowClass:Close()
	local lib = self.Library
	if self.ConfirmClose and self.Dialog then
		self:Dialog({
			Title = "Close " .. self.Title .. "?",
			Content = "This unloads the interface and stops its features. Run the script again to bring it back.",
			Icon = "power",
			Buttons = {
				{ Title = "Cancel" },
				{ Title = "Close", Style = "Danger", Callback = function() lib:Unload() end },
			},
		})
	else
		lib:Unload()
	end
end

-- Slides the sidebar highlight to `tab`. The accent pip stretches while it travels.
function WindowClass:_MoveIndicator(tab, instant)
	local ind = self.Indicator
	if not ind then return end
	local scale = self.Library.Scale
	local y = (tab.Button.AbsolutePosition.Y - self.TabList.AbsolutePosition.Y) / scale
	ind.Visible = true
	local target = UDim2.fromOffset(12, math.floor(y + 0.5))
	if instant or ind.Position == target then
		Motion.Tween(ind, { Position = target }, 0)
		return
	end
	Motion.Tween(ind, { Position = target }, Motion.Slow, Enum.EasingStyle.Quint)
	local pip = self.IndicatorPip
	Motion.Tween(pip, { Size = UDim2.fromOffset(3, Motion.Offset(6) + 14) }, Motion.Fast)
	task.delay(Motion.Fast, function()
		Motion.Tween(pip, { Size = UDim2.fromOffset(3, 14) }, Motion.Base)
	end)
end

function WindowClass:SelectTab(tab)
	if type(tab) == "number" then tab = self.Tabs[tab] end
	if type(tab) == "string" then
		for i = 1, #self.Tabs do
			if self.Tabs[i].Title == tab then tab = self.Tabs[i] break end
		end
	end
	if type(tab) ~= "table" or tab == self.ActiveTab then return end
	local prev = self.ActiveTab
	self.ActiveTab = tab
	self.Library:ClosePopups()
	for i = 1, #self.Tabs do
		self.Tabs[i]:_SetSelected(self.Tabs[i] == tab)
	end
	self:_MoveIndicator(tab, prev == nil)
	self.PageTitle.Text = tab.Title
	self.PageDesc.Text = tab.Description
	self.PageDesc.Visible = tab.Description ~= ""
	self.PageTitle.Position = UDim2.fromOffset(20, tab.Description ~= "" and 10 or 18)
	if prev then prev.Page.Visible = false end
	tab.Page.Visible = true
	tab:Reflow()
	if not tab.Shown then
		tab.Shown = true
		local queue = tab.ShowQueue
		tab.ShowQueue = {}
		-- drawn a few milliseconds per frame, so a tab with hundreds of icons opens without a hitch
		task.spawn(function()
			local i = 1
			while i <= #queue do
				local start = os.clock()
				repeat
					local ok, err = pcall(queue[i])
					if not ok then warn("[Tessera] " .. tostring(err)) end
					i = i + 1
				until i > #queue or os.clock() - start > 0.004
				if i <= #queue then task.wait() end
			end
		end)
	end
	-- a tab filtered by an earlier search must be refreshed, even when the search is now empty
	if (tab.FilterQuery or "") ~= self.SearchQuery then tab:ApplyFilter(self.SearchQuery) end
	if prev then
		tab.Page.Position = UDim2.fromOffset(0, Motion.Offset(8))
		Motion.Tween(tab.Page, { Position = UDim2.new() }, Motion.Slow)
		self.Cover.BackgroundTransparency = 0
		Motion.Tween(self.Cover, { BackgroundTransparency = 1 }, Motion.Base)
	end
end

function WindowClass:AddTabGroup(title)
	self.TabCount = self.TabCount + 1
	local label = Util.Label({
		Name = "Group", Text = title, TextSize = 12, FontFace = Fonts.Medium, Theme = { TextColor3 = "TextMuted" },
		Size = UDim2.new(1, 0, 0, 30), TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = self.TabCount,
		Parent = self.TabList,
	})
	Util.Padding(label, 0, 0, 6, 10)
	return label
end
WindowClass.AddSection = WindowClass.AddTabGroup

function WindowClass:Search(query)
	query = string.lower(query or "")
	self.SearchQuery = query
	for i = 1, #self.Tabs do
		local tab = self.Tabs[i]
		local count = 0
		for j = 1, #tab.SearchItems do
			local item = tab.SearchItems[j]
			item.Match = query == "" or string.find(item.Text, query, 1, true) ~= nil
			if query ~= "" and item.Match and item.Element.Visible then
				count = count + 1
			end
		end
		tab.Count.Text = (query ~= "" and count > 0) and tostring(count) or ""
		Theme.Tween(tab.Label, { TextColor3 = (tab == self.ActiveTab or (query ~= "" and count > 0)) and "Text" or (query ~= "" and "TextMuted" or "TextSecondary") }, Motion.Fast)
		if tab == self.ActiveTab then
			tab:ApplyFilter(query)
		end
	end
	if query ~= "" and self.ActiveTab and self.ActiveTab.Count.Text == "" then
		for i = 1, #self.Tabs do
			if self.Tabs[i].Count.Text ~= "" then
				self:SelectTab(self.Tabs[i])
				break
			end
		end
	end
end

------------------------------------------------------------------------
-- Tab
------------------------------------------------------------------------

function WindowClass:AddTab(opts, icon)
	if type(opts) == "string" then opts = { Title = opts, Icon = icon } end
	opts = opts or {}
	local T = setmetatable({}, TabClass)
	T.Window = self
	T.Library = self.Library
	T.Title = Util.Title(opts, "Tab")
	T.Description = opts.Description or opts.Desc or ""
	T.Columns = math.max(1, math.floor(opts.Columns or opts.ColumnCount or 2))
	T.Sections = {}
	T.SearchItems = {}
	T.SectionCount = 0
	T.Tab = T
	T.Shown = false
	T.ShowQueue = {}
	local iconName = opts.Icon or opts.Image
	if iconName == nil or iconName == "auto" or iconName == true then
		iconName = self.Library.AutoIcons and Icons.Resolve(T.Title) or nil
	end
	self.TabCount = self.TabCount + 1

	local btn = Util.Create("TextButton", {
		Name = "Tab", Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1,
		Theme = { BackgroundColor3 = "Control" }, LayoutOrder = self.TabCount, Parent = self.TabList,
	})
	Util.Corner(btn, 6)
	T.Button = btn
	T.Icon = Icons.new({ Parent = btn, Icon = iconName, Size = 16, Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ColorKey = "TextSecondary" })
	local left = iconName and 36 or 12
	T.Label = Util.Label({
		Text = T.Title, TextSize = 13, Position = UDim2.fromOffset(left, 0), Size = UDim2.new(1, -left - 30, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd, Theme = { TextColor3 = "TextSecondary" }, Parent = btn,
	})
	T.Count = Util.Label({
		Text = "", TextSize = 12, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" }, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(24, 16), TextXAlignment = Enum.TextXAlignment.Right, Parent = btn,
	})
	btn.MouseEnter:Connect(function()
		if not T.Selected then Motion.Tween(btn, { BackgroundTransparency = 0.5 }, Motion.Fast) end
	end)
	btn.MouseLeave:Connect(function()
		if not T.Selected then Motion.Tween(btn, { BackgroundTransparency = 1 }, Motion.Fast) end
	end)
	btn.MouseButton1Click:Connect(function() self:SelectTab(T) end)

	local page = Util.Create("ScrollingFrame", {
		Name = "Page", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar, Theme = { ScrollBarImageColor3 = "BorderStrong" },
		Visible = false, Parent = self.Pages,
	})
	page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if #self.Library.Popups > 0 then self.Library:ClosePopups() end
	end)
	T.Page = page
	-- Padding lives on this frame: a ScrollingFrame's UIPadding does not shrink scale-sized children.
	local columns = Util.Create("Frame", {
		Name = "Columns", BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 2), Size = UDim2.new(1, -40, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Parent = page,
	})
	Util.Padding(columns, 0, 0, 20, 0)
	Util.List(columns, 12, true)
	T.ColumnFrames = {}
	for i = 1, T.Columns do
		local col = Util.Create("Frame", {
			Name = "Column" .. i, BackgroundTransparency = 1, Size = UDim2.new(1 / T.Columns, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i, Parent = columns,
		})
		Util.List(col, 12)
		T.ColumnFrames[i] = col
	end
	T.Effective = nil
	T:Reflow()

	self.Tabs[#self.Tabs + 1] = T
	if not self.ActiveTab then self:SelectTab(T) end
	return T
end
WindowClass.CreateTab = WindowClass.AddTab

function TabClass:_SetSelected(selected)
	self.Selected = selected
	-- the sliding indicator draws the selected background, so rows stay clear
	Motion.Tween(self.Button, { BackgroundTransparency = 1 }, Motion.Fast)
	Theme.Tween(self.Label, { TextColor3 = selected and "Text" or "TextSecondary" }, Motion.Fast)
	self.Icon:SetStyle(selected and self.Library.SelectedIconStyle or "Mono")
	self.Icon:SetColorKey(selected and "Accent" or "TextSecondary")
end

function TabClass:Select()
	self.Window:SelectTab(self)
end

-- Runs fn now if the tab has been opened, otherwise the first time it opens.
-- Used to put off drawing many sprites on tabs nobody has looked at yet.
function TabClass:_WhenShown(fn)
	if self.Shown then
		fn()
	else
		self.ShowQueue[#self.ShowQueue + 1] = fn
	end
end

-- Columns collapse when the window is too narrow to give each one MinColumnWidth.
function TabClass:Reflow()
	local W = self.Window
	local width = W.Size.X - W.SidebarWidth - 40
	local minW = self.Library.MinColumnWidth
	local effective = Util.Clamp(math.floor((width + 12) / (minW + 12)), 1, self.Columns)
	if effective == self.Effective then return end
	self.Effective = effective
	local gap = 12 * (effective - 1) / effective
	for i = 1, #self.ColumnFrames do
		local col = self.ColumnFrames[i]
		col.Visible = i <= effective
		col.Size = UDim2.new(1 / effective, -gap, 0, 0)
	end
	for i = 1, #self.Sections do
		local s = self.Sections[i]
		s.Frame.Parent = self.ColumnFrames[((s.Column - 1) % effective) + 1]
	end
end

function TabClass:_ColumnWeight(index)
	local w = 0
	for i = 1, #self.Sections do
		local s = self.Sections[i]
		if s.Column == index then
			w = w + 1.5 + (s.ItemCount or 0)
		end
	end
	return w
end

function TabClass:_ShortestColumn()
	local best, bestW = 1, math.huge
	for i = 1, self.Columns do
		local w = self:_ColumnWeight(i)
		if w < bestW then
			best, bestW = i, w
		end
	end
	return best
end

local function columnIndex(tab, value)
	if value == "Left" or value == "left" then return 1 end
	if value == "Right" or value == "right" then return math.min(2, tab.Columns) end
	if type(value) == "number" then return Util.Clamp(math.floor(value), 1, tab.Columns) end
	return tab:_ShortestColumn()
end

function TabClass:_Card(column)
	self.SectionCount = self.SectionCount + 1
	local frame = Util.Create("Frame", {
		Name = "Section", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		Theme = { BackgroundColor3 = "Surface" }, LayoutOrder = self.SectionCount,
		Parent = self.ColumnFrames[((column - 1) % (self.Effective or 1)) + 1],
	})
	Util.Corner(frame, 8)
	Util.Stroke(frame, "Border")
	return frame
end

function TabClass:AddSection(opts, column)
	if type(opts) == "string" or opts == nil then opts = { Title = opts, Column = column } end
	local S = setmetatable({}, SectionClass)
	S.Tab = self
	S.Window = self.Window
	S.Library = self.Library
	S.Title = Util.Title(opts, "")
	S.Column = columnIndex(self, opts.Column or opts.Side)
	S.ItemCount = 0
	S.Section = S
	local frame = self:_Card(S.Column)
	S.Frame = frame
	Util.Padding(frame, 12, 12, 12, 12)
	Util.List(frame, 8)

	if S.Title ~= "" then
		local head = Util.Create("TextButton", {
			Name = "Header", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = 0, Parent = frame,
		})
		local iconName = opts.Icon
		if iconName == "auto" or iconName == true then iconName = Icons.Resolve(S.Title) end
		local x = 0
		if iconName then
			S.Icon = Icons.new({ Parent = head, Icon = iconName, Size = 16, Style = opts.IconStyle or "Mono", Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ColorKey = "TextSecondary" })
			x = 24
		end
		S.TitleLabel = Util.Label({ Text = S.Title, TextSize = 13, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 60, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
		S.MetaLabel = Util.Label({
			Text = opts.Meta or "", TextSize = 12, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" },
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, opts.Collapsible and -22 or 0, 0, 0), Size = UDim2.new(0, 80, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right, Parent = head,
		})
		if opts.Collapsible then
			local chev = Icons.new({ Parent = head, Icon = "chevron_down", Size = 16, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), ColorKey = "TextMuted" })
			head.MouseButton1Click:Connect(function()
				S:SetCollapsed(not S.Collapsed)
			end)
			S.Chevron = chev
		end
		S.Header = head
	end

	S.Holder = Util.Create("Frame", { Name = "Items", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = frame })
	Util.List(S.Holder, 2)
	self.Sections[#self.Sections + 1] = S
	if opts.Collapsed then S:SetCollapsed(true) end
	return S
end
TabClass.AddGroupbox = TabClass.AddSection
TabClass.CreateSection = TabClass.AddSection

function TabClass:AddLeftGroupbox(title, opts)
	opts = opts or {}
	opts.Title = title
	opts.Column = 1
	return self:AddSection(opts)
end

function TabClass:AddRightGroupbox(title, opts)
	opts = opts or {}
	opts.Title = title
	opts.Column = 2
	return self:AddSection(opts)
end

function TabClass:_DefaultSection()
	if not self.Default then
		self.Default = self:AddSection({ Column = 1 })
	end
	return self.Default
end

function SectionClass:SetCollapsed(collapsed)
	self.Collapsed = collapsed
	self.Holder.Visible = not collapsed
	if self.Chevron then
		self.Chevron:SetIcon(collapsed and "chevron_right" or "chevron_down")
	end
	if not collapsed and self.ExpandQueue then
		local queue = self.ExpandQueue
		self.ExpandQueue = nil
		for i = 1, #queue do Util.Fire(queue[i], self) end
	end
end

-- Runs fn(section) now if the section is open, otherwise the first time it is opened.
-- Lets a collapsed section skip building its contents until someone looks.
function SectionClass:WhenExpanded(fn)
	if not self.Collapsed then
		fn(self)
	else
		self.ExpandQueue = self.ExpandQueue or {}
		self.ExpandQueue[#self.ExpandQueue + 1] = fn
	end
end

function SectionClass:SetTitle(title)
	self.Title = title
	if self.TitleLabel then self.TitleLabel.Text = title end
end

function SectionClass:SetMeta(text)
	if self.MetaLabel then self.MetaLabel.Text = text or "" end
end

function SectionClass:SetVisible(visible)
	self.UserHidden = not visible
	-- tabbox tabs and dependency boxes have no card of their own, only a holder
	if self.Frame then
		self.Frame.Visible = visible
	elseif self.Button then
		local B = self.Section
		self.Button.Visible = visible
		if not visible and B.Active == self then
			-- hand the selection to the next tab that is still shown
			self.Holder.Visible = false
			B.Active = nil
			for i = 1, #B.Tabs do
				if not B.Tabs[i].UserHidden then
					B:Select(B.Tabs[i])
					break
				end
			end
			if not B.Active then B:_PlacePill(true) end
		elseif visible and (B.Active == nil or B.Active == self) then
			B:Select(self)
		end
	elseif self.Update then
		-- dependency box: shown only while its dependencies hold
		self:Update()
	else
		self.Holder.Visible = visible
	end
end

-- Tabbox: a card whose contents switch between small tabs.
function TabClass:AddTabbox(opts, column)
	if type(opts) == "string" or opts == nil then opts = { Title = opts, Column = column } end
	local tab = self
	local B = { Tab = self, Window = self.Window, Library = self.Library, Tabs = {}, Title = Util.Title(opts, ""), ItemCount = 0 }
	B.Column = columnIndex(self, opts.Column or opts.Side)
	B.Section = B
	local frame = self:_Card(B.Column)
	B.Frame = frame
	Util.Padding(frame, 8, 8, 12, 8)
	Util.List(frame, 10)
	local strip = Util.Create("Frame", { Name = "Strip", Size = UDim2.new(1, 0, 0, 30), Theme = { BackgroundColor3 = "Control" }, LayoutOrder = 0, Parent = frame })
	Util.Corner(strip, 6)
	-- one pill slides under the active tab
	local pill = Util.Create("Frame", {
		Name = "Pill", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(0, 0, 1, -6),
		Theme = { BackgroundColor3 = "Surface" }, ZIndex = 1, Parent = strip,
	})
	Util.Corner(pill, 4)
	local buttons = Util.Create("Frame", { Name = "Buttons", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = strip })
	Util.Padding(buttons, 3, 3, 3, 3)
	local stripList = Util.List(buttons, 2, true)
	pcall(function() stripList.HorizontalFlex = Enum.UIFlexAlignment.Fill end)

	function B:_PlacePill(instant)
		local C = self.Active
		pill.Visible = C ~= nil
		if not C then return end
		local s = Library.Scale
		local w = C.Button.AbsoluteSize.X / s
		if w <= 0 then return false end
		local x = (C.Button.AbsolutePosition.X - strip.AbsolutePosition.X) / s
		-- the first placement jumps; later ones slide
		local first = pill.Size.X.Offset == 0
		Motion.Tween(pill, { Position = UDim2.fromOffset(x, 3), Size = UDim2.new(0, w, 1, -6) }, (instant or first) and 0 or Motion.Base)
		return true
	end
	buttons:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() B:_PlacePill(true) end)

	function B:AddTab(name)
		local C = setmetatable({}, SectionClass)
		C.Tab = tab
		C.Window = tab.Window
		C.Library = tab.Library
		C.Title = name
		C.Section = B
		C.ItemCount = 0
		local btn = Util.Create("TextButton", {
			Name = name, Text = name, AutoButtonColor = false, Size = UDim2.new(0, 60, 1, 0), BackgroundTransparency = 1,
			TextSize = 12, FontFace = Fonts.Medium, Theme = { BackgroundColor3 = "Surface", TextColor3 = "TextSecondary" },
			LayoutOrder = #B.Tabs + 1, Parent = buttons,
		})
		Util.Corner(btn, 4)
		C.Button = btn
		C.Holder = Util.Create("Frame", { Name = "Items", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Visible = false, Parent = frame })
		Util.Padding(C.Holder, 0, 4, 0, 4)
		Util.List(C.Holder, 2)
		B.Tabs[#B.Tabs + 1] = C
		btn.MouseButton1Click:Connect(function() B:Select(C) end)
		-- buttons share the strip, so adding or hiding one resizes the rest
		btn:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if B.Active == C then B:_PlacePill(true) end
		end)
		if #B.Tabs == 1 then B:Select(C) end
		return C
	end

	function B:Select(C)
		self.Active = C
		for i = 1, #self.Tabs do
			local t = self.Tabs[i]
			local on = t == C
			t.Holder.Visible = on
			Theme.Tween(t.Button, { TextColor3 = on and "Text" or "TextSecondary" }, Motion.Fast)
		end
		if not self:_PlacePill(false) then
			task.defer(function() self:_PlacePill(true) end)
		end
	end

	function B:SetVisible(visible)
		self.UserHidden = not visible
		self.Frame.Visible = visible
	end

	self.Sections[#self.Sections + 1] = B
	return B
end

function TabClass:AddLeftTabbox(title)
	return self:AddTabbox({ Title = title, Column = 1 })
end

function TabClass:AddRightTabbox(title)
	return self:AddTabbox({ Title = title, Column = 2 })
end

function TabClass:ApplyFilter(query)
	query = query or ""
	self.FilterQuery = query
	local sectionVisible = {}
	local sectionTitle = {}
	for i = 1, #self.Sections do
		local s = self.Sections[i]
		sectionTitle[s] = query ~= "" and s.Title ~= "" and string.find(string.lower(s.Title), query, 1, true) ~= nil
	end
	for i = 1, #self.SearchItems do
		local item = self.SearchItems[i]
		local el = item.Element
		local show = el.Visible and (query == "" or item.Match or sectionTitle[item.Section])
		el.Row.Visible = show
		if show then sectionVisible[item.Section] = true end
	end
	for i = 1, #self.Sections do
		local s = self.Sections[i]
		s.Frame.Visible = not s.UserHidden and (query == "" or sectionTitle[s] or sectionVisible[s] == true)
	end
end

-- elements.lua
------------------------------------------------------------------------
-- Element base
------------------------------------------------------------------------

local Element = {}
Element.__index = Element
local Types = {}

local function ElementClass(name)
	local c = setmetatable({}, { __index = Element })
	c.__index = c
	Types[name] = c
	return c
end

local Toggle = ElementClass("Toggle")
local Button = ElementClass("Button")
local Slider = ElementClass("Slider")
local Input = ElementClass("Input")
local Dropdown = ElementClass("Dropdown")
local Keybind = ElementClass("Keybind")
local ColorPicker = ElementClass("ColorPicker")
local Label = ElementClass("Label")
local Paragraph = ElementClass("Paragraph")
local Progress = ElementClass("Progress")
local Swatches = ElementClass("Swatches")
local ItemSlots = ElementClass("ItemSlots")

Library.Elements = Types
Library.DependencyBoxes = {}
Library.Keybinds = {}
Library.PendingFlags = {} -- config values for flags whose elements do not exist yet

function Element.new(kind, container, flag, opts)
	local e = setmetatable({}, Types[kind] or Element)
	e.Type = kind
	e.Container = container
	e.Tab = container.Tab
	e.Window = container.Window
	e.Flag = flag
	e.Options = opts
	e.Title = Util.Title(opts)
	e.Description = opts.Description or opts.Desc
	e.Callback = opts.Callback
	e.Listeners = {}
	e.Visible = opts.Visible ~= false
	e.Disabled = opts.Disabled == true
	e.Save = flag ~= nil and opts.Save ~= false and opts.NoSave ~= true
	local section = container.Section
	if section then
		section.ItemCount = (section.ItemCount or 0) + 1
	end
	return e
end

function Element:_Register(searchText)
	if self.Flag then
		Library.Flags[self.Flag] = self
		if self.Type == "Toggle" then
			Library.Toggles[self.Flag] = self
		else
			Library.Options[self.Flag] = self
		end
		-- remembered for Library:ResetConfig
		if self.Serialize then self.DefaultValue = self:Serialize() end
	end
	if self.Tab and self.Row then
		local items = self.Tab.SearchItems
		items[#items + 1] = {
			Element = self,
			Text = string.lower(searchText or ((self.Title or "") .. " " .. (self.Description or ""))),
			Section = self.Container.Section,
			Match = true,
		}
	end
	if self.Row and self.Options.Tooltip and Library._Tooltip then
		Library:_Tooltip(self.Row, self.Options.Tooltip)
	end
	if self.Row and not self.Visible then
		self.Row.Visible = false
	end
	if self.Refresh then
		local el = self
		self._Refresher = function() el:Refresh(true) end
		Library.Refreshers[#Library.Refreshers + 1] = self._Refresher
	end
	if self.Owner then
		local list = self.Owner.Addons or {}
		list[#list + 1] = self
		self.Owner.Addons = list
		if self.Owner.Disabled then self.Disabled = true end
	end
	if self.Disabled then self:SetDisabled(true) end
	-- a config loaded before this element existed (autoload, or a script that yields) still applies
	local pending = self.Flag and Library.PendingFlags[self.Flag]
	if pending ~= nil and self.Save and self.Deserialize then
		Library.PendingFlags[self.Flag] = nil
		local ok, err = pcall(self.Deserialize, self, pending)
		if not ok then warn("[Tessera] could not load " .. self.Flag .. ": " .. tostring(err)) end
	end
end

function Element:_Emit(...)
	Util.Fire(self.Callback, ...)
	for i = 1, #self.Listeners do
		Util.Fire(self.Listeners[i], ...)
	end
	Library:_FlagChanged(self)
end

function Element:OnChanged(fn)
	self.Listeners[#self.Listeners + 1] = fn
	return self
end

function Element:Get()
	return self.Value
end

function Element:SetValue(...)
	return self:Set(...)
end

function Element:SetVisible(visible)
	self.Visible = visible
	if not self.Row then return end
	local q = self.Window and self.Window.SearchQuery or ""
	if q ~= "" and self.Tab then
		self.Tab:ApplyFilter(q)
	else
		self.Row.Visible = visible
	end
end

function Element:SetTitle(text)
	self.Title = text
	if self.TitleLabel then self.TitleLabel.Text = text end
end
Element.SetText = Element.SetTitle

function Element:SetDescription(text)
	self.Description = text
	if self.DescLabel then
		self.DescLabel.Text = text or ""
		self.DescLabel.Visible = text ~= nil and text ~= ""
	end
end

-- Disabled elements fade their text and ignore input. Colours are left alone, so a
-- red Danger button or a custom label colour comes back unchanged.
function Element:SetDisabled(disabled)
	self.Disabled = disabled == true
	local fade = self.Disabled and 0.5 or 0
	local labels = { self.TitleLabel, self.DescLabel, self.ValueBox, self.Display, self.ContentLabel }
	for i = 1, 5 do
		if labels[i] then Motion.Tween(labels[i], { TextTransparency = fade }, Motion.Fast) end
	end
	-- text boxes stop taking typing (Toggle.Box is a Frame, so check the class)
	local boxes = { self.ValueBox, self.Box }
	for i = 1, 2 do
		local b = boxes[i]
		if b and b:IsA("TextBox") then
			b.TextEditable = not self.Disabled
			if b ~= self.ValueBox then Motion.Tween(b, { TextTransparency = fade }, Motion.Fast) end
			if self.Disabled and b:IsFocused() then b:ReleaseFocus() end
		end
	end
	for i = 1, #(self.Subs or {}) do
		self.Subs[i]:SetDisabled(disabled)
	end
	for i = 1, #(self.Addons or {}) do
		self.Addons[i]:SetDisabled(disabled)
	end
	if self.Refresh then self:Refresh() end
end

local function removeFrom(list, value)
	for i = #list, 1, -1 do
		if list[i] == value then table.remove(list, i) end
	end
end

function Element:Destroy()
	for i = #(self.Addons or {}), 1, -1 do
		self.Addons[i]:Destroy()
	end
	if self.Flag and Library.Flags[self.Flag] == self then
		Library.Flags[self.Flag] = nil
		Library.Toggles[self.Flag] = nil
		Library.Options[self.Flag] = nil
	end
	if self.Tab then
		local items = self.Tab.SearchItems
		for i = #items, 1, -1 do
			if items[i].Element == self then table.remove(items, i) end
		end
	end
	removeFrom(Library.Keybinds, self)
	for i = 1, #(self.Conns or {}) do
		self.Conns[i]:Disconnect()
		removeFrom(Library.Connections, self.Conns[i])
	end
	if self._Refresher then removeFrom(Library.Refreshers, self._Refresher) end
	if Library.Listening == self then Library.Listening = nil end
	if self.Popup and self.Popup.Open then self.Popup:Close() end
	local parts = { self.Row, self.Control, self.Cap, self.Swatch }
	for i = 1, 4 do
		if parts[i] then parts[i]:Destroy() end
	end
	self.Destroyed = true
	Theme.Prune()
	Library:_FlagChanged(self)
end

function Library:_FlagChanged(el)
	for i = 1, #self.DependencyBoxes do
		self.DependencyBoxes[i]:Update()
	end
	if self._UpdateKeybinds and el and (el.Type == "Keybind" or el.Type == "Toggle") then
		self:_UpdateKeybinds()
	end
end

------------------------------------------------------------------------
-- Row helpers
------------------------------------------------------------------------

function Container:_Order()
	self.OrderCount = (self.OrderCount or 0) + 1
	return self.OrderCount
end

-- Title and description on the left, controls on the right.
function Container:_Row(e, clickable)
	local row = Util.Create(clickable and "TextButton" or "Frame", {
		Name = e.Type, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self:_Order(), Parent = self.Holder,
	})
	if clickable then
		row.Text = ""
		row.AutoButtonColor = false
	end
	Util.Padding(row, 8, 0, 8, 0)
	Util.List(row, 10, true, nil, Enum.VerticalAlignment.Center)
	local text = Util.Create("Frame", { Name = "Text", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = row })
	Util.List(text, 2)
	e.TitleLabel = Util.Label({ Name = "Title", Text = e.Title, TextSize = 13, Size = UDim2.new(1, 0, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1, Parent = text })
	e.DescLabel = Util.Label({
		Name = "Description", Text = e.Description or "", TextSize = 12, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextSecondary" },
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2,
		Visible = e.Description ~= nil and e.Description ~= "", Parent = text,
	})
	local right = Util.Create("Frame", { Name = "Right", BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3, Parent = row })
	Util.List(right, 8, true, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	if Util.Fill(text) then
		text.Size = UDim2.new(0, 0, 0, 0)
	else
		local function fit()
			local lead = e.Icon and 26 or 0
			text.Size = UDim2.new(1, -(right.AbsoluteSize.X / Library.Scale + 10 + lead), 0, 0)
		end
		right:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()
	end
	if e.Options.Icon then
		local iconName = e.Options.Icon
		if iconName == true or iconName == "auto" then iconName = Icons.Resolve(e.Title) end
		e.Icon = Icons.new({ Parent = row, Icon = iconName, Size = 16, Style = e.Options.IconStyle or "Mono", ColorKey = "TextSecondary", LayoutOrder = 1 })
	end
	e.Row = row
	e.TextFrame = text
	e.Right = right
	return row, text, right
end

-- Title on top, a full-width control underneath.
function Container:_Stack(e, valueWidth)
	local row = Util.Create("Frame", {
		Name = e.Type, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self:_Order(), Parent = self.Holder,
	})
	Util.Padding(row, 6, 0, 8, 0)
	Util.List(row, 6)
	local top = Util.Create("Frame", { Name = "Top", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1, Parent = row })
	local w = valueWidth or 0
	local x = 0
	if e.Options.Icon then
		local iconName = e.Options.Icon
		if iconName == true or iconName == "auto" then iconName = Icons.Resolve(e.Title) end
		e.Icon = Icons.new({ Parent = top, Icon = iconName, Size = 16, Style = e.Options.IconStyle or "Mono", ColorKey = "TextSecondary", Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) })
		x = 24
	end
	e.TitleLabel = Util.Label({ Name = "Title", Text = e.Title, TextSize = 13, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -w - x, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = top })
	e.DescLabel = Util.Label({
		Name = "Description", Text = e.Description or "", TextSize = 12, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextSecondary" },
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2,
		Visible = e.Description ~= nil and e.Description ~= "", Parent = row,
	})
	e.Row = row
	e.Top = top
	return row, top
end

local function Field(parent, height, order)
	local f = Util.Create("Frame", { Name = "Field", Size = UDim2.new(1, 0, 0, height or 30), Theme = { BackgroundColor3 = "Control" }, LayoutOrder = order or 3, Parent = parent })
	Util.Corner(f, 6)
	local stroke = Util.Stroke(f, "Border")
	return f, stroke
end

------------------------------------------------------------------------
-- Toggle
------------------------------------------------------------------------

function Container:AddToggle(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Toggle", self, flag, opts)
	e.Value = opts.Default == true or opts.CurrentValue == true or opts.Value == true
	e.Style = opts.Style or (opts.Checkbox and "Checkbox") or Library.ToggleStyle or "Switch"
	local row, text, right = self:_Row(e, true)
	if e.Style == "Checkbox" then
		local box = Util.Create("Frame", { Name = "Checkbox", Size = UDim2.fromOffset(18, 18), LayoutOrder = 10, Theme = { BackgroundColor3 = "Control" }, Parent = right })
		Util.Corner(box, 4)
		e.BoxStroke = Util.Stroke(box, "BorderStrong")
		e.Check = Icons.new({ Parent = box, Icon = "check", Size = 16, Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ColorKey = "AccentText" })
		e.CheckScale = Util.Create("UIScale", { Parent = e.Check.Frame })
		e.Box = box
	else
		local track = Util.Create("Frame", { Name = "Switch", Size = UDim2.fromOffset(32, 18), LayoutOrder = 10, Theme = { BackgroundColor3 = "Control" }, Parent = right })
		Util.Corner(track, 5)
		e.TrackStroke = Util.Stroke(track, "BorderStrong")
		e.Knob = Util.Create("Frame", { Name = "Knob", Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Theme = { BackgroundColor3 = "TextSecondary" }, Parent = track })
		Util.Corner(e.Knob, 3)
		e.Track = track
	end
	row.MouseButton1Click:Connect(function()
		if not e.Disabled then e:Set(not e.Value) end
	end)
	row.MouseEnter:Connect(function() e.Hover = true e:Refresh() end)
	row.MouseLeave:Connect(function() e.Hover = false e:Refresh() end)
	e:Refresh(true)
	e:_Register()
	return e
end
Container.AddCheckbox = function(self, flag, opts)
	flag, opts = Util.Opts(flag, opts)
	opts.Style = "Checkbox"
	return self:AddToggle(flag, opts)
end
Container.CreateToggle = Container.AddToggle

function Toggle:Refresh(instant)
	local d = instant and 0 or Motion.Base
	local on = self.Value
	local idle = self.Hover and not self.Disabled and "ControlHover" or "Control"
	if self.Track then
		Theme.Tween(self.Track, { BackgroundColor3 = on and "Accent" or idle }, d)
		Theme.Tween(self.TrackStroke, { Color = on and "Accent" or "BorderStrong" }, d)
		Theme.Tween(self.Knob, { BackgroundColor3 = on and "AccentText" or "TextSecondary" }, d)
		Motion.Tween(self.Knob, { Position = on and UDim2.new(0, 17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, d)
	else
		Theme.Tween(self.Box, { BackgroundColor3 = on and "Accent" or idle }, d)
		Theme.Tween(self.BoxStroke, { Color = on and "Accent" or "BorderStrong" }, d)
		self.Check:SetVisible(on)
		if on and not instant then
			self.CheckScale.Scale = 0.6
			Motion.Tween(self.CheckScale, { Scale = 1 }, Motion.Base)
		end
	end
	if self.Icon then
		self.Icon:SetColorKey(on and "Text" or "TextSecondary")
	end
end

function Toggle:Set(value, silent)
	value = value == true
	if value == self.Value then return end
	self.Value = value
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(value)
	end
end

function Toggle:Serialize() return self.Value end
function Toggle:Deserialize(v)
	if type(v) == "boolean" then self:Set(v) end
end

------------------------------------------------------------------------
-- Button
------------------------------------------------------------------------

local ButtonStyles = {
	Secondary = { Bg = "Control", Hover = "ControlHover", Text = "Text", Stroke = "Border" },
	Primary = { Bg = "Accent", Hover = "Accent", Text = "AccentText", Stroke = "Accent" },
	Danger = { Bg = "Control", Hover = "ControlHover", Text = "Danger", Stroke = "Border" },
	Ghost = { Bg = "Surface", Hover = "Control", Text = "TextSecondary", Stroke = "Surface" },
}

local function MakeButton(e, parent, opts)
	local style = ButtonStyles[opts.Style or opts.Variant or "Secondary"] or ButtonStyles.Secondary
	local b = Util.Create("TextButton", {
		Name = "Button", Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 1, 0),
		Theme = { BackgroundColor3 = style.Bg }, Parent = parent,
	})
	Util.Corner(b, 6)
	local stroke = Util.Stroke(b, style.Stroke)
	local scale = Util.Create("UIScale", { Parent = b })
	local inner = Util.Create("Frame", { Name = "Inner", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Parent = b })
	Util.List(inner, 8, true, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local icon
	if opts.Icon then
		local iconName = opts.Icon
		if iconName == true or iconName == "auto" then iconName = Icons.Resolve(Util.Title(opts)) end
		icon = Icons.new({ Parent = inner, Icon = iconName, Size = 16, Style = opts.IconStyle or "Mono", ColorKey = style.Text, LayoutOrder = 1 })
	end
	local label = Util.Label({
		Text = Util.Title(opts, "Button"), TextSize = 13, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Center, Theme = { TextColor3 = style.Text }, LayoutOrder = 2, Parent = inner,
	})
	local hovering = false
	b.MouseEnter:Connect(function()
		hovering = true
		if style.Bg == "Accent" then
			Motion.Tween(b, { BackgroundTransparency = 0.12 }, Motion.Fast)
		else
			Theme.Tween(b, { BackgroundColor3 = style.Hover }, Motion.Fast)
		end
		if opts.Style == "Danger" then Theme.Tween(stroke, { Color = "Danger" }, Motion.Fast) end
	end)
	b.MouseLeave:Connect(function()
		hovering = false
		Motion.Tween(b, { BackgroundTransparency = 0 }, Motion.Fast)
		Theme.Tween(b, { BackgroundColor3 = style.Bg }, Motion.Fast)
		Theme.Tween(stroke, { Color = style.Stroke }, Motion.Fast)
		Motion.Tween(scale, { Scale = 1 }, Motion.Fast)
	end)
	b.MouseButton1Down:Connect(function()
		Motion.Tween(scale, { Scale = 0.97 }, Motion.Fast)
	end)
	b.MouseButton1Up:Connect(function()
		Motion.Tween(scale, { Scale = 1 }, Motion.Fast)
	end)
	local armed = false
	b.MouseButton1Click:Connect(function()
		if e.Disabled then return end
		if opts.DoubleClick or opts.Confirm then
			if not armed then
				armed = true
				local original = label.Text
				label.Text = type(opts.Confirm) == "string" and opts.Confirm or "Click again to confirm"
				task.delay(2, function()
					if armed then
						armed = false
						label.Text = original
					end
				end)
				return
			end
			armed = false
			label.Text = Util.Title(opts, "Button")
		end
		Util.Fire(opts.Callback or opts.Func)
		if e.Listeners then
			for i = 1, #e.Listeners do Util.Fire(e.Listeners[i]) end
		end
	end)
	return b, label, icon
end

function Container:AddButton(opts, callback)
	if type(opts) == "string" then opts = { Title = opts, Callback = callback } end
	opts = opts or {}
	local e = Element.new("Button", self, nil, opts)
	if e.Description and e.Description ~= "" then
		-- A row that acts as a button: text on the left, a chevron on the right.
		local row, text, right = self:_Row(e, true)
		Icons.new({ Parent = right, Icon = "chevron_right", Size = 16, ColorKey = "TextMuted", LayoutOrder = 10 })
		Util.Corner(row, 6)
		Theme.Bind(row, { BackgroundColor3 = "Control" })
		row.MouseEnter:Connect(function() Motion.Tween(row, { BackgroundTransparency = 0.4 }, Motion.Fast) end)
		row.MouseLeave:Connect(function() Motion.Tween(row, { BackgroundTransparency = 1 }, Motion.Fast) end)
		row.MouseButton1Click:Connect(function()
			if not e.Disabled then
				Util.Fire(opts.Callback or opts.Func)
				for i = 1, #e.Listeners do Util.Fire(e.Listeners[i]) end
			end
		end)
		e:_Register()
		return e
	end
	local row = Util.Create("Frame", {
		Name = "Button", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = self:_Order(), Parent = self.Holder,
	})
	Util.Padding(row, 4, 0, 4, 0)
	local list = Util.List(row, 8, true)
	pcall(function() list.HorizontalFlex = Enum.UIFlexAlignment.Fill end)
	e.Row = row
	e.Buttons = {}
	local holder = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), LayoutOrder = 1, Parent = row })
	local b, label = MakeButton(e, holder, opts)
	e.Control = b
	e.TitleLabel = label
	e.Buttons[1] = holder
	e:_Register()
	return e
end
Container.CreateButton = Container.AddButton

-- Linoria style: another button on the same row.
function Button:AddButton(opts, callback)
	if type(opts) == "string" then opts = { Title = opts, Callback = callback } end
	if not self.Buttons then return self end
	local holder = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), LayoutOrder = #self.Buttons + 1, Parent = self.Row })
	self.Buttons[#self.Buttons + 1] = holder
	local n = #self.Buttons
	for i = 1, n do
		self.Buttons[i].Size = UDim2.new(1 / n, -8 * (n - 1) / n, 1, 0)
	end
	local sub = setmetatable({ Type = "Button", Options = opts, Listeners = {}, Container = self.Container, Tab = self.Tab, Window = self.Window }, Button)
	local b, label = MakeButton(sub, holder, opts)
	sub.Control = holder
	sub.TitleLabel = label
	self.Subs = self.Subs or {}
	self.Subs[#self.Subs + 1] = sub
	if opts.Disabled or self.Disabled then sub:SetDisabled(true) end
	return sub
end

function Button:Fire()
	Util.Fire(self.Options.Callback or self.Options.Func)
end

------------------------------------------------------------------------
-- Slider
------------------------------------------------------------------------

function Container:AddSlider(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Slider", self, flag, opts)
	local range = opts.Range
	e.Min = opts.Min or (range and range[1]) or 0
	e.Max = opts.Max or (range and range[2]) or 100
	if e.Max <= e.Min then e.Max = e.Min + 1 end
	e.Step = opts.Increment or opts.Step or (opts.Rounding and 10 ^ (-opts.Rounding)) or 1
	-- 2.5 steps need one decimal; so does a Min of 0.5 with whole steps
	e.Decimals = opts.Rounding or math.max(Util.Decimals(e.Step), Util.Decimals(e.Min))
	e.Prefix = opts.Prefix or ""
	e.Suffix = opts.Suffix or ""
	if e.Suffix ~= "" and string.sub(e.Suffix, 1, 1) ~= " " and string.match(e.Suffix, "^%a") and #e.Suffix > 1 then
		e.Suffix = " " .. e.Suffix
	end
	local row, top = self:_Stack(e, 72)
	local valueBox = Util.Create("TextBox", {
		Name = "Value", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 72, 1, 0), Text = "", ClearTextOnFocus = false, TextSize = 12, FontFace = Fonts.Mono,
		TextXAlignment = Enum.TextXAlignment.Right, Theme = { TextColor3 = "TextSecondary" }, Parent = top,
	})
	e.ValueBox = valueBox
	local hit = Util.Create("TextButton", { Name = "Track", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 3, Parent = row })
	local rail = Util.Create("Frame", { Name = "Rail", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.new(1, -12, 0, 4), Theme = { BackgroundColor3 = "Control" }, Parent = hit })
	Util.Corner(rail, 2)
	e.Fill = Util.Create("Frame", { Name = "Fill", Size = UDim2.new(0, 0, 1, 0), Theme = { BackgroundColor3 = "Accent" }, Parent = rail })
	Util.Corner(e.Fill, 2)
	e.Thumb = Util.Create("Frame", { Name = "Thumb", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(12, 12), Theme = { BackgroundColor3 = "Text" }, Parent = rail })
	Util.Corner(e.Thumb, 3)
	e.ThumbScale = Util.Create("UIScale", { Parent = e.Thumb })
	e.Rail = rail
	e.Value = e:_Clamp(opts.Default or opts.CurrentValue or opts.Value or e.Min)

	hit.InputBegan:Connect(function(input)
		if not Util.IsPress(input) or e.Disabled then return end
		e.Dragging = true
		Motion.Tween(e.ThumbScale, { Scale = 1.2 }, Motion.Fast)
		Util.Drag(input, function(pos)
			local x0, w = rail.AbsolutePosition.X, rail.AbsoluteSize.X
			local alpha = Util.Clamp((pos.X - x0) / math.max(w, 1), 0, 1)
			e:Set(e.Min + alpha * (e.Max - e.Min))
		end, function()
			e.Dragging = false
			Motion.Tween(e.ThumbScale, { Scale = 1 }, Motion.Fast)
			if opts.Finished or opts.OnRelease then
				Util.Fire(opts.Finished or opts.OnRelease, e.Value)
			end
		end)
	end)
	hit.MouseEnter:Connect(function() Theme.Tween(rail, { BackgroundColor3 = "ControlHover" }, Motion.Fast) end)
	hit.MouseLeave:Connect(function() Theme.Tween(rail, { BackgroundColor3 = "Control" }, Motion.Fast) end)
	valueBox.Focused:Connect(function()
		valueBox.Text = tostring(e.Value)
	end)
	valueBox.FocusLost:Connect(function()
		local n = tonumber((string.gsub(valueBox.Text, "[^%d%.%-]", "")))
		if n and not e.Disabled then
			e:Set(n)
			if opts.Finished or opts.OnRelease then
				Util.Fire(opts.Finished or opts.OnRelease, e.Value)
			end
		end
		e:Refresh(true)
	end)
	e:Refresh(true)
	e:_Register()
	return e
end
Container.CreateSlider = Container.AddSlider

function Slider:_Clamp(v)
	v = tonumber(v) or self.Min
	v = Util.Clamp(Util.Round(v - self.Min, self.Step) + self.Min, self.Min, self.Max)
	return tonumber(string.format("%." .. self.Decimals .. "f", v))
end

function Slider:Format(v)
	return self.Prefix .. string.format("%." .. self.Decimals .. "f", v or self.Value) .. self.Suffix
end

function Slider:Refresh(instant)
	local alpha = (self.Value - self.Min) / (self.Max - self.Min)
	local d = (instant or self.Dragging) and 0 or Motion.Base
	Motion.Tween(self.Fill, { Size = UDim2.new(alpha, 0, 1, 0) }, d)
	Motion.Tween(self.Thumb, { Position = UDim2.new(alpha, 0, 0.5, 0) }, d)
	if not self.ValueBox:IsFocused() then
		self.ValueBox.Text = self:Format()
	end
end

function Slider:Set(value, silent)
	value = self:_Clamp(value)
	if value == self.Value then return end
	self.Value = value
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(value)
	end
end

function Slider:SetMin(v) self.Min = v self:Set(self.Value) self:Refresh(true) end
function Slider:SetMax(v) self.Max = v self:Set(self.Value) self:Refresh(true) end
function Slider:Serialize() return self.Value end
function Slider:Deserialize(v)
	if type(v) ~= "number" then return end
	self:Set(v)
	-- a loaded value counts as committed, like letting go of the thumb
	local done = self.Options.Finished or self.Options.OnRelease
	if done then Util.Fire(done, self.Value) end
end

------------------------------------------------------------------------
-- Input
------------------------------------------------------------------------

function Container:AddInput(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Input", self, flag, opts)
	e.Value = tostring(opts.Default or opts.Value or opts.CurrentValue or "")
	e.Numeric = opts.Numeric == true
	e.Finished = opts.Finished == true or opts.Enter == true
	e.MaxLength = opts.MaxLength
	local row = self:_Stack(e)
	local field, stroke = Field(row, 30, 3)
	local box = Util.Create("TextBox", {
		Name = "Box", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0),
		Text = e.Value, PlaceholderText = opts.Placeholder or opts.PlaceholderText or "", ClearTextOnFocus = opts.ClearTextOnFocus == true,
		TextXAlignment = Enum.TextXAlignment.Left, TextSize = 13, FontFace = e.Numeric and Fonts.Mono or Fonts.Regular,
		TextTruncate = Enum.TextTruncate.AtEnd, Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" }, Parent = field,
	})
	e.Box = box
	e.Control = field
	box.Focused:Connect(function() Theme.Tween(stroke, { Color = "Accent" }, Motion.Fast) end)
	box.FocusLost:Connect(function(enter)
		Theme.Tween(stroke, { Color = "Border" }, Motion.Fast)
		if e.Disabled then
			box.Text = e.Value
			return
		end
		if e.Finished then
			if enter then e:Set(box.Text, false, true) end
		elseif box.Text ~= e.Value then
			e:Set(box.Text)
		end
		if opts.RemoveTextAfterFocusLost then box.Text = "" end
	end)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local t = box.Text
		if e.Numeric then
			local clean = string.gsub(t, "[^%d%.%-]", "")
			if clean ~= t then box.Text = clean return end
		end
		if e.MaxLength and #t > e.MaxLength then
			box.Text = string.sub(t, 1, e.MaxLength)
			return
		end
		if not e.Finished and box:IsFocused() then
			e:Set(t)
		end
	end)
	e:_Register()
	return e
end
Container.AddTextbox = Container.AddInput
Container.CreateInput = Container.AddInput

function Input:Set(text, silent, force)
	text = tostring(text or "")
	if text == self.Value and not force then return end
	self.Value = text
	if self.Box.Text ~= text then self.Box.Text = text end
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(self.Numeric and (tonumber(text) or 0) or text)
	end
end

function Input:Serialize() return self.Value end
function Input:Deserialize(v)
	if v ~= nil then self:Set(tostring(v)) end
end

------------------------------------------------------------------------
-- Dropdown
------------------------------------------------------------------------

function Container:AddDropdown(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Dropdown", self, flag, opts)
	e.Multi = opts.Multi == true or opts.MultipleOptions == true
	e.AllowNull = opts.AllowNull == true or opts.AllowNone == true or e.Multi
	e.SpecialType = opts.SpecialType
	e.Values = opts.Values or opts.Options or opts.List or {}
	e.Placeholder = opts.Placeholder or "Select"
	e.Value = e.Multi and {} or nil
	local row = self:_Stack(e)
	local field, stroke = Field(row, 30, 3)
	local hit = Util.Create("TextButton", { Name = "Hit", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = field })
	e.Display = Util.Label({ Text = "", TextSize = 13, FontFace = Fonts.Regular, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -40, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = field })
	e.Chevron = Icons.new({ Parent = field, Icon = "chevron_down", Size = 16, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), ColorKey = "TextMuted" })
	e.Field = field
	e.Stroke = stroke
	e.Control = field
	hit.MouseEnter:Connect(function() Theme.Tween(field, { BackgroundColor3 = "ControlHover" }, Motion.Fast) end)
	hit.MouseLeave:Connect(function() Theme.Tween(field, { BackgroundColor3 = "Control" }, Motion.Fast) end)
	hit.MouseButton1Click:Connect(function()
		if e.Disabled then return end
		if e.Popup and e.Popup.Open then
			e.Popup:Close()
		else
			e:Open()
		end
	end)

	if e.SpecialType == "Player" then
		local function refreshPlayers()
			local names = {}
			local list = Players:GetPlayers()
			for i = 1, #list do
				if list[i] ~= LocalPlayer or opts.IncludeLocal then
					names[#names + 1] = list[i].Name
				end
			end
			table.sort(names)
			e:SetValues(names)
		end
		refreshPlayers()
		e.Conns = {
			Util.Connect(Players.PlayerAdded, refreshPlayers),
			Util.Connect(Players.PlayerRemoving, function()
				task.defer(function()
					if not e.Destroyed then refreshPlayers() end
				end)
			end),
		}
	elseif e.SpecialType == "Team" then
		local names = {}
		local teams = GetService("Teams"):GetTeams()
		for i = 1, #teams do names[#names + 1] = teams[i].Name end
		e.Values = names
	end

	local default = opts.Default or opts.CurrentOption or opts.Value
	if default ~= nil then
		if e.Multi then
			if type(default) ~= "table" then default = { default } end
			for i = 1, #default do
				local v = default[i]
				if type(v) == "number" then v = e.Values[v] end
				if v ~= nil then e.Value[v] = true end
			end
			for k, v in pairs(default) do
				if type(k) == "string" and v == true then e.Value[k] = true end
			end
		else
			if type(default) == "table" then default = default[1] end
			if type(default) == "number" and e.Values[default] ~= nil then default = e.Values[default] end
			e.Value = default
		end
	elseif not e.AllowNull and not e.Multi then
		e.Value = e.Values[1]
	end
	e:Refresh(true)
	local search = {}
	for i = 1, #e.Values do search[#search + 1] = tostring(e.Values[i]) end
	e:_Register(string.lower(e.Title .. " " .. (e.Description or "") .. " " .. table.concat(search, " ")))
	return e
end
Container.CreateDropdown = Container.AddDropdown

function Dropdown:IsSelected(v)
	if self.Multi then return self.Value[v] == true end
	return self.Value == v
end

function Dropdown:GetText()
	if self.Multi then
		local parts = {}
		for i = 1, #self.Values do
			if self.Value[self.Values[i]] then parts[#parts + 1] = tostring(self.Values[i]) end
		end
		for k, on in pairs(self.Value) do
			if on and not table.find(self.Values, k) then parts[#parts + 1] = tostring(k) end
		end
		return table.concat(parts, ", ")
	end
	if self.Value == nil then return "" end
	return tostring(self.Value)
end

-- Dropdown:Refresh({ ... }) replaces the values, as in Rayfield.
function Dropdown:Refresh(instant)
	if type(instant) == "table" then
		return self:SetValues(instant)
	end
	local text = self:GetText()
	self.Display.Text = text ~= "" and text or self.Placeholder
	Theme.Bind(self.Display, { TextColor3 = text ~= "" and "Text" or "TextMuted" })
	if self.Items then
		for v, item in pairs(self.Items) do
			local on = self:IsSelected(v)
			Theme.Bind(item.Label, { TextColor3 = on and "Text" or "TextSecondary" })
			item.Check:SetVisible(on)
		end
	end
end

function Dropdown:Open()
	local lib = Library
	local field = self.Field
	local width = field.AbsoluteSize.X / lib.Scale
	local popup = lib:_Popup(field, width, "Left")
	self.Popup = popup
	self.Chevron:SetIcon("chevron_up")
	Theme.Tween(self.Stroke, { Color = "Accent" }, Motion.Fast)
	local el = self
	popup.OnClose = function()
		el.Items = nil
		el.Chevron:SetIcon("chevron_down")
		Theme.Tween(el.Stroke, { Color = "Border" }, Motion.Fast)
	end
	local body = popup.Body
	local useSearch = self.Options.Searchable ~= false and (#self.Values > 8 or self.Options.Searchable == true or self.Options.Search == true)
	local top = 4
	local searchBox
	if useSearch then
		local sf = Util.Create("Frame", { Name = "Search", Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 28), Theme = { BackgroundColor3 = "Control" }, Parent = body })
		Util.Corner(sf, 5)
		Icons.new({ Parent = sf, Icon = "search", Size = 16, Position = UDim2.new(0, 8, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ColorKey = "TextMuted" })
		searchBox = Util.Create("TextBox", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -36, 1, 0), Text = "", PlaceholderText = "Search",
			ClearTextOnFocus = false, TextSize = 13, FontFace = Fonts.Regular, TextXAlignment = Enum.TextXAlignment.Left,
			Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" }, Parent = sf,
		})
		top = 36
	end
	local itemH, gap = 28, 2
	local visibleCount = math.max(1, math.min(#self.Values, self.Options.MaxVisible or 7))
	local listH = visibleCount * (itemH + gap) - gap + 8
	local list = Util.Create("ScrollingFrame", {
		Name = "List", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, top - 4), Size = UDim2.new(1, 0, 0, listH),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.Y, Theme = { ScrollBarImageColor3 = "BorderStrong" }, Parent = body,
	})
	Util.Padding(list, 4, 4, 4, 4)
	Util.List(list, gap)
	self.Items = {}
	if #self.Values == 0 then
		Util.Label({ Text = "Nothing to pick", TextSize = 13, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextMuted" }, Size = UDim2.new(1, 0, 0, itemH), Position = UDim2.fromOffset(8, 0), Parent = list })
	end
	for i = 1, #self.Values do
		local v = self.Values[i]
		local b = Util.Create("TextButton", {
			Name = tostring(v), Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, itemH), BackgroundTransparency = 1,
			Theme = { BackgroundColor3 = "ControlHover" }, LayoutOrder = i, Parent = list,
		})
		Util.Corner(b, 5)
		local label = Util.Label({ Text = tostring(v), TextSize = 13, FontFace = Fonts.Regular, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -36, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
		local check = Icons.new({ Parent = b, Icon = "check", Size = 16, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), ColorKey = "Accent" })
		self.Items[v] = { Button = b, Label = label, Check = check, Text = string.lower(tostring(v)) }
		b.MouseEnter:Connect(function() Motion.Tween(b, { BackgroundTransparency = 0 }, Motion.Fast) end)
		b.MouseLeave:Connect(function() Motion.Tween(b, { BackgroundTransparency = 1 }, Motion.Fast) end)
		b.MouseButton1Click:Connect(function()
			if el.Multi then
				el.Value[v] = not el.Value[v] or nil
				el:Refresh()
				el:_Emit(el.Value)
			else
				if el.Value == v and el.AllowNull then
					el:Set(nil)
				else
					el:Set(v)
				end
				popup:Close()
			end
		end)
	end
	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = string.lower(searchBox.Text)
			for _, item in pairs(el.Items or {}) do
				item.Button.Visible = q == "" or string.find(item.Text, q, 1, true) ~= nil
			end
		end)
	end
	self:Refresh(true)
	popup:Place(top - 4 + listH + 2)
	popup:Show()
	if searchBox and not (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) then
		task.defer(function() searchBox:CaptureFocus() end)
	end
end

function Dropdown:Set(value, silent)
	if self.Multi then
		local set = {}
		if type(value) == "table" then
			for k, v in pairs(value) do
				if type(k) == "number" then set[v] = true elseif v == true then set[k] = true end
			end
		elseif value ~= nil then
			set[value] = true
		end
		self.Value = set
	else
		if type(value) == "table" then value = value[1] end
		if value == nil and not self.AllowNull then return end
		if value == self.Value then return end
		self.Value = value
	end
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(self.Value)
	end
end

function Dropdown:SetValues(values)
	self.Values = values or {}
	local changed = false
	if self.Multi then
		for k in pairs(self.Value) do
			if not table.find(self.Values, k) then
				self.Value[k] = nil
				changed = true
			end
		end
	elseif self.Value ~= nil and not table.find(self.Values, self.Value) then
		if self.AllowNull then
			self.Value = nil
		else
			self.Value = self.Values[1]
		end
		changed = true
	end
	if self.Popup and self.Popup.Open then
		self.Popup:Close()
	end
	self:Refresh()
	-- the selection went away (a player left, say), so tell the callback
	if changed then self:_Emit(self.Value) end
end

function Dropdown:AddValue(v)
	local copy = {}
	for i = 1, #self.Values do copy[i] = self.Values[i] end
	copy[#copy + 1] = v
	self:SetValues(copy)
end

function Dropdown:RemoveValue(v)
	local copy = {}
	for i = 1, #self.Values do
		if self.Values[i] ~= v then copy[#copy + 1] = self.Values[i] end
	end
	self:SetValues(copy)
end

function Dropdown:Serialize()
	if self.Multi then
		local out = {}
		for k, on in pairs(self.Value) do
			if on then out[#out + 1] = k end
		end
		return out
	end
	return self.Value
end

function Dropdown:Deserialize(v)
	self:Set(v)
end

------------------------------------------------------------------------
-- Keybind
------------------------------------------------------------------------

local KeyNames = {
	LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt", Return = "Enter", Backspace = "Back", CapsLock = "Caps",
	Escape = "Esc", Insert = "Ins", Delete = "Del", PageUp = "PgUp", PageDown = "PgDn",
	One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
	Backquote = "`", Minus = "-", Equals = "=", LeftBracket = "[", RightBracket = "]", Semicolon = ";",
	Quote = "'", Comma = ",", Period = ".", Slash = "/", BackSlash = "\\", None = "None",
}

local function KeyName(key)
	if typeof(key) == "EnumItem" then key = key.Name end
	key = tostring(key or "None")
	if key == "MouseButton1" then key = "MB1" end
	if key == "MouseButton2" then key = "MB2" end
	if key == "MouseButton3" then key = "MB3" end
	return key
end

local function InputKey(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.Keyboard then return input.KeyCode.Name end
	if t == Enum.UserInputType.MouseButton1 then return "MB1" end
	if t == Enum.UserInputType.MouseButton2 then return "MB2" end
	if t == Enum.UserInputType.MouseButton3 then return "MB3" end
	if t == Enum.UserInputType.Gamepad1 and input.KeyCode ~= Enum.KeyCode.Unknown then return input.KeyCode.Name end
	return nil
end
Library.InputKey = InputKey
Library.KeyName = KeyName

local function NewKeybind(container, flag, opts)
	local e = Element.new("Keybind", container, flag, opts)
	e.Value = KeyName(opts.Default or opts.Value or opts.CurrentKeybind or "None")
	e.Mode = opts.Mode or "Toggle"
	e.State = e.Mode == "Always"
	e.ChangedCallback = opts.ChangedCallback
	e.Clicked = {}
	e.HideFromList = opts.HideFromList == true or opts.NoUI == true
	Library.Keybinds[#Library.Keybinds + 1] = e
	return e
end

function Keybind:_Build(parent, order)
	local cap = Util.Create("TextButton", {
		Name = "Keycap", Text = "", AutoButtonColor = false, Size = UDim2.new(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X,
		Theme = { BackgroundColor3 = "BorderStrong" }, LayoutOrder = order, Parent = parent,
	})
	Util.Corner(cap, 5)
	Util.Create("UISizeConstraint", { MinSize = Vector2.new(28, 22), Parent = cap })
	local face = Util.Create("Frame", { Name = "Face", Size = UDim2.new(1, 0, 1, -2), Theme = { BackgroundColor3 = "Control" }, Parent = cap })
	Util.Corner(face, 5)
	self.FaceStroke = Util.Stroke(face, "Border")
	self.KeyLabel = Util.Label({
		Name = "Key", Text = "", TextSize = 12, FontFace = Fonts.MonoMedium, Size = UDim2.new(0, 0, 1, -2), AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Center, Theme = { TextColor3 = "TextSecondary" }, ZIndex = 2, Parent = cap,
	})
	Util.Padding(self.KeyLabel, 0, 7, 0, 7)
	self.Cap = cap
	self.Face = face
	local kb = self
	cap.MouseButton1Click:Connect(function()
		if kb.Disabled then return end
		kb:_Listen()
	end)
	cap.MouseButton2Click:Connect(function()
		if kb.Disabled then return end
		kb:_ModeMenu()
	end)
	cap.MouseEnter:Connect(function() Theme.Tween(face, { BackgroundColor3 = "ControlHover" }, Motion.Fast) end)
	cap.MouseLeave:Connect(function() Theme.Tween(face, { BackgroundColor3 = "Control" }, Motion.Fast) end)
	self:Refresh(true)
end

function Container:AddKeybind(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = NewKeybind(self, flag, opts)
	self:_Row(e, false)
	e:_Build(e.Right, 10)
	e:_Register()
	return e
end
Container.AddKeyPicker = Container.AddKeybind
Container.CreateKeybind = Container.AddKeybind

-- Addon form: a keycap on a toggle or label row. Returns the owner, so calls chain.
function Element:AddKeybind(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = NewKeybind(self.Container, flag, opts)
	if not Util.HasTitle(opts) then e.Title = self.Title end
	e.Owner = self
	if self.Type == "Toggle" and opts.SyncToggleState ~= false then
		e.Toggle = self
	end
	e:_Build(self.Right, 5)
	e:_Register()
	return self
end
Element.AddKeyPicker = Element.AddKeybind

function Keybind:Refresh()
	if not self.KeyLabel then return end
	if Library.Listening == self then
		self.KeyLabel.Text = "..."
		Theme.Bind(self.KeyLabel, { TextColor3 = "Accent" })
		Theme.Tween(self.FaceStroke, { Color = "Accent" }, Motion.Fast)
	else
		self.KeyLabel.Text = KeyNames[self.Value] or self.Value
		Theme.Bind(self.KeyLabel, { TextColor3 = self.Value == "None" and "TextMuted" or "TextSecondary" })
		Theme.Tween(self.FaceStroke, { Color = "Border" }, Motion.Fast)
	end
end

function Keybind:_Listen()
	local prev = Library.Listening
	Library.Listening = self
	if prev and prev ~= self then prev:Refresh() end
	self:Refresh()
end

function Keybind:_ModeMenu()
	local popup = Library:_Popup(self.Cap, 132, "Right")
	local kb = self
	local modes = { "Toggle", "Hold", "Always" }
	local list = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = popup.Body })
	Util.Padding(list, 4, 4, 4, 4)
	Util.List(list, 2)
	for i = 1, #modes do
		local m = modes[i]
		local b = Util.Create("TextButton", {
			Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
			Theme = { BackgroundColor3 = "ControlHover" }, LayoutOrder = i, Parent = list,
		})
		Util.Corner(b, 5)
		Util.Label({ Text = m, TextSize = 13, FontFace = Fonts.Regular, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -30, 1, 0), Theme = { TextColor3 = m == kb.Mode and "Text" or "TextSecondary" }, Parent = b })
		local check = Icons.new({ Parent = b, Icon = "check", Size = 16, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), ColorKey = "Accent" })
		check:SetVisible(m == kb.Mode)
		b.MouseEnter:Connect(function() Motion.Tween(b, { BackgroundTransparency = 0 }, Motion.Fast) end)
		b.MouseLeave:Connect(function() Motion.Tween(b, { BackgroundTransparency = 1 }, Motion.Fast) end)
		b.MouseButton1Click:Connect(function()
			kb:SetMode(m)
			popup:Close()
		end)
	end
	popup:Place(#modes * 28 - 2 + 8)
	popup:Show()
end

function Keybind:SetMode(mode)
	self.Mode = mode
	self.State = mode == "Always"
	self.Held = false
	Library:_FlagChanged(self)
end

function Keybind:SetKey(key, silent)
	self.Value = KeyName(key)
	self.Held = false
	self:Refresh()
	if not silent then
		Util.Fire(self.ChangedCallback, self.Value)
		for i = 1, #self.Listeners do Util.Fire(self.Listeners[i], self.Value) end
	end
	Library:_FlagChanged(self)
end

function Keybind:Set(key, mode)
	if type(key) == "table" then
		mode = key.Mode or key[2]
		key = key.Key or key[1]
	end
	if mode then self:SetMode(mode) end
	self:SetKey(key)
end

function Keybind:GetState()
	if self.Toggle then return self.Toggle.Value end
	if self.Mode == "Always" then return true end
	return self.State == true
end

function Keybind:OnClick(fn)
	self.Clicked[#self.Clicked + 1] = fn
	return self
end

function Keybind:_Press()
	if self.Disabled then return end
	if self.Mode == "Toggle" then
		self.State = not self.State
		if self.Toggle then self.Toggle:Set(not self.Toggle.Value) end
	elseif self.Mode == "Hold" then
		self.State = true
		self.Held = true
		if self.Toggle then self.Toggle:Set(true) end
	else
		self.State = true
	end
	Util.Fire(self.Callback, self:GetState())
	for i = 1, #self.Clicked do Util.Fire(self.Clicked[i], self:GetState()) end
	Library:_FlagChanged(self)
end

function Keybind:_Release()
	-- only a key that was actually pressed here can be released (typing in chat is ignored)
	if self.Mode ~= "Hold" or not self.Held then return end
	self.Held = false
	self.State = false
	if self.Toggle then self.Toggle:Set(false) end
	Util.Fire(self.Callback, false)
	Library:_FlagChanged(self)
end

function Keybind:Serialize() return { Key = self.Value, Mode = self.Mode } end
function Keybind:Deserialize(v)
	if type(v) == "table" then
		self:Set(v.Key or v[1], v.Mode or v[2])
	elseif type(v) == "string" then
		self:SetKey(v)
	end
end

------------------------------------------------------------------------
-- Colour picker
------------------------------------------------------------------------

local function NewColorPicker(container, flag, opts)
	local e = Element.new("ColorPicker", container, flag, opts)
	local c = opts.Default or opts.Color or opts.Value or Color3.new(1, 1, 1)
	if type(c) == "string" then c = Util.FromHex(c) or Color3.new(1, 1, 1) end
	e.Value = c
	e.Transparency = opts.Transparency
	e.H, e.S, e.V = c:ToHSV()
	return e
end

function ColorPicker:_Build(parent, order)
	local sw = Util.Create("TextButton", {
		Name = "Swatch", Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(28, 18), BackgroundColor3 = self.Value,
		LayoutOrder = order, Parent = parent,
	})
	Util.Corner(sw, 4)
	Util.Stroke(sw, "BorderStrong")
	self.Swatch = sw
	local cp = self
	sw.MouseButton1Click:Connect(function()
		if cp.Disabled then return end
		if cp.Popup and cp.Popup.Open then cp.Popup:Close() else cp:Open() end
	end)
	self:Refresh(true)
end

function Container:AddColorPicker(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = NewColorPicker(self, flag, opts)
	self:_Row(e, false)
	e:_Build(e.Right, 10)
	e:_Register()
	return e
end
Container.AddColorpicker = Container.AddColorPicker
Container.CreateColorPicker = Container.AddColorPicker

function Element:AddColorPicker(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = NewColorPicker(self.Container, flag, opts)
	if not Util.HasTitle(opts) then e.Title = self.Title end
	e.Owner = self
	e:_Build(self.Right, 4)
	e:_Register()
	return self
end
Element.AddColorpicker = Element.AddColorPicker

function ColorPicker:Refresh(instant)
	if self.Swatch then
		self.Swatch.BackgroundColor3 = self.Value
		self.Swatch.BackgroundTransparency = self.Transparency or 0
	end
	local p = self.Parts
	if p and self.Popup and self.Popup.Open then
		p.SV.BackgroundColor3 = Color3.fromHSV(self.H, 1, 1)
		p.SVCursor.Position = UDim2.fromScale(self.S, 1 - self.V)
		p.HueCursor.Position = UDim2.fromScale(0.5, self.H)
		if p.Alpha then
			p.Alpha.BackgroundColor3 = self.Value
			p.AlphaCursor.Position = UDim2.fromScale(1 - (self.Transparency or 0), 0.5)
		end
		if not p.Hex:IsFocused() then p.Hex.Text = "#" .. Util.ToHex(self.Value) end
		p.Preview.BackgroundColor3 = self.Value
		p.Preview.BackgroundTransparency = self.Transparency or 0
	end
end

function ColorPicker:_FromHSV(silent)
	self.Value = Color3.fromHSV(self.H, self.S, self.V)
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(self.Value, self.Transparency)
	end
end

function ColorPicker:Set(color, transparency, silent)
	if type(color) == "string" then color = Util.FromHex(color) end
	if typeof(color) ~= "Color3" then return end
	self.Value = color
	if transparency ~= nil and self.Transparency ~= nil then self.Transparency = transparency end
	self.H, self.S, self.V = color:ToHSV()
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(self.Value, self.Transparency)
	end
end
ColorPicker.SetValueRGB = ColorPicker.Set

function ColorPicker:Open()
	local hasAlpha = self.Transparency ~= nil
	local popup = Library:_Popup(self.Swatch, 236, "Right")
	self.Popup = popup
	local cp = self
	local body = popup.Body
	local pad = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = body })
	Util.Padding(pad, 10, 10, 10, 10)
	local p = {}
	self.Parts = p

	local sv = Util.Create("TextButton", { Name = "SV", Text = "", AutoButtonColor = false, Size = UDim2.new(1, -24, 0, 140), BackgroundColor3 = Color3.fromHSV(self.H, 1, 1), Parent = pad })
	Util.Corner(sv, 5)
	local white = Util.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv })
	Util.Corner(white, 5)
	Util.Create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local black = Util.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv })
	Util.Corner(black, 5)
	Util.Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
	p.SVCursor = Util.Create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 3, Parent = sv })
	Util.Corner(p.SVCursor, 5)
	Util.Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Parent = p.SVCursor })
	p.SV = sv

	local hue = Util.Create("TextButton", { Name = "Hue", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 12, 0, 140), BackgroundColor3 = Color3.new(1, 1, 1), Parent = pad })
	Util.Corner(hue, 4)
	local keys = {}
	for i = 0, 6 do
		keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1))
	end
	Util.Create("UIGradient", { Rotation = 90, Color = ColorSequence.new(keys), Parent = hue })
	p.HueCursor = Util.Create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 4), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = hue })
	Util.Corner(p.HueCursor, 2)
	Util.Create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.6, Parent = p.HueCursor })

	local y = 150
	if hasAlpha then
		local alpha = Util.Create("TextButton", { Name = "Alpha", Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = self.Value, Parent = pad })
		Util.Corner(alpha, 4)
		Util.Stroke(alpha, "Border")
		Util.Create("UIGradient", { Transparency = NumberSequence.new(1, 0), Parent = alpha })
		p.AlphaCursor = Util.Create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 4, 1, 4), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = alpha })
		Util.Corner(p.AlphaCursor, 2)
		Util.Create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.6, Parent = p.AlphaCursor })
		p.Alpha = alpha
		y = y + 22
		alpha.InputBegan:Connect(function(input)
			if not Util.IsPress(input) then return end
			Util.Drag(input, function(pos)
				local a = Util.Clamp((pos.X - alpha.AbsolutePosition.X) / alpha.AbsoluteSize.X, 0, 1)
				cp.Transparency = math.floor((1 - a) * 100 + 0.5) / 100
				cp:_FromHSV()
			end)
		end)
	end

	local bottom = Util.Create("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 28), Parent = pad })
	p.Preview = Util.Create("Frame", { Size = UDim2.fromOffset(28, 28), BackgroundColor3 = self.Value, Parent = bottom })
	Util.Corner(p.Preview, 5)
	Util.Stroke(p.Preview, "BorderStrong")
	local hexField = Util.Create("Frame", { Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -36 - 64, 1, 0), Theme = { BackgroundColor3 = "Control" }, Parent = bottom })
	Util.Corner(hexField, 5)
	local hexStroke = Util.Stroke(hexField, "Border")
	p.Hex = Util.Create("TextBox", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Text = "", ClearTextOnFocus = false,
		TextSize = 12, FontFace = Fonts.Mono, TextXAlignment = Enum.TextXAlignment.Left, Theme = { TextColor3 = "Text" }, Parent = hexField,
	})
	p.Hex.Focused:Connect(function() Theme.Tween(hexStroke, { Color = "Accent" }, Motion.Fast) end)
	p.Hex.FocusLost:Connect(function()
		Theme.Tween(hexStroke, { Color = "Border" }, Motion.Fast)
		local c = Util.FromHex(p.Hex.Text)
		if c then cp:Set(c) else cp:Refresh() end
	end)
	local function smallButton(icon, x, tip, fn)
		local b = Util.Create("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 0), Size = UDim2.fromOffset(28, 28), Theme = { BackgroundColor3 = "Control" }, Parent = bottom })
		Util.Corner(b, 5)
		local ic = Icons.new({ Parent = b, Icon = icon, Size = 16, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ColorKey = "TextSecondary" })
		b.MouseEnter:Connect(function() Theme.Tween(b, { BackgroundColor3 = "ControlHover" }, Motion.Fast) ic:SetColorKey("Text") end)
		b.MouseLeave:Connect(function() Theme.Tween(b, { BackgroundColor3 = "Control" }, Motion.Fast) ic:SetColorKey("TextSecondary") end)
		b.MouseButton1Click:Connect(fn)
		if Library._Tooltip then Library:_Tooltip(b, tip) end
	end
	smallButton("copy", -32, "Copy colour", function()
		Library.CopiedColor = { cp.Value, cp.Transparency }
		pcall(function() if setclipboard then setclipboard("#" .. Util.ToHex(cp.Value)) end end)
	end)
	smallButton("clipboard", 0, "Paste colour", function()
		local c = Library.CopiedColor
		if c then cp:Set(c[1], c[2]) end
	end)

	sv.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then return end
		Util.Drag(input, function(pos)
			cp.S = Util.Clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
			cp.V = 1 - Util.Clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
			cp:_FromHSV()
		end)
	end)
	hue.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then return end
		Util.Drag(input, function(pos)
			cp.H = Util.Clamp((pos.Y - hue.AbsolutePosition.Y) / hue.AbsoluteSize.Y, 0, 0.999)
			cp:_FromHSV()
		end)
	end)
	popup.OnClose = function() cp.Parts = nil end
	popup:Place(y + 28 + 20)
	self:Refresh(true)
	popup:Show()
end

function ColorPicker:Serialize()
	return { Hex = Util.ToHex(self.Value), Alpha = self.Transparency }
end

function ColorPicker:Deserialize(v)
	if type(v) == "table" and v.Hex then
		self:Set(Util.FromHex(v.Hex), v.Alpha)
	elseif type(v) == "string" then
		self:Set(Util.FromHex(v))
	end
end

------------------------------------------------------------------------
-- Text elements
------------------------------------------------------------------------

function Container:AddLabel(text, opts)
	if type(text) == "table" then
		opts = text
		text = Util.Title(opts)
	end
	opts = opts or {}
	opts.Title = text
	local e = Element.new("Label", self, nil, opts)
	self:_Row(e, false)
	e.Row.Name = "Label"
	local t = e.TitleLabel
	Theme.Bind(t, { FontFace = Fonts.Binders.Regular })
	t.TextWrapped = true
	t.TextTruncate = Enum.TextTruncate.None
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.Size = UDim2.new(1, 0, 0, 16)
	t.RichText = opts.RichText ~= false
	if typeof(opts.Color) == "Color3" then
		Theme.Unbind(t, "TextColor3")
		t.TextColor3 = opts.Color
	else
		Theme.Bind(t, { TextColor3 = opts.Color or "TextSecondary" })
	end
	e:_Register()
	return e
end
Container.CreateLabel = Container.AddLabel

function Label:Set(text)
	self:SetTitle(text)
end

function Container:AddParagraph(opts, content)
	if type(opts) == "string" then opts = { Title = opts, Content = content } end
	opts = opts or {}
	local e = Element.new("Paragraph", self, nil, opts)
	local row = Util.Create("Frame", { Name = "Paragraph", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_Order(), Parent = self.Holder })
	Util.Padding(row, 6, 0, 8, 0)
	Util.List(row, 4)
	e.TitleLabel = Util.Label({ Text = e.Title, TextSize = 13, Size = UDim2.new(1, 0, 0, 16), TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Visible = e.Title ~= "", Parent = row })
	e.Content = opts.Content or opts.Body or ""
	e.ContentLabel = Util.Label({
		Text = e.Content, TextSize = 12, FontFace = Fonts.Regular, RichText = true, TextWrapped = true, Theme = { TextColor3 = "TextSecondary" },
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Parent = row,
	})
	e.Row = row
	e:_Register(string.lower(e.Title .. " " .. e.Content))
	return e
end
Container.CreateParagraph = Container.AddParagraph

function Paragraph:Set(opts)
	if type(opts) == "string" then opts = { Content = opts } end
	if opts.Title then
		self.Title = opts.Title
		self.TitleLabel.Text = opts.Title
		self.TitleLabel.Visible = opts.Title ~= ""
	end
	if opts.Content then
		self.Content = opts.Content
		self.ContentLabel.Text = opts.Content
	end
end

function Paragraph:SetContent(text)
	self:Set({ Content = text })
end

function Container:AddDivider(text)
	local row = Util.Create("Frame", { Name = "Divider", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, text and 28 or 13), LayoutOrder = self:_Order(), Parent = self.Holder })
	Util.Create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), Theme = { BackgroundColor3 = "Border" }, Parent = row })
	if text then
		local l = Util.Label({
			Text = text, TextSize = 12, FontFace = Fonts.Medium, Theme = { TextColor3 = "TextMuted", BackgroundColor3 = "Surface" },
			BackgroundTransparency = 0, Size = UDim2.new(0, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.X,
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Parent = row,
		})
		Util.Padding(l, 0, 8, 0, 0)
	end
	return row
end
Container.AddSeparator = Container.AddDivider

function Container:AddSpace(height)
	return Util.Create("Frame", { Name = "Space", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height or 8), LayoutOrder = self:_Order(), Parent = self.Holder })
end
Container.AddBlank = Container.AddSpace

function Container:AddImage(opts)
	if type(opts) == "string" then opts = { Image = opts } end
	opts = opts or {}
	local e = Element.new("Image", self, nil, opts)
	local img = Util.Create("ImageLabel", {
		Name = "Image", Size = UDim2.new(1, 0, 0, opts.Height or 120), Image = opts.Image or "", ScaleType = opts.ScaleType or Enum.ScaleType.Crop,
		Theme = { BackgroundColor3 = "Slot" }, LayoutOrder = self:_Order(), Parent = self.Holder,
	})
	Util.Corner(img, 6)
	e.Row = img
	e.Image = img
	function e:Set(image) img.Image = image end
	return e
end

------------------------------------------------------------------------
-- Swatches: a row of preset colours; a ring slides to the chosen one
------------------------------------------------------------------------

function Container:AddSwatches(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Swatches", self, flag, opts)
	local size = opts.Size or 22
	e.Colors = {}
	for i, c in ipairs(opts.Colors or {}) do
		e.Colors[i] = type(c) == "string" and Util.FromHex(c) or c
	end
	local row = self:_Stack(e)
	local holder = Util.Create("Frame", { Name = "Swatches", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Parent = row })
	local grid = Util.Create("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = holder })
	Util.Padding(grid, 3, 3, 3, 3)
	Util.Create("UIGridLayout", { CellSize = UDim2.fromOffset(size, size), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	e.Ring = Util.Create("Frame", { Name = "Ring", BackgroundTransparency = 1, Size = UDim2.fromOffset(size + 6, size + 6), Visible = false, ZIndex = 2, Parent = holder })
	Util.Corner(e.Ring, 8)
	Util.Stroke(e.Ring, "Text", 0, 2)
	e.Buttons = {}
	for i, c in ipairs(e.Colors) do
		local b = Util.Create("TextButton", { Name = Util.ToHex(c), Text = "", AutoButtonColor = false, BackgroundColor3 = c, LayoutOrder = i, Parent = grid })
		Util.Corner(b, 6)
		Util.Stroke(b, "Border") -- keeps a near-white or near-black swatch visible on any theme
		local scale = Util.Create("UIScale", { Parent = b })
		b.MouseEnter:Connect(function() Motion.Tween(scale, { Scale = 1.1 }, Motion.Fast) end)
		b.MouseLeave:Connect(function() Motion.Tween(scale, { Scale = 1 }, Motion.Fast) end)
		b.MouseButton1Click:Connect(function()
			if not e.Disabled then e:Set(c) end
		end)
		e.Buttons[i] = b
	end
	e.Value = opts.Default and (type(opts.Default) == "string" and Util.FromHex(opts.Default) or opts.Default) or nil
	holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() e:_PlaceRing(true) end)
	e.Control = holder
	e:_PlaceRing(true)
	e:_Register()
	return e
end

function Swatches:_Index(color)
	if typeof(color) ~= "Color3" then return nil end
	local hex = Util.ToHex(color)
	for i = 1, #self.Colors do
		if Util.ToHex(self.Colors[i]) == hex then return i end
	end
	return nil
end

function Swatches:_PlaceRing(instant)
	local i = self:_Index(self.Value)
	local b = i and self.Buttons[i]
	if not b then
		self.Ring.Visible = false
		return
	end
	if b.AbsoluteSize.X <= 0 then return end -- not laid out yet; the size signal places it later
	local s = Library.Scale
	local rel = (b.AbsolutePosition - self.Control.AbsolutePosition) / s
	local target = UDim2.fromOffset(rel.X - 3, rel.Y - 3)
	local wasHidden = not self.Ring.Visible
	self.Ring.Visible = true
	Motion.Tween(self.Ring, { Position = target }, (instant or wasHidden) and 0 or Motion.Base)
end

-- color: Color3 or hex. A colour outside the row hides the ring.
function Swatches:Set(color, silent)
	if type(color) == "string" then color = Util.FromHex(color) end
	if typeof(color) ~= "Color3" then return end
	self.Value = color
	self:_PlaceRing(false)
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(color)
	end
end

function Swatches:Serialize() return self.Value and Util.ToHex(self.Value) or nil end
function Swatches:Deserialize(v)
	if v ~= nil then self:Set(v) end
end

------------------------------------------------------------------------
-- Progress
------------------------------------------------------------------------

function Container:AddProgress(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Progress", self, flag, opts)
	e.Max = opts.Max or 100
	e.Value = opts.Default or opts.Value or 0
	e.Save = false
	local row, top = self:_Stack(e, 80)
	e.ValueLabel = Util.Label({ Text = "", TextSize = 12, FontFace = Fonts.Mono, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 80, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, Theme = { TextColor3 = "TextSecondary" }, Parent = top })
	local bar = Util.Create("Frame", { Name = "Bar", Size = UDim2.new(1, 0, 0, 6), Theme = { BackgroundColor3 = "Control" }, LayoutOrder = 3, Parent = row })
	Util.Corner(bar, 3)
	e.Fill = Util.Create("Frame", { Size = UDim2.new(0, 0, 1, 0), Theme = { BackgroundColor3 = opts.Color or "Accent" }, Parent = bar })
	Util.Corner(e.Fill, 3)
	e:Refresh(true)
	e:_Register()
	return e
end

function Progress:Refresh(instant)
	local a = Util.Clamp(self.Value / math.max(self.Max, 1e-9), 0, 1)
	Motion.Tween(self.Fill, { Size = UDim2.new(a, 0, 1, 0) }, instant and 0 or Motion.Slow)
	local fmt = self.Options.Format
	if type(fmt) == "function" then
		self.ValueLabel.Text = fmt(self.Value, self.Max)
	else
		self.ValueLabel.Text = math.floor(a * 100 + 0.5) .. "%"
	end
end

function Progress:Set(value, max)
	if max then self.Max = max end
	self.Value = value
	self:Refresh()
end

------------------------------------------------------------------------
-- Item slots: an inventory grid of pixel sprites
------------------------------------------------------------------------

local function NormalizeItem(item)
	if type(item) == "string" then
		return { Icon = item, Title = item, Value = item }
	end
	item.Value = item.Value or item.Title or item.Name or item.Icon
	item.Title = item.Title or item.Name or tostring(item.Value)
	item.Icon = item.Icon or item.Title
	return item
end

function Container:AddItemSlots(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("ItemSlots", self, flag, opts)
	e.Multi = opts.Multi == true
	e.SlotSize = opts.SlotSize or 44
	e.Value = e.Multi and {} or nil
	local row = Util.Create("Frame", { Name = "ItemSlots", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_Order(), Parent = self.Holder })
	Util.Padding(row, 6, 0, 8, 0)
	Util.List(row, 8)
	if e.Title ~= "" then
		e.TitleLabel = Util.Label({ Text = e.Title, TextSize = 13, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1, Parent = row })
	end
	e.Grid = Util.Create("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = row })
	Util.Create("UIGridLayout", { CellSize = UDim2.fromOffset(e.SlotSize, e.SlotSize), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = e.Grid })
	e.Row = row
	e:SetItems(opts.Items or {})
	local default = opts.Default
	if default ~= nil then
		if e.Multi then
			if type(default) ~= "table" then default = { default } end
			for i = 1, #default do e.Value[default[i]] = true end
		else
			e.Value = default
		end
	end
	e:Refresh(true)
	local names = {}
	for i = 1, #e.Items do names[#names + 1] = e.Items[i].Title end
	e:_Register(string.lower(e.Title .. " " .. table.concat(names, " ")))
	return e
end
Container.AddInventory = Container.AddItemSlots

function ItemSlots:SetItems(items)
	for i = 1, #(self.Slots or {}) do
		self.Slots[i].Button:Destroy()
	end
	self.Items = {}
	self.Slots = {}
	local sprite = self.SlotSize >= 40 and 32 or 16
	for i = 1, #items do
		local item = NormalizeItem(items[i])
		self.Items[i] = item
		local b = Util.Create("TextButton", { Name = item.Title, Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Slot" }, LayoutOrder = i, Parent = self.Grid })
		Util.Corner(b, 6)
		local stroke = Util.Stroke(b, "Border")
		local slot = { Button = b, Stroke = stroke, Item = item }
		local function draw()
			if b.Parent then
				slot.Icon = Icons.new({ Parent = b, Icon = item.Icon, Size = sprite, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ColorKey = self:IsSelected(item.Value) and "Accent" or "TextSecondary" })
			end
		end
		if self.Tab and self.Tab._WhenShown then
			self.Tab:_WhenShown(draw)
		else
			draw()
		end
		local count
		if item.Count ~= nil then
			count = Util.Label({
				Text = tostring(item.Count), TextSize = 12, FontFace = Fonts.MonoMedium, AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -3, 1, -1), Size = UDim2.fromOffset(30, 14), TextXAlignment = Enum.TextXAlignment.Right,
				TextStrokeTransparency = 0.3, Theme = { TextColor3 = "Text", TextStrokeColor3 = "Background" }, ZIndex = 2, Parent = b,
			})
		end
		slot.Count = count
		self.Slots[i] = slot
		local el = self
		b.MouseEnter:Connect(function() Theme.Tween(b, { BackgroundColor3 = "ControlHover" }, Motion.Fast) end)
		b.MouseLeave:Connect(function() Theme.Tween(b, { BackgroundColor3 = el:IsSelected(item.Value) and "ControlHover" or "Slot" }, Motion.Fast) end)
		b.MouseButton1Click:Connect(function()
			if el.Disabled then return end
			if el.Multi then
				el.Value[item.Value] = not el.Value[item.Value] or nil
				el:Refresh()
				el:_Emit(el.Value, item)
			else
				if el.Value == item.Value then
					el:Set(nil, false, item)
				else
					el:Set(item.Value, false, item)
				end
			end
		end)
		if Library._Tooltip then
			Library:_Tooltip(b, item.Description and (item.Title .. "\n" .. item.Description) or item.Title)
		end
	end
	if self.Value ~= nil then self:Refresh(true) end
end

function ItemSlots:IsSelected(v)
	if self.Multi then return self.Value[v] == true end
	return self.Value == v
end

function ItemSlots:Refresh(instant)
	local d = instant and 0 or Motion.Fast
	for i = 1, #(self.Slots or {}) do
		local s = self.Slots[i]
		local on = self:IsSelected(s.Item.Value)
		Theme.Tween(s.Stroke, { Color = on and "Accent" or "Border" }, d)
		Theme.Tween(s.Button, { BackgroundColor3 = on and "ControlHover" or "Slot" }, d)
		if s.Icon then s.Icon:SetColorKey(on and "Accent" or "TextSecondary") end
	end
end

function ItemSlots:Set(value, silent, item)
	if self.Multi then
		local set = {}
		if type(value) == "table" then
			for k, v in pairs(value) do
				if type(k) == "number" then set[v] = true elseif v then set[k] = true end
			end
		end
		self.Value = set
	else
		self.Value = value
	end
	self:Refresh()
	if not silent then self:_Emit(self.Value, item) end
end

-- Shows only the slots whose title or value contains `text`. Returns how many are shown.
function ItemSlots:Filter(text)
	local q = string.lower(text or "")
	local shown = 0
	for i = 1, #(self.Slots or {}) do
		local item = self.Slots[i].Item
		local hay = string.lower(tostring(item.Title) .. " " .. tostring(item.Value))
		local on = q == "" or string.find(hay, q, 1, true) ~= nil
		self.Slots[i].Button.Visible = on
		if on then shown = shown + 1 end
	end
	return shown
end

function ItemSlots:SetCount(value, count)
	for i = 1, #self.Slots do
		local s = self.Slots[i]
		if s.Item.Value == value and s.Count then
			s.Count.Text = tostring(count)
			s.Item.Count = count
		end
	end
end

function ItemSlots:Serialize()
	if self.Multi then
		local out = {}
		for k, on in pairs(self.Value) do
			if on then out[#out + 1] = k end
		end
		return out
	end
	return self.Value
end

function ItemSlots:Deserialize(v)
	self:Set(v)
end

------------------------------------------------------------------------
-- Dependency boxes
------------------------------------------------------------------------

function Container:AddDependencyBox()
	local box = setmetatable({}, SectionClass)
	box.Tab = self.Tab
	box.Window = self.Window
	box.Library = Library
	box.Section = self.Section
	box.ItemCount = 0
	box.Holder = Util.Create("Frame", { Name = "Dependency", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_Order(), Parent = self.Holder })
	Util.List(box.Holder, 2)
	box.Dependencies = {}

	function box:SetupDependencies(deps)
		self.Dependencies = deps or {}
		self:Update()
		return self
	end

	function box:Update()
		local ok = true
		for i = 1, #self.Dependencies do
			local d = self.Dependencies[i]
			local el, want = d[1], d[2]
			if type(el) == "string" then el = Library.Flags[el] end
			if el then
				local v = el.Value
				if (el.Type == "Dropdown" or el.Type == "ItemSlots") and el.Multi then
					v = el.Value[want] and want or nil
				end
				if v ~= want then ok = false end
			end
		end
		self.Holder.Visible = ok and not self.UserHidden
	end

	Library.DependencyBoxes[#Library.DependencyBoxes + 1] = box
	return box
end

-- extras.lua
------------------------------------------------------------------------
-- Tooltips
------------------------------------------------------------------------

function Library:_Tooltip(gui, text)
	if not text or text == "" then return end
	local lib = self
	local token = 0
	gui.MouseEnter:Connect(function()
		token = token + 1
		local mine = token
		task.delay(0.45, function()
			if mine == token and gui.Parent then lib:_ShowTooltip(text) end
		end)
	end)
	gui.MouseLeave:Connect(function()
		token = token + 1
		lib:_HideTooltip()
	end)
end

function Library:_PlaceTooltip()
	local tip = self.TooltipFrame
	if not tip then return end
	local m = Util.ToLocal(self.Overlay, Util.Pointer()) / self.Scale
	local vp = self.Overlay.AbsoluteSize / self.Scale
	local size = tip.AbsoluteSize / self.Scale
	local x = m.X + 14
	local y = m.Y + 18
	if x + size.X > vp.X - 8 then x = m.X - size.X - 10 end
	if y + size.Y > vp.Y - 8 then y = m.Y - size.Y - 10 end
	tip.Position = UDim2.fromOffset(x, y)
end

function Library:_ShowTooltip(text)
	self:_Root()
	if not self.TooltipFrame then
		local tip = Util.Create("Frame", {
			Name = "Tooltip", Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, Theme = { BackgroundColor3 = "Control" },
			ZIndex = 100, Visible = false, Parent = self.Overlay,
		})
		Util.Corner(tip, 6)
		Util.Stroke(tip, "BorderStrong")
		Util.Padding(tip, 6, 9, 6, 9)
		self.TooltipLabel = Util.Label({
			Text = "", TextSize = 12, FontFace = Fonts.Regular, Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY,
			TextWrapped = true, ZIndex = 101, Parent = tip,
		})
		Util.Create("UISizeConstraint", { MaxSize = Vector2.new(240, 400), Parent = self.TooltipLabel })
		self.TooltipFrame = tip
	end
	self.TooltipLabel.Text = text
	local tip = self.TooltipFrame
	tip.Visible = true
	self:_PlaceTooltip()
	tip.BackgroundTransparency = 1
	self.TooltipLabel.TextTransparency = 1
	tip:FindFirstChildOfClass("UIStroke").Transparency = 1
	Motion.Tween(tip, { BackgroundTransparency = 0 }, Motion.Fast)
	Motion.Tween(self.TooltipLabel, { TextTransparency = 0 }, Motion.Fast)
	Motion.Tween(tip:FindFirstChildOfClass("UIStroke"), { Transparency = 0 }, Motion.Fast)
	if not self.TooltipConn then
		self.TooltipConn = UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement then self:_PlaceTooltip() end
		end)
	end
end

function Library:_HideTooltip()
	if self.TooltipFrame then self.TooltipFrame.Visible = false end
	if self.TooltipConn then
		self.TooltipConn:Disconnect()
		self.TooltipConn = nil
	end
end

------------------------------------------------------------------------
-- Notifications
------------------------------------------------------------------------

local NotifyIcons = { Info = "info", Success = "success", Warning = "warning", Error = "error", Danger = "error" }
local NotifyColors = { Info = "Accent", Success = "Success", Warning = "Warning", Error = "Danger", Danger = "Danger" }

function Library:Notify(opts, content, duration)
	if type(opts) == "string" then opts = { Title = opts, Content = content, Duration = duration } end
	opts = opts or {}
	local gui = self:_Root()
	if not self.ToastHolder or not self.ToastHolder.Parent then
		local h = Util.Create("Frame", {
			Name = "Toasts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
			Size = UDim2.new(0, 320, 1, -32), ZIndex = 60, Parent = gui,
		})
		self.ToastScale = Util.Create("UIScale", { Scale = self.Scale, Parent = h })
		Util.List(h, 8, false, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
		self.ToastHolder = h
		self.Toasts = {}
	end
	self.ToastCount = (self.ToastCount or 0) + 1
	local kind = opts.Type or opts.Kind or "Info"
	local iconName = opts.Icon or opts.Image or NotifyIcons[kind] or "info"
	if iconName == "auto" then iconName = Icons.Resolve(Util.Title(opts)) or NotifyIcons[kind] end
	local canvas = self.UseCanvasGroup

	local slot = Util.Create("Frame", { Name = "Toast", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self.ToastCount, Parent = self.ToastHolder })
	local card = Util.Create(canvas and "CanvasGroup" or "Frame", { Name = "Card", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = slot })
	Util.Padding(card, 1, 1, 1, 1)
	local body = Util.Create("Frame", { Name = "Body", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Theme = { BackgroundColor3 = "Surface" }, Parent = card })
	Util.Corner(body, 10)
	Util.Stroke(body, "BorderStrong")
	Util.Padding(body, 12, 12, 12, 12)
	-- a small tile tinted with the notice's colour, so the type reads before the words
	local tone = NotifyColors[kind] or "Accent"
	local iconSlot = Util.Create("Frame", { Name = "Slot", Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 0.86, Theme = { BackgroundColor3 = tone }, Parent = body })
	Util.Corner(iconSlot, 8)
	Icons.new({ Parent = iconSlot, Icon = iconName, Size = 16, Style = opts.IconStyle or "Mono", ColorKey = tone, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	local text = Util.Create("Frame", { Name = "Text", BackgroundTransparency = 1, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -44 - 22, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = body })
	Util.List(text, 3)
	local titleLabel = Util.Label({ Text = Util.Title(opts, "Notice"), TextSize = 13, Size = UDim2.new(1, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 1, Parent = text })
	local contentLabel = Util.Label({
		Text = opts.Content or opts.Description or "", TextSize = 12, FontFace = Fonts.Regular, RichText = true, TextWrapped = true,
		Theme = { TextColor3 = "TextSecondary" }, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2, Visible = (opts.Content or opts.Description or "") ~= "", Parent = text,
	})
	if opts.SubContent then
		Util.Label({ Text = opts.SubContent, TextSize = 12, FontFace = Fonts.Mono, TextWrapped = true, Theme = { TextColor3 = "TextMuted" }, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Parent = text })
	end
	local close = Util.Create("TextButton", { Name = "Close", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -2), Size = UDim2.fromOffset(20, 20), Parent = body })
	local closeIcon = Icons.new({ Parent = close, Icon = "close", Size = 16, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ColorKey = "TextMuted" })
	close.MouseEnter:Connect(function() closeIcon:SetColorKey("Text") end)
	close.MouseLeave:Connect(function() closeIcon:SetColorKey("TextMuted") end)

	local dur = opts.Duration or opts.Time or 5
	local timed = dur ~= false and dur ~= math.huge and tonumber(dur) ~= nil
	local fill
	if timed then
		Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 8, Parent = text })
		local bar = Util.Create("Frame", { Name = "Timer", Size = UDim2.new(1, 0, 0, 2), Theme = { BackgroundColor3 = "Control" }, LayoutOrder = 9, Parent = text })
		Util.Corner(bar, 1)
		fill = Util.Create("Frame", { Size = UDim2.fromScale(1, 1), Theme = { BackgroundColor3 = NotifyColors[kind] or "Accent" }, Parent = bar })
		Util.Corner(fill, 1)
	end

	local toast = { Slot = slot, Closed = false }
	local lib = self
	function toast:Dismiss()
		if self.Closed then return end
		self.Closed = true
		for i = #lib.Toasts, 1, -1 do
			if lib.Toasts[i] == self then table.remove(lib.Toasts, i) end
		end
		local d = Motion.Offset(16)
		if canvas then Motion.Tween(card, { GroupTransparency = 1 }, Motion.Fast) end
		Motion.Tween(card, { Position = UDim2.fromOffset(d, 0) }, Motion.Fast)
		task.delay(Motion.Fast, function()
			if not slot.Parent then return end
			slot.AutomaticSize = Enum.AutomaticSize.None
			slot.Size = UDim2.new(1, 0, 0, slot.AbsoluteSize.Y / lib.Scale)
			card.Visible = false
			Motion.Tween(slot, { Size = UDim2.new(1, 0, 0, 0) }, Motion.Base)
			task.delay(Motion.Base + 0.02, function()
				slot:Destroy()
				Theme.Prune()
			end)
		end)
		Util.Fire(opts.OnClose)
	end
	function toast:SetContent(t)
		contentLabel.Text = t or ""
		contentLabel.Visible = (t or "") ~= ""
	end
	function toast:SetTitle(t)
		titleLabel.Text = t or ""
	end
	close.MouseButton1Click:Connect(function() toast:Dismiss() end)

	local d = Motion.Offset(24)
	card.Position = UDim2.fromOffset(d, 0)
	if canvas then
		card.GroupTransparency = 1
		Motion.Tween(card, { GroupTransparency = 0 }, Motion.Slow)
	end
	Motion.Tween(card, { Position = UDim2.new() }, Motion.Slow)
	if timed then
		Motion.Tween(fill, { Size = UDim2.fromScale(0, 1) }, dur, Enum.EasingStyle.Linear)
		task.delay(dur, function() toast:Dismiss() end)
	end

	self.Toasts[#self.Toasts + 1] = toast
	while #self.Toasts > (self.MaxToasts or 5) do
		self.Toasts[1]:Dismiss()
	end
	return toast
end
Library.Notification = Library.Notify

------------------------------------------------------------------------
-- Dialogs
------------------------------------------------------------------------

function WindowClass:Dialog(opts)
	opts = opts or {}
	local lib = self.Library
	if lib.OpenDialog then lib.OpenDialog:Close() end
	if not self.Visible then self:SetVisible(true) end
	local root = self.Root
	local shade = Util.Create("TextButton", {
		Name = "Shade", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1, ZIndex = 40, Parent = root,
	})
	Util.Corner(shade, 10)
	local box = Util.Create("Frame", {
		Name = "Dialog", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(opts.Width or 340, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Theme = { BackgroundColor3 = "Surface" }, ZIndex = 41, Parent = root,
	})
	Util.Corner(box, 10)
	Util.Stroke(box, "BorderStrong")
	Util.Padding(box, 20, 20, 20, 20)
	Util.List(box, 14)
	local scale = Util.Create("UIScale", { Scale = 0.96, Parent = box })

	local head = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 1, Parent = box })
	local x = 0
	if opts.Icon ~= false then
		-- Danger dialogs get a red tile; everything else the accent
		local tone = opts.Tone
		if not tone then
			tone = "Accent"
			for i = 1, #(opts.Buttons or {}) do
				if opts.Buttons[i].Style == "Danger" then tone = "Danger" end
			end
		end
		local slotF = Util.Create("Frame", { Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 0.86, Theme = { BackgroundColor3 = tone }, Parent = head })
		Util.Corner(slotF, 8)
		Icons.new({ Parent = slotF, Icon = opts.Icon or "question", Size = 16, ColorKey = tone, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		x = 48
	end
	Util.Label({ Text = Util.Title(opts, "Are you sure?"), TextSize = 16, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x, 1, 0), TextWrapped = true, Parent = head })
	if opts.Content then
		Util.Label({
			Text = opts.Content, TextSize = 13, FontFace = Fonts.Regular, RichText = true, TextWrapped = true, Theme = { TextColor3 = "TextSecondary" },
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = box,
		})
	end
	local row = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 3, Parent = box })
	Util.List(row, 8, true, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local dialog = { Open = true }
	function dialog:Close()
		if not self.Open then return end
		self.Open = false
		if lib.OpenDialog == self then lib.OpenDialog = nil end
		Motion.Tween(shade, { BackgroundTransparency = 1 }, Motion.Fast)
		Motion.Tween(scale, { Scale = 0.96 }, Motion.Fast)
		box.Visible = false
		task.delay(Motion.Fast + 0.02, function()
			shade:Destroy()
			box:Destroy()
			Theme.Prune()
		end)
	end
	shade.MouseButton1Click:Connect(function()
		if opts.Dismissable ~= false then dialog:Close() end
	end)

	local buttons = opts.Buttons or { { Title = "OK" } }
	for i = 1, #buttons do
		local b = buttons[i]
		local style = b.Style or (i == #buttons and "Primary" or "Secondary")
		local holder = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Parent = row })
		Util.Create("UISizeConstraint", { MinSize = Vector2.new(84, 32), Parent = holder })
		local btn = Util.Create("TextButton", {
			Text = Util.Title(b, "OK"), AutoButtonColor = false, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
			TextSize = 13, FontFace = Fonts.Medium, Parent = holder,
		})
		Util.Create("UISizeConstraint", { MinSize = Vector2.new(84, 32), Parent = btn })
		Util.Padding(btn, 0, 14, 0, 14)
		Util.Corner(btn, 6)
		local def = ButtonStyles[style] or ButtonStyles.Secondary
		Theme.Bind(btn, { BackgroundColor3 = def.Bg, TextColor3 = def.Text })
		local stroke = Util.Stroke(btn, def.Stroke)
		btn.MouseEnter:Connect(function()
			if def.Bg == "Accent" then Motion.Tween(btn, { BackgroundTransparency = 0.12 }, Motion.Fast) else Theme.Tween(btn, { BackgroundColor3 = def.Hover }, Motion.Fast) end
			if style == "Danger" then Theme.Tween(stroke, { Color = "Danger" }, Motion.Fast) end
		end)
		btn.MouseLeave:Connect(function()
			Motion.Tween(btn, { BackgroundTransparency = 0 }, Motion.Fast)
			Theme.Tween(btn, { BackgroundColor3 = def.Bg }, Motion.Fast)
			Theme.Tween(stroke, { Color = def.Stroke }, Motion.Fast)
		end)
		btn.MouseButton1Click:Connect(function()
			dialog:Close()
			Util.Fire(b.Callback)
		end)
	end

	Motion.Tween(shade, { BackgroundTransparency = 0.45 }, Motion.Base)
	Motion.Tween(scale, { Scale = 1 }, Motion.Slow)
	lib.OpenDialog = dialog
	return dialog
end

function Library:Dialog(opts)
	local w = self.MainWindow
	if w then return w:Dialog(opts) end
end

------------------------------------------------------------------------
-- Watermark and keybind list
------------------------------------------------------------------------

local function MakeDraggable(handle, frame)
	handle.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then return end
		local start = Util.Pointer(input)
		local startPos = frame.Position
		Util.Drag(input, function(pos)
			local d = (pos - start) / Library.Scale
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end)
	end)
end

local function TopInset()
	local ok, inset = pcall(function() return GuiService:GetGuiInset() end)
	return ok and inset.Y or 36
end

function Library:SetWatermark(text)
	self:_Root()
	if not self.Watermark then
		local w = Util.Create("Frame", {
			Name = "Watermark", Position = UDim2.fromOffset(16, (TopInset() + 10) / self.Scale), Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X, Theme = { BackgroundColor3 = "Surface" }, ZIndex = 40, Parent = self.Overlay,
		})
		Util.Corner(w, 6)
		Util.Stroke(w, "Border")
		Util.Padding(w, 0, 10, 0, 8)
		Util.List(w, 8, true, nil, Enum.VerticalAlignment.Center)
		local emblem = self.MainWindow and self.MainWindow.Emblem and self.MainWindow.Emblem.Name or "gem"
		self.WatermarkIcon = Icons.new({ Parent = w, Icon = emblem, Size = 16, ColorKey = "Accent", LayoutOrder = 1 })
		self.WatermarkLabel = Util.Label({ Text = "", TextSize = 12, FontFace = Fonts.Mono, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2, Parent = w })
		MakeDraggable(w, w)
		self.Watermark = w
		local frames, elapsed = 0, 0
		self.WatermarkConn = Util.Connect(RunService.Heartbeat, function(dt)
			frames = frames + 1
			elapsed = elapsed + dt
			if elapsed >= 0.5 then
				self.FPS = math.floor(frames / elapsed + 0.5)
				frames, elapsed = 0, 0
				if self.Watermark.Visible then self:_UpdateWatermark() end
			end
		end)
	end
	self.WatermarkText = text or self.Name
	self.Watermark.Visible = true
	self:_UpdateWatermark()
end

function Library:_UpdateWatermark()
	local text = self.WatermarkText or ""
	if string.find(text, "{", 1, true) then
		local ping = "0"
		pcall(function()
			ping = tostring(math.floor(GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5))
		end)
		text = string.gsub(text, "{fps}", tostring(self.FPS or 60))
		text = string.gsub(text, "{ping}", ping)
		text = string.gsub(text, "{time}", os.date("%H:%M:%S"))
		text = string.gsub(text, "{user}", LocalPlayer and LocalPlayer.Name or "")
	end
	self.WatermarkLabel.Text = text
end

function Library:SetWatermarkVisibility(visible)
	if self.Watermark then self.Watermark.Visible = visible end
end

function Library:SetKeybindListVisibility(visible)
	self:_Root()
	if not self.KeybindFrame then
		local f = Util.Create("Frame", {
			Name = "Keybinds", Position = UDim2.fromOffset(16, (TopInset() + 50) / self.Scale), Size = UDim2.fromOffset(210, 0),
			AutomaticSize = Enum.AutomaticSize.Y, Theme = { BackgroundColor3 = "Surface" }, ZIndex = 40, Visible = false, Parent = self.Overlay,
		})
		Util.Corner(f, 8)
		Util.Stroke(f, "Border")
		Util.Padding(f, 10, 10, 10, 10)
		Util.List(f, 6)
		local head = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 0, Parent = f })
		Icons.new({ Parent = head, Icon = "keyboard", Size = 16, ColorKey = "TextMuted" })
		Util.Label({ Text = "Keybinds", TextSize = 12, Theme = { TextColor3 = "TextSecondary" }, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -24, 1, 0), Parent = head })
		self.KeybindRows = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = f })
		Util.List(self.KeybindRows, 4)
		MakeDraggable(f, f)
		self.KeybindFrame = f
		self.KeybindList = f
	end
	self.KeybindFrame.Visible = visible
	self:_UpdateKeybinds()
end

function Library:_UpdateKeybinds()
	if not self.KeybindFrame or not self.KeybindFrame.Visible then return end
	local rows = self.KeybindRows
	local kids = rows:GetChildren()
	for i = 1, #kids do
		if kids[i]:IsA("GuiObject") then kids[i]:Destroy() end
	end
	Theme.Prune()
	local n = 0
	for i = 1, #self.Keybinds do
		local kb = self.Keybinds[i]
		if kb.Value ~= "None" and not kb.HideFromList then
			n = n + 1
			local active = kb:GetState()
			local r = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = n, Parent = rows })
			local cap = Util.Label({
				Text = KeyNames[kb.Value] or kb.Value, TextSize = 11, FontFace = Fonts.MonoMedium, TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0,
				Theme = { BackgroundColor3 = "Control", TextColor3 = active and "Accent" or "TextMuted" }, Parent = r,
			})
			Util.Corner(cap, 4)
			Util.Padding(cap, 0, 5, 0, 5)
			Util.Create("UISizeConstraint", { MinSize = Vector2.new(24, 18), Parent = cap })
			Util.Label({
				Text = kb.Title ~= "" and kb.Title or (kb.Flag or "Keybind"), TextSize = 12, FontFace = Fonts.Regular,
				Theme = { TextColor3 = active and "Text" or "TextMuted" }, Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -36 - 50, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
			})
			Util.Label({
				Text = string.lower(kb.Mode), TextSize = 11, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" },
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 50, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right, Parent = r,
			})
		end
	end
	if n == 0 then
		Util.Label({ Text = "No keys bound", TextSize = 12, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextMuted" }, Size = UDim2.new(1, 0, 0, 18), Parent = rows })
	end
end

------------------------------------------------------------------------
-- Key input
------------------------------------------------------------------------

function Library:_OnInput(input, processed)
	local key = InputKey(input)
	if not key then return end
	if self.Listening then
		local kb = self.Listening
		self.Listening = nil
		if key == "Escape" then
			kb:Refresh()
		else
			if key == "Backspace" or key == "Delete" then key = "None" end
			kb:SetKey(key)
		end
		return
	end
	if key == "Escape" then
		if #self.Popups > 0 then
			self:ClosePopups()
			return
		end
		if self.OpenDialog then
			self.OpenDialog:Close()
			return
		end
	end
	if UserInputService:GetFocusedTextBox() then return end
	for i = 1, #self.Windows do
		local w = self.Windows[i]
		if KeyName(w.ToggleKey) == key then w:Toggle() end
	end
	if processed then return end
	for i = 1, #self.Keybinds do
		local kb = self.Keybinds[i]
		if kb.Value == key then kb:_Press() end
	end
end

function Library:_OnInputEnded(input)
	local key = InputKey(input)
	if not key then return end
	for i = 1, #self.Keybinds do
		local kb = self.Keybinds[i]
		if kb.Mode == "Hold" and kb.Value == key then kb:_Release() end
	end
end

------------------------------------------------------------------------
-- Configs
------------------------------------------------------------------------

Library.MemoryConfigs = {}

local function HasFiles()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function CleanName(name)
	name = tostring(name or "")
	name = string.gsub(name, "[/\\:%*%?\"<>|]", "")
	name = string.gsub(name, "^%s+", "")
	name = string.gsub(name, "%s+$", "")
	return name
end

function Library:_EnsureFolders()
	if not HasFiles() then return end
	pcall(function()
		if isfolder and makefolder then
			if not isfolder(self.Folder) then makefolder(self.Folder) end
			if not isfolder(self.Folder .. "/configs") then makefolder(self.Folder .. "/configs") end
			if not isfolder(self.Folder .. "/themes") then makefolder(self.Folder .. "/themes") end
		end
	end)
end

-- Copies text where the executor allows it. Returns true when it did.
local function Clipboard(text)
	local fn = setclipboard or toclipboard
	if type(fn) ~= "function" then return false end
	return (pcall(fn, text))
end

-- Reads and decodes a JSON file (or the in-memory copy where there are no files).
function Library:_ReadJson(path, memory)
	local json = memory
	if HasFiles() then
		local ok, exists = pcall(isfile, path)
		if not ok or not exists then return nil end
		local read, content = pcall(readfile, path)
		if not read then return nil end
		json = content
	end
	if type(json) ~= "string" then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
	if ok then return data end
	return nil
end

function Library:_ConfigPath(name)
	return self.Folder .. "/configs/" .. name .. ".json"
end

-- Interface settings (theme, accent, font, scale, keys, overlays) are remembered on their
-- own (SaveInterface), so configs never carry them and loading one never changes them.
local function IsInterfaceFlag(flag)
	return string.sub(flag, 1, 8) == "Tessera_"
end

function Library:GetConfigData()
	local data = { version = 1, flags = {} }
	for flag, el in pairs(self.Flags) do
		if el.Save and el.Serialize and not IsInterfaceFlag(flag) then
			data.flags[flag] = { type = el.Type, value = el:Serialize() }
		end
	end
	return data
end

function Library:ApplyConfigData(data)
	if type(data) ~= "table" or type(data.flags) ~= "table" then return false, "Config file is damaged" end
	-- a new config replaces values still waiting for their elements
	self.PendingFlags = {}
	local order = {}
	for flag in pairs(data.flags) do
		if not IsInterfaceFlag(flag) then order[#order + 1] = flag end
	end
	table.sort(order)
	for i = 1, #order do
		local flag = order[i]
		local entry = data.flags[flag]
		local v = entry
		if type(entry) == "table" and entry.type ~= nil then v = entry.value end
		local el = self.Flags[flag]
		if el and el.Save and el.Deserialize then
			local ok, err = pcall(el.Deserialize, el, v)
			if not ok then warn("[Tessera] could not load " .. flag .. ": " .. tostring(err)) end
		elseif not el then
			-- applied when an element with this flag is created
			self.PendingFlags[flag] = v
		end
	end
	return true
end

function Library:SaveConfig(name)
	name = CleanName(name)
	if name == "" then return false, "Enter a config name" end
	if self.ConfigPresets[name] then return false, name .. " is a built-in preset, pick another name" end
	local ok, json = pcall(function() return HttpService:JSONEncode(self:GetConfigData()) end)
	if not ok then return false, tostring(json) end
	if HasFiles() then
		self:_EnsureFolders()
		local wrote, err = pcall(writefile, self:_ConfigPath(name), json)
		if not wrote then return false, tostring(err) end
		self:_IndexFile("configs", name, true)
	else
		self.MemoryConfigs[name] = json
	end
	return true
end

-- Executors without listfiles cannot list a folder, so saved names are also kept in an index file.
function Library:_ReadIndex(kind)
	local names = {}
	local path = self.Folder .. "/" .. kind .. "/index.txt"
	local ok, exists = pcall(isfile, path)
	if ok and exists then
		local read, content = pcall(readfile, path)
		if read and type(content) == "string" then
			for line in string.gmatch(content, "[^\r\n]+") do
				names[#names + 1] = line
			end
		end
	end
	return names
end

function Library:_IndexFile(kind, name, present)
	if type(listfiles) == "function" then return end
	local names = self:_ReadIndex(kind)
	local out = {}
	for i = 1, #names do
		if names[i] ~= name then out[#out + 1] = names[i] end
	end
	if present then out[#out + 1] = name end
	pcall(writefile, self.Folder .. "/" .. kind .. "/index.txt", table.concat(out, "\n"))
end

function Library:_ListFiles(kind, memory)
	local out = {}
	if HasFiles() and type(listfiles) == "function" then
		self:_EnsureFolders()
		local ok, files = pcall(listfiles, self.Folder .. "/" .. kind)
		if ok and type(files) == "table" then
			for i = 1, #files do
				local name = string.match(files[i], "([^/\\]+)%.json$")
				if name then out[#out + 1] = name end
			end
		end
	elseif HasFiles() then
		out = self:_ReadIndex(kind)
	else
		for name in pairs(memory) do out[#out + 1] = name end
	end
	table.sort(out)
	return out
end

function Library:LoadConfig(name)
	name = CleanName(name)
	if name == "" then return false, "Pick a config" end
	local data = self:_ReadJson(self:_ConfigPath(name), self.MemoryConfigs[name])
	if data == nil then
		if not self.ConfigPresets[name] then
			local exists = self.MemoryConfigs[name] ~= nil
			if HasFiles() then
				local ok, found = pcall(isfile, self:_ConfigPath(name))
				exists = ok and found == true
			end
			return false, exists and "Config file is damaged" or "Config not found"
		end
		data = self.ConfigPresets[name]
	end
	local ok, err = self:ApplyConfigData(data)
	if ok then self.LoadedConfig = name end
	if self._RefreshConfigList then self._RefreshConfigList() end
	return ok, err
end

function Library:DeleteConfig(name)
	name = CleanName(name)
	if name == "" then return false, "Pick a config" end
	if HasFiles() then
		if type(delfile) ~= "function" then return false, "This executor cannot delete files" end
		local path = self:_ConfigPath(name)
		local exists = true
		if type(isfile) == "function" then
			local okCheck, found = pcall(isfile, path)
			if okCheck then exists = found == true end
		end
		if not exists and self.ConfigPresets[name] then return false, "Built-in presets cannot be deleted" end
		-- a file that is already gone still leaves the list
		if exists then
			local ok, err = pcall(delfile, path)
			if not ok then return false, tostring(err) end
		end
		self:_IndexFile("configs", name, false)
	else
		if not self.MemoryConfigs[name] and self.ConfigPresets[name] then return false, "Built-in presets cannot be deleted" end
		self.MemoryConfigs[name] = nil
	end
	return true
end

function Library:ListConfigs()
	return self:_ListFiles("configs", self.MemoryConfigs)
end

Library.ConfigPresets = {}
Library.ConfigPresetOrder = {}

-- Ready-made configs a script ships with. values: { FlagName = value } in the form each
-- element saves (true, 42, "Head", { "A", "B" }, { Key = "E", Mode = "Hold" }, "#FF0000"),
-- or a table from GetConfigData. Presets load like saved configs and cannot be overwritten.
function Library:AddConfigPreset(name, values)
	if type(name) ~= "string" or type(values) ~= "table" then return end
	name = CleanName(name)
	if name == "" then return end
	local data = values
	if type(values.flags) ~= "table" then data = { version = 1, flags = values } end
	if not self.ConfigPresets[name] then
		self.ConfigPresetOrder[#self.ConfigPresetOrder + 1] = name
	end
	self.ConfigPresets[name] = data
	if self._RefreshConfigList then self._RefreshConfigList() end
end

function Library:ListConfigPresets()
	local out = {}
	for i = 1, #self.ConfigPresetOrder do out[i] = self.ConfigPresetOrder[i] end
	return out
end

-- Puts every saved element back to the value it was created with. Interface settings
-- (theme, keys, scale) are not part of configs and stay as they are.
function Library:ResetConfig()
	self.PendingFlags = {}
	for flag, el in pairs(self.Flags) do
		if el.Save and el.Deserialize and not IsInterfaceFlag(flag) then
			local v = el.DefaultValue
			if v ~= nil or el.Type == "Dropdown" or el.Type == "ItemSlots" then
				local ok, err = pcall(el.Deserialize, el, v)
				if not ok then warn("[Tessera] could not reset " .. flag .. ": " .. tostring(err)) end
			end
		end
	end
	self.LoadedConfig = nil
	if self._RefreshConfigList then self._RefreshConfigList() end
	return true
end

-- The current settings as text to share; interface choices (theme, keys, scale) are left out.
-- Returns the text and whether it was copied to the clipboard.
function Library:ExportConfig()
	local data = self:GetConfigData()
	local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
	if not ok then return nil, false end
	return json, Clipboard(json)
end

function Library:ImportConfig(text)
	if type(text) ~= "string" or string.gsub(text, "%s", "") == "" then return false, "Paste a config code first" end
	local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
	if not ok or type(data) ~= "table" then return false, "That is not a config code" end
	local applied, err = self:ApplyConfigData(data)
	if self._RefreshConfigList then self._RefreshConfigList() end
	return applied, err
end

function Library:SetAutoload(name)
	name = CleanName(name)
	if HasFiles() then
		self:_EnsureFolders()
		pcall(writefile, self.Folder .. "/autoload.txt", name)
	else
		self.MemoryAutoload = name
	end
	if self._RefreshConfigList then self._RefreshConfigList() end
end

function Library:GetAutoload()
	if HasFiles() then
		local path = self.Folder .. "/autoload.txt"
		local ok, exists = pcall(isfile, path)
		if ok and exists then
			local read, name = pcall(readfile, path)
			if read and name and name ~= "" then return name end
		end
		return nil
	end
	if self.MemoryAutoload == "" then return nil end
	return self.MemoryAutoload
end

-- Loads the autoload config once per session. CreateWindow calls this by itself right after
-- the script has built its elements; calling it earlier or again is harmless.
function Library:LoadAutoload(announce)
	if self.AutoloadDone then return false, "Already loaded" end
	local name = self:GetAutoload()
	if not name then return false, "No autoload set" end
	self.AutoloadDone = true
	local ok, err = self:LoadConfig(name)
	if announce then
		if ok then
			self:Notify({ Title = "Loaded " .. name, Content = "Your autoload config", Icon = "save", Type = "Success", Duration = 3 })
		else
			self:Notify({ Title = "Could not load " .. name, Content = err, Type = "Error", Duration = 4 })
		end
	end
	return ok, err
end

------------------------------------------------------------------------
-- Saved themes and remembered interface settings
------------------------------------------------------------------------

Library.MemoryThemes = {}

local function ThemeData(name)
	local t = { Name = name }
	for i = 1, #Theme.Keys do
		local k = Theme.Keys[i]
		t[k] = "#" .. Util.ToHex(Theme.Current[k])
	end
	return t
end

function Library:_ThemePath(name)
	return self.Folder .. "/themes/" .. name .. ".json"
end

function Library:ListSavedThemes()
	return self:_ListFiles("themes", self.MemoryThemes)
end

-- Adds the player's saved themes to the theme list.
function Library:LoadSavedThemes()
	local names = self:ListSavedThemes()
	for i = 1, #names do
		local data = self:_ReadJson(self:_ThemePath(names[i]), self.MemoryThemes[names[i]])
		if type(data) == "table" and not Theme.BuiltIn[names[i]] then
			data.Name = nil
			self:AddTheme(names[i], data)
		end
	end
	return names
end

-- Saves the colours on screen as a named theme and adds it to the list.
function Library:SaveTheme(name)
	name = CleanName(name)
	if name == "" then return false, "Enter a theme name" end
	if Theme.BuiltIn[name] then return false, name .. " is a built-in theme, pick another name" end
	local data = ThemeData(name)
	local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
	if not ok then return false, tostring(json) end
	if HasFiles() then
		self:_EnsureFolders()
		local wrote, err = pcall(writefile, self:_ThemePath(name), json)
		if not wrote then return false, tostring(err) end
		self:_IndexFile("themes", name, true)
	else
		self.MemoryThemes[name] = json
	end
	data.Name = nil
	self:AddTheme(name, data)
	Theme.Name = name
	self:_SyncThemeControls()
	self:SaveInterface()
	return true
end

function Library:DeleteTheme(name)
	name = CleanName(name)
	if Theme.BuiltIn[name] then return false, "Built-in themes cannot be deleted" end
	if not Theme.Presets[name] then return false, "Theme not found" end
	if HasFiles() then
		if type(delfile) ~= "function" then return false, "This executor cannot delete files" end
		local ok, err = pcall(delfile, self:_ThemePath(name))
		if not ok then return false, tostring(err) end
		self:_IndexFile("themes", name, false)
	else
		self.MemoryThemes[name] = nil
	end
	local current = Theme.Name == name
	Theme.Presets[name] = nil
	local i = table.find(Theme.Order, name)
	if i then table.remove(Theme.Order, i) end
	if current then self:SetTheme("Graphite") end
	local picker = self.Options.Tessera_Theme
	if picker then picker:SetValues(Theme.Order) end
	self:SaveInterface()
	return true
end

-- The colours on screen as a short text code. Returns the text and whether it was copied.
function Library:ExportTheme()
	local ok, json = pcall(function() return HttpService:JSONEncode(ThemeData(Theme.Name)) end)
	if not ok then return nil, false end
	return json, Clipboard(json)
end

-- Applies a theme code from ExportTheme and adds it to the list. Returns ok and the name used.
function Library:ImportTheme(text, name)
	if type(text) ~= "string" or string.gsub(text, "%s", "") == "" then return false, "Paste a theme code first" end
	local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
	if not ok or type(data) ~= "table" then return false, "That is not a theme code" end
	local colors, n = {}, 0
	for i = 1, #Theme.Keys do
		local k = Theme.Keys[i]
		local c = type(data[k]) == "string" and Util.FromHex(data[k]) or nil
		if c then
			colors[k] = c
			n = n + 1
		end
	end
	if n == 0 then return false, "That theme code has no colours" end
	name = CleanName(name or data.Name or "")
	if name == "" then name = "Imported" end
	if Theme.BuiltIn[name] then name = name .. " (imported)" end
	self:AddTheme(name, colors)
	self:SetTheme(name)
	self:SaveInterface()
	return true, name
end

function Library:_PrefsPath()
	return self.Folder .. "/interface.json"
end

-- Theme colours, font, corners, motion and a scale the player picked.
function Library:GetInterfaceData()
	local data = ThemeData(Theme.Name)
	local colors = {}
	for i = 1, #Theme.Keys do colors[Theme.Keys[i]] = data[Theme.Keys[i]] end
	local prefs = self.InterfacePrefs or {}
	local function opt(flag, fallback)
		local el = self.Flags[flag]
		if el then return el.Value end
		return fallback
	end
	return {
		version = 1, Theme = Theme.Name, Colors = colors, Font = Fonts.SansName,
		Roundness = self.Roundness, ReducedMotion = self.ReducedMotion,
		Scale = self.ManualScale and self.Scale or nil,
		MenuKey = opt("Tessera_MenuKey", prefs.MenuKey),
		KeybindList = opt("Tessera_KeybindList", prefs.KeybindList),
		Watermark = opt("Tessera_Watermark", prefs.Watermark),
	}
end

-- Remembers the interface settings for next time (written half a second after the last change).
function Library:SaveInterface()
	if self.RememberInterface == false or self._PrefsQueued then return end
	self._PrefsQueued = true
	task.delay(0.5, function()
		self._PrefsQueued = false
		if self.Unloaded then return end
		local ok, json = pcall(function() return HttpService:JSONEncode(self:GetInterfaceData()) end)
		if not ok then return end
		if HasFiles() then
			self:_EnsureFolders()
			pcall(writefile, self:_PrefsPath(), json)
		else
			self.MemoryPrefs = json
		end
	end)
end

-- Applies the remembered interface settings. CreateWindow calls this before drawing.
function Library:LoadInterface()
	local data = self:_ReadJson(self:_PrefsPath(), self.MemoryPrefs)
	if type(data) ~= "table" then return false end
	self.InterfacePrefs = data -- the settings tab reads the menu key and overlays from here
	if type(data.Colors) == "table" then
		local t = { Name = type(data.Theme) == "string" and data.Theme or "Custom" }
		for k, v in pairs(data.Colors) do t[k] = v end
		Theme.Set(t)
	end
	if type(data.Font) == "string" then
		local fam = Fonts.Family(data.Font, nil)
		if fam then
			Fonts.SansName = data.Font
			Fonts.Build(fam)
		end
	end
	if type(data.Roundness) == "number" then self.Roundness = Util.Clamp(data.Roundness, 0, 3) end
	if type(data.ReducedMotion) == "boolean" then self.ReducedMotion = data.ReducedMotion end
	if type(data.Scale) == "number" then
		self.ManualScale = true
		self:SetScale(Util.Clamp(data.Scale, 0.5, 1.5))
	end
	Theme.Refresh()
	return true
end

------------------------------------------------------------------------
-- Settings tab
------------------------------------------------------------------------

-- Accent colours offered as one-click presets in the settings tab.
Library.AccentPresets = {
	"#F2B544", "#F07F3C", "#E5484D", "#F080A8", "#BAA0FF", "#8A96FF",
	"#46A0FF", "#5EC8F0", "#34D3BA", "#4CC38A", "#9BD15B", "#ECECEC",
}

local EditorKeys = {
	{ "Background", "Background" }, { "Sidebar", "Sidebar" }, { "Surface", "Cards" }, { "Control", "Controls" },
	{ "ControlHover", "Controls on hover" }, { "Slot", "Item slots" }, { "Border", "Borders" }, { "BorderStrong", "Strong borders" },
	{ "Text", "Text" }, { "TextSecondary", "Secondary text" }, { "TextMuted", "Muted text" }, { "AccentText", "Text on accent" },
	{ "Success", "Success" }, { "Warning", "Warning" }, { "Danger", "Danger" },
}

function WindowClass:AddSettingsTab(opts)
	opts = opts or {}
	local lib = self.Library
	local win = self
	local tab = self:AddTab({ Title = opts.Title or "Settings", Icon = opts.Icon or "gear", Description = opts.Description or "Theme, configs and keys" })
	local function report(ok, err, done, failed)
		if ok then
			lib:Notify({ Title = done, Icon = "save", Type = "Success", Duration = 3 })
		else
			lib:Notify({ Title = failed, Content = err, Type = "Error", Duration = 4 })
		end
	end

	-- Appearance -------------------------------------------------------------
	local look = tab:AddSection({ Title = "Appearance", Icon = "palette", Column = 1 })
	look:AddDropdown("Tessera_Theme", {
		Title = "Theme", Values = Theme.Order, Default = Theme.Name, Searchable = true, MaxVisible = 8,
		Callback = function(name)
			if not name then return end
			Theme.Set(name)
			lib:_SyncThemeControls(lib.Options.Tessera_Theme)
			lib:SaveInterface()
		end,
	})
	look:AddColorPicker("Tessera_Accent", {
		Title = "Accent", Default = Theme.Current.Accent,
		Callback = function(c)
			Theme.SetColor("Accent", c, true)
			local sw = lib.Options.Tessera_AccentPresets
			if sw then sw:Set(c, true) end
			lib:SaveInterface()
		end,
	})
	look:AddSwatches("Tessera_AccentPresets", {
		Title = "Accent presets", Colors = lib.AccentPresets, Default = Theme.Current.Accent, Save = false,
		Callback = function(c)
			Theme.SetColor("Accent", c)
			local accent = lib.Options.Tessera_Accent
			if accent then accent:Set(c, nil, true) end
			lib:SaveInterface()
		end,
	})
	local fontNames = {}
	for i = 1, #Fonts.Choices do fontNames[i] = Fonts.Choices[i][1] end
	look:AddDropdown("Tessera_Font", {
		Title = "Font", Values = fontNames, Default = Fonts.SansName,
		Callback = function(name)
			lib:SetFont(name)
			lib:SaveInterface()
		end,
	})
	look:AddSlider("Tessera_Roundness", {
		Title = "Corner roundness", Min = 0, Max = 200, Step = 10, Suffix = "%", Default = math.floor(lib.Roundness * 100 + 0.5),
		Finished = function(v)
			lib:SetRoundness(v / 100)
			lib:SaveInterface()
		end,
	})
	look:AddSlider("Tessera_Scale", {
		Title = "Interface scale", Min = 50, Max = 150, Step = 5, Suffix = "%", Default = math.floor(lib.Scale * 100 + 0.5),
		Finished = function(v)
			lib.ManualScale = true
			lib:SetScale(v / 100)
			lib:SaveInterface()
		end,
	})
	look:AddToggle("Tessera_ReducedMotion", {
		Title = "Reduced motion", Description = "Shorter, smaller animations", Default = lib.ReducedMotion,
		Callback = function(v)
			lib.ReducedMotion = v
			lib:SaveInterface()
		end,
	})

	-- Theme editor -----------------------------------------------------------
	local editor = tab:AddSection({ Title = "Theme editor", Icon = "brush", Column = 1, Collapsible = true, Collapsed = true })
	-- built the first time the section is opened
	editor:WhenExpanded(function()
		editor:AddLabel({ Title = "Colours change as you pick them. Save them as a theme to keep them in the list.", Color = "TextMuted" })
		for i = 1, #EditorKeys do
			local key, title = EditorKeys[i][1], EditorKeys[i][2]
			editor:AddColorPicker("Tessera_Color_" .. key, {
				Title = title, Default = Theme.Current[key], Save = false,
				Callback = function(c)
					Theme.SetColor(key, c, true)
					lib:SaveInterface()
				end,
			})
		end
		local themeName = editor:AddInput({ Title = "Theme name", Placeholder = "my theme" })
		local saveTheme = editor:AddButton({
			Title = "Save theme", Icon = "save", Style = "Primary",
			Callback = function()
				local name = themeName.Value ~= "" and themeName.Value or Theme.Name
				local ok, err = lib:SaveTheme(name)
				report(ok, err, "Saved theme " .. name, "Could not save the theme")
			end,
		})
		saveTheme:AddButton({
			Title = "Delete", Style = "Danger", Confirm = "Click again",
			Callback = function()
				local name = themeName.Value ~= "" and themeName.Value or Theme.Name
				local ok, err = lib:DeleteTheme(name)
				report(ok, err, "Deleted theme " .. name, "Could not delete the theme")
			end,
		})
		local themeCode = editor:AddInput({ Title = "Theme code", Placeholder = "Paste a code to import it" })
		local copyTheme = editor:AddButton({
			Title = "Copy code", Icon = "copy",
			Callback = function()
				local text, copied = lib:ExportTheme()
				if copied then
					lib:Notify({ Title = "Theme code copied", Content = "Share it so others can import it", Icon = "copy", Duration = 3 })
				elseif text then
					themeCode:Set(text, true)
					lib:Notify({ Title = "Copy the code from the box", Content = "This executor cannot copy text", Duration = 4 })
				end
			end,
		})
		copyTheme:AddButton({
			Title = "Import",
			Callback = function()
				local ok, nameOrErr = lib:ImportTheme(themeCode.Value, themeName.Value ~= "" and themeName.Value or nil)
				report(ok, nameOrErr, "Imported " .. tostring(nameOrErr), "Could not import")
				if ok then themeCode:Set("", true) end
			end,
		})
	end)

	-- Configs ---------------------------------------------------------------
	local cfg = tab:AddSection({ Title = "Configs", Icon = "save", Column = 2 })
	local list = cfg:AddDropdown({ Title = "Config", Values = {}, AllowNull = true, Searchable = true, Placeholder = "Pick a config" })
	local nameBox = cfg:AddInput({ Title = "Name", Placeholder = "farming-setup" })
	local status = cfg:AddLabel({ Title = "", Color = "TextMuted" })
	local function refreshList()
		local values = {}
		local saved = lib:ListConfigs()
		for i = 1, #lib.ConfigPresetOrder do values[#values + 1] = lib.ConfigPresetOrder[i] end
		for i = 1, #saved do
			if not lib.ConfigPresets[saved[i]] then values[#values + 1] = saved[i] end
		end
		list:SetValues(values)
		local lines = { "Autoload: " .. (lib:GetAutoload() or "off") }
		if lib.LoadedConfig then lines[#lines + 1] = "Loaded: " .. lib.LoadedConfig end
		status:SetTitle(table.concat(lines, "  ·  "))
	end
	lib._RefreshConfigList = refreshList
	-- names are cleaned the same way SaveConfig cleans them, so "farm " is "farm"
	local function picked()
		if CleanName(nameBox.Value) ~= "" then return CleanName(nameBox.Value) end
		return list.Value or ""
	end
	local armed, armedAt = nil, 0
	local saveBtn = cfg:AddButton({
		Title = "Save", Icon = "save", Style = "Primary",
		Callback = function()
			local name = picked()
			-- replacing a saved config takes a second click
			if table.find(lib:ListConfigs(), name) and (armed ~= name or os.clock() - armedAt > 3) then
				armed, armedAt = name, os.clock()
				lib:Notify({ Title = "Replace " .. name .. "?", Content = "Click Save again to overwrite it", Icon = "save", Type = "Warning", Duration = 3 })
				return
			end
			armed = nil
			local ok, err = lib:SaveConfig(name)
			report(ok, err, "Saved " .. name, "Could not save")
			if ok then
				lib.LoadedConfig = name
				refreshList()
				list:Set(name, true)
				nameBox:Set("", true)
			end
		end,
	})
	saveBtn:AddButton({
		Title = "Load",
		Callback = function()
			local name = list.Value or CleanName(nameBox.Value)
			local ok, err = lib:LoadConfig(name)
			report(ok, err, "Loaded " .. name, "Could not load")
			refreshList()
		end,
	})
	local delBtn = cfg:AddButton({
		Title = "Delete", Style = "Danger", Confirm = "Click again to delete",
		Callback = function()
			local name = list.Value or ""
			local ok, err = lib:DeleteConfig(name)
			report(ok, err, "Deleted " .. name, "Could not delete")
			if ok and lib:GetAutoload() == name then lib:SetAutoload("") end
			if ok and lib.LoadedConfig == name then lib.LoadedConfig = nil end
			refreshList()
		end,
	})
	delBtn:AddButton({
		Title = "Autoload",
		Callback = function()
			local name = list.Value or ""
			if name == "" or lib:GetAutoload() == name then
				lib:SetAutoload("")
				lib:Notify({ Title = "Autoload turned off", Duration = 3 })
			else
				lib:SetAutoload(name)
				lib:Notify({ Title = "Autoload set to " .. name, Content = "It loads every time the script starts", Type = "Success", Duration = 3 })
			end
			refreshList()
		end,
	})
	local code = cfg:AddInput({ Title = "Config code", Placeholder = "Paste a code to import it" })
	local copyBtn = cfg:AddButton({
		Title = "Copy code", Icon = "copy",
		Callback = function()
			local text, copied = lib:ExportConfig()
			if copied then
				lib:Notify({ Title = "Config code copied", Content = "Interface settings are not included", Icon = "copy", Duration = 3 })
			elseif text then
				code:Set(text, true)
				lib:Notify({ Title = "Copy the code from the box", Content = "This executor cannot copy text", Duration = 4 })
			end
		end,
	})
	copyBtn:AddButton({
		Title = "Import",
		Callback = function()
			local ok, err = lib:ImportConfig(code.Value)
			report(ok, err, "Imported the config", "Could not import")
			if ok then code:Set("", true) end
		end,
	})
	cfg:AddButton({
		Title = "Reset to defaults", Style = "Ghost", Confirm = "Click again to reset",
		Callback = function()
			lib:ResetConfig()
			lib:Notify({ Title = "Settings reset", Content = "Every option is back to its default", Duration = 3 })
			refreshList()
		end,
	})
	refreshList()

	-- Keys and overlays -------------------------------------------------------
	local prefs = lib.RememberInterface ~= false and lib.InterfacePrefs or {}
	local keys = tab:AddSection({ Title = "Keys and overlays", Icon = "keyboard", Column = 2 })
	local menuKey = type(prefs.MenuKey) == "string" and prefs.MenuKey ~= "None" and prefs.MenuKey or KeyName(self.ToggleKey)
	if menuKey ~= KeyName(self.ToggleKey) then win.ToggleKey = menuKey end
	keys:AddKeybind("Tessera_MenuKey", {
		Title = "Menu key", Description = "Shows and hides this window", Default = menuKey, HideFromList = true,
		ChangedCallback = function(key)
			if key ~= "None" then win.ToggleKey = key end
			lib:SaveInterface()
		end,
	})
	local function showKeybinds(v)
		lib:SetKeybindListVisibility(v)
		lib:SaveInterface()
	end
	local function showWatermark(v)
		if v and not lib.Watermark then
			lib:SetWatermark(win.Title .. "  {fps} fps  {ping} ms")
		end
		lib:SetWatermarkVisibility(v)
		lib:SaveInterface()
	end
	keys:AddToggle("Tessera_KeybindList", { Title = "Keybind list", Default = prefs.KeybindList == true, Callback = showKeybinds })
	keys:AddToggle("Tessera_Watermark", { Title = "Watermark", Default = prefs.Watermark == true, Callback = showWatermark })
	if prefs.KeybindList == true then lib:SetKeybindListVisibility(true) end
	if prefs.Watermark == true then showWatermark(true) end

	local session = tab:AddSection({ Title = "Session", Icon = "power", Column = 2 })
	session:AddButton({
		Title = "Unload interface", Style = "Danger", Confirm = "Click again to unload",
		Callback = function() lib:Unload() end,
	})
	return tab
end

------------------------------------------------------------------------
-- Touch toggle button
------------------------------------------------------------------------

function Library:_MobileButton(window, emblem)
	if self.MobileToggle then return end
	local b = Util.Create("TextButton", {
		Name = "Toggle", Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(44, 44),
		Position = UDim2.fromOffset(16, (TopInset() + 12) / self.Scale), Theme = { BackgroundColor3 = "Accent" }, ZIndex = 45, Parent = self.Overlay,
	})
	Util.Corner(b, 10)
	Util.Stroke(b, "BorderStrong")
	Icons.new({ Parent = b, Icon = emblem, Size = 16, ColorKey = "AccentText", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 45 })
	b.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then return end
		local start = Util.Pointer(input)
		local startPos = b.Position
		local moved = false
		Util.Drag(input, function(pos)
			local d = (pos - start) / self.Scale
			if d.Magnitude > 6 then moved = true end
			if moved then
				b.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
			end
		end, function()
			if not moved then window:Toggle() end
		end)
	end)
	self.MobileToggle = b
end

------------------------------------------------------------------------
-- Public helpers and unload
------------------------------------------------------------------------

-- theme: a name from GetThemes() or a table of colours (Color3 or hex) with an optional Name.
function Library:SetTheme(theme)
	Theme.Set(theme)
	self:_SyncThemeControls()
end

function Library:SetAccent(color)
	Theme.SetColor("Accent", color)
	self:_SyncThemeControls()
end

-- Keeps the settings tab in step with a theme change made anywhere else.
function Library:_SyncThemeControls(skip)
	local picker = self.Options.Tessera_Theme
	if picker and picker ~= skip and picker.Value ~= Theme.Name and table.find(Theme.Order, Theme.Name) then
		picker:Set(Theme.Name, true)
	end
	local accent = self.Options.Tessera_Accent
	if accent and accent ~= skip then accent:Set(Theme.Current.Accent, nil, true) end
	local swatches = self.Options.Tessera_AccentPresets
	if swatches and swatches ~= skip then swatches:Set(Theme.Current.Accent, true) end
	for i = 1, #Theme.Keys do
		local p = self.Options["Tessera_Color_" .. Theme.Keys[i]]
		if p and p ~= skip then p:Set(Theme.Current[Theme.Keys[i]], nil, true) end
	end
end

-- name: an Enum.Font name ("Gotham"), a name from Fonts.Choices or a font family path.
function Library:SetFont(name, mono)
	local sans = Fonts.Family(name, nil)
	if not sans then
		warn("[Tessera] unknown font " .. tostring(name))
		return
	end
	Fonts.SansName = name
	Fonts.Build(sans, mono and Fonts.Family(mono, Fonts.MonoFamily) or nil)
	Theme.Refresh()
	local picker = self.Options.Tessera_Font
	if picker and picker.Value ~= name and table.find(picker.Values, name) then picker:Set(name, true) end
end

-- 1 is the designed radius, 0 is square corners, 2 is twice as round.
function Library:SetRoundness(amount)
	self.Roundness = Util.Clamp(tonumber(amount) or 1, 0, 3)
	Theme.Refresh()
end
-- colors: any theme keys as Color3 or hex; missing keys come from Graphite.
function Library:AddTheme(name, colors)
	local t = {}
	for k, v in pairs(Theme.Presets.Graphite) do t[k] = v end
	for k, v in pairs(colors) do
		if type(v) == "string" then v = Util.FromHex(v) end
		if typeof(v) == "Color3" then t[k] = v end
	end
	Theme.Presets[name] = t
	if not table.find(Theme.Order, name) then Theme.Order[#Theme.Order + 1] = name end
	local picker = self.Options.Tessera_Theme
	if picker then picker:SetValues(Theme.Order) end
	return t
end
function Library:GetThemes() return Theme.Order end
function Library:CreateIcon(opts) return Icons.new(opts) end
function Library:RegisterIcon(name, art) Icons.Register(name, art) end
function Library:ResolveIcon(text) return Icons.Resolve(text) end
function Library:OnUnload(fn) self.UnloadCallbacks[#self.UnloadCallbacks + 1] = fn end

function Library:Unload()
	if self.Unloaded then return end
	self.Unloaded = true
	for i = 1, #self.UnloadCallbacks do
		local ok, err = pcall(self.UnloadCallbacks[i])
		if not ok then warn("[Tessera] unload callback error: " .. tostring(err)) end
	end
	for i = 1, #self.Connections do
		pcall(function() self.Connections[i]:Disconnect() end)
	end
	self.Connections = {}
	self:_HideTooltip()
	if self.Gui then self.Gui:Destroy() end
	self.Gui = nil
	self.Popups = {}
	self.Keybinds = {}
	self.DependencyBoxes = {}
	self.Refreshers = {}
	self.Windows = {}
	self.MainWindow = nil
	self.Overlay = nil
	self.ToastHolder = nil
	self.Toasts = {}
	self.TooltipFrame = nil
	self.TooltipLabel = nil
	self.Watermark = nil
	self.WatermarkConn = nil
	self.KeybindFrame = nil
	self.KeybindList = nil
	self.MobileToggle = nil
	self.Listening = nil
	self.OpenDialog = nil
	self.UnloadCallbacks = {}
	self.PendingFlags = {}
	self.ConfigPresets = {}
	self.ConfigPresetOrder = {}
	self._RefreshConfigList = nil
	self.AutoloadDone = false
	self.LoadedConfig = nil
	-- emptied in place: scripts keep references to these tables
	for _, t in ipairs({ self.Flags, self.Toggles, self.Options }) do
		for k in pairs(t) do t[k] = nil end
	end
	Theme.Registry = {}
	Icons.Live = {}
	Motion.Active = {}
end

-- Running the same script again replaces its old window instead of stacking a second one.
do
	local ok, env = pcall(function() return getgenv and getgenv() end)
	if ok and type(env) == "table" then
		local original = Library.CreateWindow
		Library.CreateWindow = function(self, opts)
			local title = opts and (opts.Title or opts.Name) or "Tessera"
			env.__TesseraWindows = env.__TesseraWindows or {}
			local old = env.__TesseraWindows[title]
			if old and old ~= self and old.Unload then
				pcall(function() old:Unload() end)
			end
			env.__TesseraWindows[title] = self
			return original(self, opts)
		end
	end
end

return Library
