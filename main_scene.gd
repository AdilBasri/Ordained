extends Node2D

# --- UI NODES ---
var canvas_layer: CanvasLayer
var dark_overlay: ColorRect
var click_label: Label
var dialog_panel: Panel
var portrait_left: TextureRect
var speaker_name: Label
var dialog_text: Label
var choice_container: VBoxContainer
var hint_label: Label

# Minigame nodes
var minigame_panel: Panel
var wave_control: Control
var minigame_progress: ProgressBar
var minigame_timer_label: Label
var minigame_title: Label

# Newspaper nodes
var newspaper_panel: Panel
var news_title: Label
var news_subtitle: Label
var news_date: Label
var headline_container: VBoxContainer
var news_next_btn: Button
var toast_label: Label

# TAB Menu nodes
var tab_menu_panel: Panel
var tab_registry_btn: Button
var tab_board_btn: Button
var registry_container: ScrollContainer
var registry_grid: GridContainer
var board_container: ScrollContainer
var board_grid: GridContainer
var char_detail_panel: Panel
var detail_close_btn: Button
var detail_content: Label

# Game Over nodes
var game_over_panel: Panel
var game_over_title: Label
var game_over_desc: Label
var game_over_btn: Button

# Debug Node
var debug_label: Label

# --- GAME STATE ---
var dialogue_db: Dictionary = {}
var narrative_db: Dictionary = {}

var characters: Dictionary = {}
var current_day: int = 1
var day_phase: String = "INTRO" # INTRO, WHISPER, TRANSITION, NEWSPAPER, GAMEOVER
var moral_debt: int = 0
var kuba_sanity: float = 100.0
var town_attunement: float = 50.0

var unlocked_story_nodes: Array = []
var completed_story_nodes: Array = []
var highlighted_keywords: Array = []
var pinned_clues: Array = []
var collapsed_days: Dictionary = {} # character_id -> day
var escaped_characters: Array = []

var daily_whispers: Array = []
var current_whisper_idx: int = 0
var current_whisper_data: Dictionary = {}
var minigame_success_level: String = "success" # success, partial, failure

# Minigame states
var is_minigame_active: bool = false
var minigame_time_left: float = 7.0
var minigame_held_time: float = 0.0
var clarity_zone_x: float = 200.0
var clarity_zone_width: float = 100.0
var clarity_zone_speed: float = 180.0
var clarity_zone_dir: int = 1
var minigame_time_passed: float = 0.0

# UI States
var is_dialog_open: bool = false
var is_fade_finished: bool = false
var is_animating: bool = false
var is_dialog_finished: bool = false
var is_tab_menu_open: bool = false
var is_starting_gameplay: bool = false

# Tweens
var typewriter_tween: Tween
var pulse_tween: Tween
var background_sprite: Sprite2D

# Hardcoded Intro Dialog
var intro_dialog_lines: Array = [
	{"speaker": "kuba", "text": "Hey! Kimse yok mu? Kapı kilitli bile değildi... Amca? Kimsin sen?"},
	{"speaker": "turk", "text": "(Muzip ve sakin bir gülümseme) Kapı açık kalır hep. Buraya yanlışlıkla gelinmez, oğlum. En azından sırtında o koca çantayla kilometrelerce yürüyen biri yanlışlıkla gelmez."},
	{"speaker": "kuba", "text": "Almanya treninden indim. Brno'dan beri yoldayım, kafam kazan gibi. Arkadaşımın attığı konuma yürüyecektim ama gölün orada navigasyon tamamen delirdi. Sinyal gitti. Az önce de siyah bir Mercedes neredeyse beni eziyordu... Burası neresi?"},
	{"speaker": "turk", "text": "(Duvarlardaki kazınmış isimleri ve notları gösterir) Navigasyon bozulmadı. Sadece seni getirmesi gereken yere getirdi. Trende uyuyakaldığında gördüğün o rüya... Hala ağzında Küba purosunun dumanı var gibi değil mi?"},
	{"speaker": "kuba", "text": "(İrkilir) Sen... Sen bunu nereden biliyorsun? Kimsin sen, her yerde neden isimler yazıyor?"},
	{"speaker": "turk", "text": "Çocukken o dumanı içine çekmeden üflediğinde arkadaşlarına çok havalı gelmiştin. Baban bile sana 'Kuba' demeye başlamıştı. Fener hafızayı sever, Kuba. Burası bir fener. Ama gemilere yol göstermez. İnsanlara yol gösterir."},
	{"speaker": "kuba", "text": "Kafayı yemişsin. Ben gidiyorum. Polisi arayacağım, telefon zaten çekmiyor... Çekil önümden."},
	{"speaker": "turk", "text": "(Kolundan sıkıca kavrar, gözleri parlar) Gidemezsin. İstesen de o kapı sana bir daha açılmaz. Çünkü artık yeni görevli sensin. Fener seni seçti. Eğer seçmeseydi, o Mercedes seni ezmişti ve navigasyonun seni bu kayalıklara çıkartmamıştı."},
	{"speaker": "kuba", "text": "Bırak kolumu! Saçma sapan konuşma, ne görevlisi? Ben üniversite okumaya geldim!"},
	{"speaker": "turk", "text": "Şu camın önündeki megafonu görüyor musun? Bu fener, insanların dualarını toplar. Eğer biz o pirinç boruya fısıldamazsak, insanların duaları yukarıya, Tanrı'ya ulaşamaz. Dünyanın dengesi bozulur."},
	{"speaker": "kuba", "text": "Dua dağıtım santrali mi burası? Gerçekten delisin. Sen fısılda o zaman, ben gidiyorum."},
	{"speaker": "turk", "text": "Ben on yedi yıldır fısıldıyorum! Yoruldum. Bak, dün gece şu boruya üç kelime fısıldadım: 'James Hickford... İşini koru.' Eğer inanmıyorsan yarın sabah gazeteyi oku. James'in fabrikadaki işi garantiye alınacak ve Kiraz Sokak'taki evinde karısı Mary bu gece dayak yemeyecek."},
	{"speaker": "kuba", "text": "Bu sadece bir tesadüf olabilir. İnanmıyorum."},
	{"speaker": "turk", "text": "On yedi yıldır tek bir hata yapmadım. Gerçek olup olmadığını bilmek istiyorsan, buradan çıkıp o insanları tek tek bulman gerekir. Ama buradan çıkış yok. Şimdi borunun başına geçme sırası sende. Ben özgürüm."},
	{"speaker": "kuba", "text": "Dur, nereye gidiyorsun? Amca!"},
	{"speaker": "turk", "text": "(Kapıdan çıkarken arkasına bakar) Fısıltılar gelmeye başladı bile Kuba. Kulak ver... Kulak ver ve o dalga boyunu yakala. Yoksa bu gece kasabada birileri ölecek."},
	{"speaker": "system", "text": "[ÖĞRETİCİ]: Fareni (veya imlecini) ekrandaki ses dalgasının (waveform) üzerindeki parlak 'Netlik Bölgesi'nde tut. Fısıltıyı netleştirmek için 3 saniyen var. Başla!"}
]
var intro_index: int = 0

# Consequence system maps choices to stat modifications and newspaper headlines
var consequence_headlines_queue: Array = []

func _ready() -> void:
	# Load Databases
	_load_databases()
	
	# Reference background
	background_sprite = get_node_or_null("Sprite2D")
	
	# 1. On top of everything, create a CanvasLayer
	canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 100
	add_child(canvas_layer)
	
	# - A black ColorRect covering the full viewport (1920x1080)
	dark_overlay = ColorRect.new()
	dark_overlay.color = Color(0, 0, 0, 1.0)
	dark_overlay.size = Vector2(1920, 1080)
	canvas_layer.add_child(dark_overlay)
	
	# - A Label saying "Click the lighthouse to begin" positioned top center
	click_label = Label.new()
	click_label.text = "Click the lighthouse to begin"
	click_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	click_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	click_label.add_theme_font_size_override("font_size", 28)
	click_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	click_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1.0))
	click_label.add_theme_constant_override("outline_size", 6)
	click_label.position = Vector2(960 - 250, 80)
	click_label.size = Vector2(500, 50)
	click_label.modulate.a = 0.0 # Start invisible, fade in and pulse later
	canvas_layer.add_child(click_label)
	
	# 2. Dialogue panel on the RIGHT side of the screen
	dialog_panel = Panel.new()
	dialog_panel.position = Vector2(1100, 100)
	dialog_panel.size = Vector2(760, 880)
	dialog_panel.visible = false
	
	# Stylized semi-transparent dark panel (glassmorphism feel)
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.05, 0.06, 0.09, 0.85)
	panel_style.border_color = Color(0.4, 0.45, 0.55, 0.45)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	panel_style.shadow_color = Color(0, 0, 0, 0.6)
	panel_style.shadow_size = 20
	panel_style.shadow_offset = Vector2(0, 8)
	dialog_panel.add_theme_stylebox_override("panel", panel_style)
	canvas_layer.add_child(dialog_panel)
	
	# Portrait TextureRect or procedurally rendered icon
	portrait_left = TextureRect.new()
	portrait_left.size = Vector2(72, 72)
	portrait_left.position = Vector2(40, 40)
	portrait_left.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_left.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	dialog_panel.add_child(portrait_left)
	
	# Speaker name Label next to it
	speaker_name = Label.new()
	speaker_name.add_theme_font_size_override("font_size", 26)
	speaker_name.add_theme_color_override("font_color", Color(0.95, 0.78, 0.38)) # golden amber
	speaker_name.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1.0))
	speaker_name.add_theme_constant_override("outline_size", 4)
	speaker_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	speaker_name.position = Vector2(132, 40)
	speaker_name.size = Vector2(588, 72)
	dialog_panel.add_child(speaker_name)
	
	# Separator line
	var separator = ColorRect.new()
	separator.color = Color(0.4, 0.45, 0.55, 0.35)
	separator.position = Vector2(40, 132)
	separator.size = Vector2(680, 2)
	dialog_panel.add_child(separator)
	
	# Dialog text Label
	dialog_text = Label.new()
	dialog_text.add_theme_font_size_override("font_size", 22)
	dialog_text.add_theme_color_override("font_color", Color(0.94, 0.94, 0.94))
	dialog_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1.0))
	dialog_text.add_theme_constant_override("outline_size", 4)
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.position = Vector2(40, 160)
	dialog_text.size = Vector2(680, 400)
	dialog_panel.add_child(dialog_text)
	
	# Hint label
	hint_label = Label.new()
	hint_label.text = "tıklayarak devam et"
	hint_label.add_theme_font_size_override("font_size", 16)
	hint_label.add_theme_color_override("font_color", Color(0.6, 0.62, 0.66, 0.8))
	hint_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	hint_label.add_theme_constant_override("outline_size", 3)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_label.position = Vector2(420, 810)
	hint_label.size = Vector2(300, 30)
	hint_label.visible = false
	dialog_panel.add_child(hint_label)
	
	# Choice Container
	choice_container = VBoxContainer.new()
	choice_container.position = Vector2(40, 580)
	choice_container.size = Vector2(680, 200)
	choice_container.add_theme_constant_override("separation", 15)
	choice_container.visible = false
	dialog_panel.add_child(choice_container)
	
	# 3. Setup Minigame Panel
	_setup_minigame_ui()
	
	# 4. Setup Newspaper Panel
	_setup_newspaper_ui()
	
	# 5. Setup TAB Menu Panel
	_setup_tab_menu_ui()
	
	# 6. Setup Game Over UI
	_setup_game_over_ui()
	
	# 7. Toast notification for clues
	toast_label = Label.new()
	toast_label.add_theme_font_size_override("font_size", 24)
	toast_label.add_theme_color_override("font_color", Color(0.95, 0.78, 0.38))
	toast_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1.0))
	toast_label.add_theme_constant_override("outline_size", 4)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	toast_label.position = Vector2(960 - 300, 40)
	toast_label.size = Vector2(600, 60)
	toast_label.visible = false
	canvas_layer.add_child(toast_label)
	
	# 8. Debug labels
	debug_label = Label.new()
	debug_label.text = "Day: 1 | TAB Menu: TAB key\n[DEV CHEATS]: 'P' next day | 'O' trigger panic"
	debug_label.add_theme_font_size_override("font_size", 14)
	debug_label.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8, 0.7))
	debug_label.position = Vector2(20, 20)
	debug_label.size = Vector2(400, 40)
	canvas_layer.add_child(debug_label)

	# Start fade-out process on run
	_start_fade_out()

func _load_databases() -> void:
	# Load characters
	var char_file = FileAccess.open("res://characters.txt", FileAccess.READ)
	if char_file:
		var json_text = char_file.get_as_text()
		var json = JSON.new()
		if json.parse(json_text) == OK:
			dialogue_db = json.get_data().get("game_dialogue_database", {})
	
	# Load narrative config
	var gdd_file = FileAccess.open("res://gdd.txt", FileAccess.READ)
	if gdd_file:
		var json_text = gdd_file.get_as_text()
		var json = JSON.new()
		if json.parse(json_text) == OK:
			narrative_db = json.get_data().get("game_narrative_database", {})
			
	# Initialize character records
	for cluster_name in dialogue_db:
		var char_list = dialogue_db[cluster_name]
		if typeof(char_list) == TYPE_ARRAY:
			for char_data in char_list:
				var c_id = char_data.get("character_id", "")
				var c_name = char_data.get("name", "")
				if c_id != "":
					characters[c_id] = {
						"id": c_id,
						"name": c_name,
						"health": 100.0,
						"psychology": 100.0,
						"finance": 100.0,
						"collapsed": false,
						"clues": [],
						"cluster": cluster_name
					}
	
	# Add referenced side characters dynamically
	var side_chars = {
		"30": "Ralf (Çiftçi)",
		"48": "Dr. Eric"
	}
	for sc_id in side_chars:
		if not characters.has(sc_id):
			characters[sc_id] = {
				"id": sc_id,
				"name": side_chars[sc_id],
				"health": 100.0,
				"psychology": 100.0,
				"finance": 100.0,
				"collapsed": false,
				"clues": [],
				"cluster": "cluster_other"
			}

func _setup_minigame_ui() -> void:
	minigame_panel = Panel.new()
	minigame_panel.position = Vector2((1920 - 800) / 2, (1080 - 620) / 2)
	minigame_panel.size = Vector2(800, 620)
	minigame_panel.visible = false
	
	var minigame_style = StyleBoxFlat.new()
	minigame_style.bg_color = Color(0.04, 0.05, 0.08, 0.95)
	minigame_style.border_color = Color(0.3, 0.6, 0.9, 0.6)
	minigame_style.set_border_width_all(3)
	minigame_style.set_corner_radius_all(16)
	minigame_style.shadow_color = Color(0, 0, 0, 0.8)
	minigame_style.shadow_size = 25
	minigame_panel.add_theme_stylebox_override("panel", minigame_style)
	canvas_layer.add_child(minigame_panel)
	
	minigame_title = Label.new()
	minigame_title.text = "SİNYAL ODAKLAMA: MEĞAFON FISILTILARI"
	minigame_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	minigame_title.add_theme_font_size_override("font_size", 24)
	minigame_title.add_theme_color_override("font_color", Color(0.3, 0.7, 1.0))
	minigame_title.position = Vector2(50, 30)
	minigame_title.size = Vector2(700, 40)
	minigame_panel.add_child(minigame_title)
	
	var minigame_desc = Label.new()
	minigame_desc.text = "Fısıltıyı dinlemek için imlecini 'Netlik Alanı' (sarı bölge) üzerinde tut.\nYeterli süre durmazsan fısıltı tamamen bozulacaktır."
	minigame_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	minigame_desc.add_theme_font_size_override("font_size", 16)
	minigame_desc.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
	minigame_desc.position = Vector2(50, 80)
	minigame_desc.size = Vector2(700, 50)
	minigame_panel.add_child(minigame_desc)
	
	wave_control = Control.new()
	wave_control.custom_minimum_size = Vector2(700, 300)
	wave_control.position = Vector2(50, 160)
	wave_control.draw.connect(_on_wave_control_draw)
	minigame_panel.add_child(wave_control)
	
	# Progress bar for hold time
	minigame_progress = ProgressBar.new()
	minigame_progress.min_value = 0.0
	minigame_progress.max_value = 3.0
	minigame_progress.value = 0.0
	minigame_progress.show_percentage = false
	minigame_progress.position = Vector2(50, 490)
	minigame_progress.size = Vector2(700, 20)
	
	var progress_fill = StyleBoxFlat.new()
	progress_fill.bg_color = Color(0.2, 0.8, 0.4)
	progress_fill.set_corner_radius_all(6)
	var progress_bg = StyleBoxFlat.new()
	progress_bg.bg_color = Color(0.1, 0.12, 0.15)
	progress_bg.set_corner_radius_all(6)
	minigame_progress.add_theme_stylebox_override("fill", progress_fill)
	minigame_progress.add_theme_stylebox_override("background", progress_bg)
	minigame_panel.add_child(minigame_progress)
	
	var progress_label = Label.new()
	progress_label.text = "Sinyal Kararlılığı"
	progress_label.add_theme_font_size_override("font_size", 14)
	progress_label.add_theme_color_override("font_color", Color(0.6, 0.8, 0.6))
	progress_label.position = Vector2(50, 515)
	minigame_panel.add_child(progress_label)
	
	minigame_timer_label = Label.new()
	minigame_timer_label.text = "Kalan Süre: 7.0s"
	minigame_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	minigame_timer_label.add_theme_font_size_override("font_size", 16)
	minigame_timer_label.add_theme_color_override("font_color", Color(0.9, 0.4, 0.4))
	minigame_timer_label.position = Vector2(500, 515)
	minigame_timer_label.size = Vector2(250, 30)
	minigame_panel.add_child(minigame_timer_label)

func _setup_newspaper_ui() -> void:
	newspaper_panel = Panel.new()
	newspaper_panel.position = Vector2(0, 0)
	newspaper_panel.size = Vector2(1920, 1080)
	newspaper_panel.visible = false
	
	var paper_style = StyleBoxFlat.new()
	paper_style.bg_color = Color(0.92, 0.88, 0.82, 1.0) # Warm aged paper tone
	paper_style.border_color = Color(0.3, 0.28, 0.25, 0.8)
	paper_style.set_border_width_all(8)
	newspaper_panel.add_theme_stylebox_override("panel", paper_style)
	canvas_layer.add_child(newspaper_panel)
	
	# Newspaper Header Block
	var header_box = VBoxContainer.new()
	header_box.position = Vector2(100, 60)
	header_box.size = Vector2(1720, 160)
	header_box.add_theme_constant_override("separation", 5)
	newspaper_panel.add_child(header_box)
	
	news_title = Label.new()
	news_title.text = "LİMAN POSTASI"
	news_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	news_title.add_theme_font_size_override("font_size", 64)
	news_title.add_theme_color_override("font_color", Color(0.12, 0.11, 0.1))
	header_box.add_child(news_title)
	
	news_subtitle = Label.new()
	news_subtitle.text = "Fenerin Fısıldadığı Sırlar, Kasabanın Kaderini Belirliyor"
	news_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	news_subtitle.add_theme_font_size_override("font_size", 18)
	news_subtitle.add_theme_color_override("font_color", Color(0.3, 0.28, 0.25))
	header_box.add_child(news_subtitle)
	
	var sep_top = ColorRect.new()
	sep_top.color = Color(0.12, 0.11, 0.1, 0.8)
	sep_top.custom_minimum_size = Vector2(0, 4)
	header_box.add_child(sep_top)
	
	news_date = Label.new()
	news_date.text = "Sayı: 1 | Fiyatı: 1 Kuruş | Hava: Bulutlu, Sisli"
	news_date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	news_date.add_theme_font_size_override("font_size", 14)
	news_date.add_theme_color_override("font_color", Color(0.4, 0.38, 0.35))
	header_box.add_child(news_date)
	
	var sep_bottom = ColorRect.new()
	sep_bottom.color = Color(0.12, 0.11, 0.1, 0.8)
	sep_bottom.custom_minimum_size = Vector2(0, 4)
	header_box.add_child(sep_bottom)
	
	# Headline Container
	headline_container = VBoxContainer.new()
	headline_container.position = Vector2(150, 260)
	headline_container.size = Vector2(1620, 640)
	headline_container.add_theme_constant_override("separation", 30)
	newspaper_panel.add_child(headline_container)
	
	# Next Day Button
	news_next_btn = Button.new()
	news_next_btn.text = "Yeni Güne Başla"
	news_next_btn.position = Vector2(1920 / 2 - 150, 930)
	news_next_btn.size = Vector2(300, 60)
	news_next_btn.add_theme_font_size_override("font_size", 20)
	
	var btn_style_normal = StyleBoxFlat.new()
	btn_style_normal.bg_color = Color(0.2, 0.18, 0.16)
	btn_style_normal.set_corner_radius_all(8)
	btn_style_normal.set_border_width_all(2)
	btn_style_normal.border_color = Color(0.1, 0.08, 0.06)
	news_next_btn.add_theme_stylebox_override("normal", btn_style_normal)
	
	var btn_style_hover = StyleBoxFlat.new()
	btn_style_hover.bg_color = Color(0.3, 0.28, 0.25)
	btn_style_hover.set_corner_radius_all(8)
	btn_style_hover.set_border_width_all(2)
	btn_style_hover.border_color = Color(0.1, 0.08, 0.06)
	news_next_btn.add_theme_stylebox_override("hover", btn_style_hover)
	
	news_next_btn.pressed.connect(_on_newspaper_next_day)
	newspaper_panel.add_child(news_next_btn)

func _setup_tab_menu_ui() -> void:
	tab_menu_panel = Panel.new()
	tab_menu_panel.position = Vector2(0, 0)
	tab_menu_panel.size = Vector2(1920, 1080)
	tab_menu_panel.visible = false
	
	var tab_bg = StyleBoxFlat.new()
	tab_bg.bg_color = Color(0.04, 0.06, 0.1, 0.94)
	tab_bg.border_color = Color(0.2, 0.3, 0.5, 0.3)
	tab_bg.set_border_width_all(4)
	tab_menu_panel.add_theme_stylebox_override("panel", tab_bg)
	canvas_layer.add_child(tab_menu_panel)
	
	# Tab Buttons
	var button_hbox = HBoxContainer.new()
	button_hbox.position = Vector2(100, 50)
	button_hbox.size = Vector2(1720, 60)
	button_hbox.add_theme_constant_override("separation", 20)
	tab_menu_panel.add_child(button_hbox)
	
	var tab_btn_style_active = StyleBoxFlat.new()
	tab_btn_style_active.bg_color = Color(0.15, 0.25, 0.45)
	tab_btn_style_active.set_corner_radius_all(8)
	
	var tab_btn_style_inactive = StyleBoxFlat.new()
	tab_btn_style_inactive.bg_color = Color(0.08, 0.12, 0.2)
	tab_btn_style_inactive.set_corner_radius_all(8)
	
	tab_registry_btn = Button.new()
	tab_registry_btn.text = "Karakter Kayıtları (Registry)"
	tab_registry_btn.custom_minimum_size = Vector2(300, 0)
	tab_registry_btn.add_theme_font_size_override("font_size", 18)
	tab_registry_btn.add_theme_stylebox_override("normal", tab_btn_style_active)
	tab_registry_btn.pressed.connect(func(): _show_tab_page(0))
	button_hbox.add_child(tab_registry_btn)
	
	tab_board_btn = Button.new()
	tab_board_btn.text = "Dedektif Mantar Panosu (Board)"
	tab_board_btn.custom_minimum_size = Vector2(300, 0)
	tab_board_btn.add_theme_font_size_override("font_size", 18)
	tab_board_btn.add_theme_stylebox_override("normal", tab_btn_style_inactive)
	tab_board_btn.pressed.connect(func(): _show_tab_page(1))
	button_hbox.add_child(tab_board_btn)
	
	var tab_hint_esc = Label.new()
	tab_hint_esc.text = "Kapatmak için TAB tuşuna bas"
	tab_hint_esc.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tab_hint_esc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tab_hint_esc.add_theme_font_size_override("font_size", 14)
	tab_hint_esc.add_theme_color_override("font_color", Color(0.5, 0.6, 0.8, 0.8))
	button_hbox.add_child(tab_hint_esc)
	tab_hint_esc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	# Page 1: Scroll & Grid for Registry
	registry_container = ScrollContainer.new()
	registry_container.position = Vector2(100, 140)
	registry_container.size = Vector2(1720, 840)
	tab_menu_panel.add_child(registry_container)
	
	registry_grid = GridContainer.new()
	registry_grid.columns = 4
	registry_grid.add_theme_constant_override("h_separation", 30)
	registry_grid.add_theme_constant_override("v_separation", 30)
	registry_container.add_child(registry_grid)
	
	# Page 2: Scroll & Grid for Detective Board
	board_container = ScrollContainer.new()
	board_container.position = Vector2(100, 140)
	board_container.size = Vector2(1720, 840)
	board_container.visible = false
	tab_menu_panel.add_child(board_container)
	
	board_grid = GridContainer.new()
	board_grid.columns = 3
	board_grid.add_theme_constant_override("h_separation", 40)
	board_grid.add_theme_constant_override("v_separation", 40)
	board_container.add_child(board_grid)
	
	# Details modal inside TAB overlay
	char_detail_panel = Panel.new()
	char_detail_panel.position = Vector2((1920 - 700) / 2, (1080 - 500) / 2)
	char_detail_panel.size = Vector2(700, 500)
	char_detail_panel.visible = false
	
	var detail_style = StyleBoxFlat.new()
	detail_style.bg_color = Color(0.06, 0.09, 0.15, 0.98)
	detail_style.border_color = Color(0.3, 0.5, 0.8, 0.8)
	detail_style.set_border_width_all(2)
	detail_style.set_corner_radius_all(12)
	char_detail_panel.add_theme_stylebox_override("panel", detail_style)
	tab_menu_panel.add_child(char_detail_panel)
	
	detail_content = Label.new()
	detail_content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_content.add_theme_font_size_override("font_size", 18)
	detail_content.position = Vector2(40, 40)
	detail_content.size = Vector2(620, 360)
	char_detail_panel.add_child(detail_content)
	
	detail_close_btn = Button.new()
	detail_close_btn.text = "Kapat"
	detail_close_btn.position = Vector2(700 / 2 - 60, 420)
	detail_close_btn.size = Vector2(120, 40)
	detail_close_btn.pressed.connect(func(): char_detail_panel.visible = false)
	char_detail_panel.add_child(detail_close_btn)

func _setup_game_over_ui() -> void:
	game_over_panel = Panel.new()
	game_over_panel.position = Vector2(0, 0)
	game_over_panel.size = Vector2(1920, 1080)
	game_over_panel.visible = false
	
	var go_style = StyleBoxFlat.new()
	go_style.bg_color = Color(0.12, 0.02, 0.02, 0.96)
	go_style.border_color = Color(0.8, 0.1, 0.1, 0.8)
	go_style.set_border_width_all(6)
	game_over_panel.add_theme_stylebox_override("panel", go_style)
	canvas_layer.add_child(game_over_panel)
	
	game_over_title = Label.new()
	game_over_title.text = "FENER SÖNDÜ"
	game_over_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_title.add_theme_font_size_override("font_size", 72)
	game_over_title.add_theme_color_override("font_color", Color(0.9, 0.1, 0.1))
	game_over_title.position = Vector2(0, 250)
	game_over_title.size = Vector2(1920, 100)
	game_over_panel.add_child(game_over_title)
	
	game_over_desc = Label.new()
	game_over_desc.text = "Kasaba karanlığa gömüldü..."
	game_over_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game_over_desc.add_theme_font_size_override("font_size", 24)
	game_over_desc.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	game_over_desc.position = Vector2(1920 / 2 - 400, 380)
	game_over_desc.size = Vector2(800, 200)
	game_over_panel.add_child(game_over_desc)
	
	game_over_btn = Button.new()
	game_over_btn.text = "Yeniden Dene"
	game_over_btn.position = Vector2(1920 / 2 - 120, 650)
	game_over_btn.size = Vector2(240, 60)
	game_over_btn.add_theme_font_size_override("font_size", 20)
	game_over_btn.pressed.connect(_reset_game)
	game_over_panel.add_child(game_over_btn)

func _start_fade_out() -> void:
	var tween = create_tween()
	tween.tween_property(dark_overlay, "color", Color(0, 0, 0, 0.0), 2.5)
	await tween.finished
	is_fade_finished = true
	
	click_label.modulate.a = 0.2
	pulse_tween = create_tween().set_loops()
	pulse_tween.tween_property(click_label, "modulate:a", 1.0, 1.25)
	pulse_tween.tween_property(click_label, "modulate:a", 0.2, 1.25)

# --- PROCESS & PROCESS-ONLY (WAVEFORM ANIMATION) ---
func _process(delta: float) -> void:
	if is_minigame_active:
		minigame_time_passed += delta
		minigame_time_left -= delta
		
		# Move Clarity Zone
		clarity_zone_x += clarity_zone_speed * delta * clarity_zone_dir
		if clarity_zone_x < 50:
			clarity_zone_x = 50
			clarity_zone_dir = 1
		elif clarity_zone_x + clarity_zone_width > 650:
			clarity_zone_x = 650 - clarity_zone_width
			clarity_zone_dir = -1
			
		# Check overlap
		var local_mouse = wave_control.get_local_mouse_position()
		if local_mouse.x >= clarity_zone_x and local_mouse.x <= clarity_zone_x + clarity_zone_width:
			if local_mouse.y >= 0 and local_mouse.y <= wave_control.size.y:
				minigame_held_time += delta
				
		# Update UI
		minigame_progress.value = minigame_held_time
		minigame_timer_label.text = "Kalan Süre: %.1fs" % max(0.0, minigame_time_left)
		
		# Redraw Wave
		wave_control.queue_redraw()
		
		# Check End of Minigame
		if minigame_held_time >= 3.0:
			_minigame_finished("success")
		elif minigame_time_left <= 0.0:
			if minigame_held_time >= 1.5:
				_minigame_finished("partial")
			else:
				_minigame_finished("failure")

func _on_wave_control_draw() -> void:
	var width = wave_control.size.x
	var height = wave_control.size.y
	
	# Draw background inside wave
	wave_control.draw_rect(Rect2(0, 0, width, height), Color(0.03, 0.04, 0.07, 1.0))
	
	# Draw center line
	wave_control.draw_line(Vector2(0, height / 2), Vector2(width, height / 2), Color(0.2, 0.25, 0.3, 0.5), 1.5)
	
	# Draw Clarity Zone
	wave_control.draw_rect(Rect2(clarity_zone_x, 0, clarity_zone_width, height), Color(0.95, 0.78, 0.38, 0.25))
	wave_control.draw_line(Vector2(clarity_zone_x, 0), Vector2(clarity_zone_x, height), Color(0.95, 0.78, 0.38, 0.7), 2.0)
	wave_control.draw_line(Vector2(clarity_zone_x + clarity_zone_width, 0), Vector2(clarity_zone_x + clarity_zone_width, height), Color(0.95, 0.78, 0.38, 0.7), 2.0)
	
	# Calculate Noise level based on cursor distance
	var local_mouse = wave_control.get_local_mouse_position()
	var cz_center = clarity_zone_x + clarity_zone_width / 2.0
	var dist = abs(local_mouse.x - cz_center)
	var noise_factor = clamp(dist / 350.0, 0.0, 1.0)
	
	# Generate points for Waveform
	var points: Array[Vector2] = []
	var step = 2.0
	var t = minigame_time_passed
	
	for x in range(0, int(width), int(step)):
		var val = sin(x * 0.03 + t * 6.0) * 40.0
		val += sin(x * 0.08 - t * 4.0) * 15.0
		# Apply static noise
		if noise_factor > 0.1:
			var rand_offset = (randf() - 0.5) * 80.0 * noise_factor
			val += rand_offset
			
		var y = height / 2.0 + val
		points.append(Vector2(x, y))
		
	# Draw Waveform line
	wave_control.draw_polyline(points, Color(0.3, 0.65, 0.95, 0.8), 2.0)

# --- GAMEPLAY LOGIC ---
func _input(event: InputEvent) -> void:
	# Toggle TAB Menu (Directly checks physical key to avoid focus cycling)
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		if day_phase == "WHISPER" or day_phase == "NEWSPAPER":
			_toggle_tab_menu()
			get_viewport().set_input_as_handled()
			return
			
	# Dev Cheats
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_P: # Skip day
			if day_phase == "WHISPER":
				current_whisper_idx = daily_whispers.size()
				_start_next_whisper()
		elif event.keycode == KEY_O: # Trigger crisis state
			for c_id in characters:
				characters[c_id]["psychology"] = 35.0
			_show_toast("DEV: Tüm psikolojiler kriz seviyesine düşürüldü!")
			
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
		
	if day_phase == "INTRO":
		if not is_dialog_open:
			# Player must click on the LEFT half of the screen (x < 960) to begin
			if is_fade_finished and event.position.x < 960:
				_begin_dialog()
		else:
			if choice_container.visible:
				return
			if is_animating:
				_skip_typewriter()
				if is_dialog_finished: # stay transition is active
					_on_intro_typing_completed()
			elif not is_dialog_finished:
				_advance_dialog()
				
	elif day_phase == "WHISPER":
		if not is_minigame_active and is_dialog_open:
			if choice_container.visible:
				return
			if is_animating:
				_skip_typewriter()
				_show_whisper_choices(current_whisper_data)

func _begin_dialog() -> void:
	is_dialog_open = true
	if pulse_tween:
		pulse_tween.kill()
	click_label.visible = false
	
	dialog_panel.visible = true
	dialog_panel.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(dialog_panel, "modulate:a", 1.0, 0.4)
	await tween.finished
	
	_show_intro_line(0)

func _show_intro_line(idx: int) -> void:
	intro_index = idx
	if idx >= intro_dialog_lines.size():
		_show_intro_choices()
		return
		
	var line = intro_dialog_lines[idx]
	var speaker = line["speaker"]
	var text = line["text"]
	
	if speaker == "kuba":
		speaker_name.text = "Kuba"
	elif speaker == "turk":
		speaker_name.text = "Türk"
	else:
		speaker_name.text = "Sistem"
	
	# Clear old procedural nodes
	for child in portrait_left.get_children():
		child.queue_free()
	
	if speaker == "kuba":
		portrait_left.texture = load("res://kuba.jpg")
		portrait_left.visible = true
	elif speaker == "turk":
		portrait_left.texture = load("res://turk.jpg")
		portrait_left.visible = true
	else:
		portrait_left.texture = null
		portrait_left.visible = false
	
	dialog_text.text = text
	dialog_text.visible_characters = 0
	is_animating = true
	hint_label.visible = false
	
	if typewriter_tween:
		typewriter_tween.kill()
		
	typewriter_tween = create_tween()
	var char_count = text.length()
	var duration = char_count * 0.03
	typewriter_tween.tween_property(dialog_text, "visible_characters", char_count, duration).from(0)
	typewriter_tween.finished.connect(func():
		is_animating = false
		hint_label.visible = true
	)

func _advance_dialog() -> void:
	_show_intro_line(intro_index + 1)

func _show_intro_choices() -> void:
	hint_label.visible = false
	choice_container.visible = true
	
	for child in choice_container.get_children():
		child.queue_free()
		
	var choices = [
		{"text": "Lighthouse'dan ayrıl. Bu senin işin değil. (Son 1: Kaçış)", "id": "leave"},
		{"text": "Kal. En azından bir kez dene.", "id": "stay"}
	]
	
	for c in choices:
		var btn = Button.new()
		btn.text = c["text"]
		btn.add_theme_font_size_override("font_size", 18)
		btn.custom_minimum_size = Vector2(0, 52)
		_style_button(btn)
		
		var choice_id = c["id"]
		btn.pressed.connect(func(): _on_intro_choice_selected(choice_id))
		choice_container.add_child(btn)

func _on_intro_choice_selected(choice_id: String) -> void:
	choice_container.visible = false
	
	if choice_id == "leave":
		is_dialog_finished = true
		if typewriter_tween:
			typewriter_tween.kill()
		var tween = create_tween()
		tween.tween_property(dark_overlay, "color", Color(0, 0, 0, 1.0), 2.0)
		await tween.finished
		_trigger_game_over("Kaçmayı seçtin. Fener başka bir bekçi aramaya koyuldu...")
	elif choice_id == "stay":
		is_dialog_finished = true
		speaker_name.text = ""
		portrait_left.visible = false
		
		var final_text = "Çantayı bıraktın. Pencereye yaklaştın..."
		dialog_text.text = final_text
		dialog_text.visible_characters = 0
		is_animating = true
		
		if typewriter_tween:
			typewriter_tween.kill()
			
		typewriter_tween = create_tween()
		var char_count = final_text.length()
		var duration = char_count * 0.03
		typewriter_tween.tween_property(dialog_text, "visible_characters", char_count, duration).from(0)
		typewriter_tween.finished.connect(func():
			if is_animating: # If not already skipped/killed
				_on_intro_typing_completed()
		)

func _on_intro_typing_completed() -> void:
	if is_starting_gameplay:
		return
	is_starting_gameplay = true
	is_animating = false
	
	# Cinematic transition to start gameplay automatically
	await get_tree().create_timer(1.5).timeout
	var fade_tween = create_tween()
	fade_tween.tween_property(dialog_panel, "modulate:a", 0.0, 0.5)
	await fade_tween.finished
	
	dialog_panel.visible = false
	dialog_panel.modulate.a = 1.0
	_start_gameplay()

func _style_button(btn: Button) -> void:
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.1, 0.13, 0.18, 0.9)
	normal_style.border_color = Color(0.4, 0.45, 0.55, 0.5)
	normal_style.set_border_width_all(1)
	normal_style.set_corner_radius_all(8)
	normal_style.content_margin_left = 20
	btn.add_theme_stylebox_override("normal", normal_style)
	
	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = Color(0.16, 0.2, 0.28, 0.95)
	hover_style.border_color = Color(0.7, 0.78, 0.9, 0.8)
	hover_style.set_border_width_all(2)
	hover_style.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("hover", hover_style)
	
	btn.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))

# --- MAIN GAMEPLAY LOOP ---
func _start_gameplay() -> void:
	day_phase = "WHISPER"
	current_day = 1
	_generate_daily_whispers()
	_start_next_whisper()

func _generate_daily_whispers() -> void:
	daily_whispers.clear()
	current_whisper_idx = 0
	
	# Priority 1: Check Sanity Loop (moral_debt > 3)
	if moral_debt > 3 and not completed_story_nodes.has("kuba_memory_1"):
		var loop_nodes = narrative_db.get("kuba_sanity_loops", [])
		if loop_nodes.size() > 0:
			var sn = loop_nodes[0].duplicate()
			sn["node_id"] = "kuba_memory_1"
			sn["character_id"] = "19"
			sn["character_name"] = "Megafon (Geçmiş)"
			sn["is_sanity_loop"] = true
			daily_whispers.append(sn)
			
	# Priority 2: Check Low Psychology Desperation Triggers
	for c_id in characters:
		var c = characters[c_id]
		if c["psychology"] < 40 and not c["collapsed"] and not escaped_characters.has(c_id):
			# Add desperation whisper
			var sbox_triggers = narrative_db.get("sandbox_stat_triggers", [])
			if sbox_triggers.size() > 0:
				var template = sbox_triggers[0].get("dynamic_whisper", {}).duplicate()
				template["node_id"] = "desperation_" + c_id
				template["character_id"] = c_id
				template["character_name"] = c["name"]
				template["is_desperation"] = true
				
				# Format text dynamically
				template["whisper_text"] = template["whisper_text"].replace("[TARGET_NAME]", c["name"])
				for ch in template["choices"]:
					ch["consequence_headline"] = ch["consequence_headline"].replace("[TARGET_NAME]", c["name"])
				daily_whispers.append(template)
				break # limit to 1 desperation whisper per day
				
	# Priority 3: Check Active Story Chapters
	var story_chapters = narrative_db.get("story_chapters", {})
	for chap_id in story_chapters:
		var nodes = story_chapters[chap_id].get("nodes", [])
		for node in nodes:
			var n_id = node.get("node_id", "")
			if completed_story_nodes.has(n_id):
				continue
			
			var trigger = node.get("trigger", "")
			var is_triggered = false
			
			if trigger.contains("Kavga") and highlighted_keywords.has("Kavga"):
				is_triggered = true
			elif trigger.contains("Follows henrik_node_1 -> DENY_FORCE_TRUTH") and completed_story_nodes.has("henrik_node_1_DENY_FORCE_TRUTH"):
				is_triggered = true
			elif trigger.contains("Grete reports bruises") and (highlighted_keywords.has("morluklar") or current_day > 5):
				is_triggered = true
			elif trigger.contains("Follows domestic_node_1 -> GRANT_ESCAPE") and completed_story_nodes.has("domestic_node_1_GRANT_ESCAPE"):
				is_triggered = true
				
			if is_triggered and not daily_whispers.any(func(x): return x.get("node_id") == n_id):
				var node_data = node.duplicate()
				node_data["is_story_node"] = true
				daily_whispers.append(node_data)
				
	# Priority 4: Fill with Routine Scenarios from Dialogue DB
	var available_chars = []
	for cluster_name in dialogue_db:
		var list = dialogue_db[cluster_name]
		for c_data in list:
			var c_id = c_data.get("character_id", "")
			if characters.has(c_id) and not characters[c_id]["collapsed"] and not escaped_characters.has(c_id):
				# Don't add if already in today's whispers
				var already_queued = daily_whispers.any(func(x): return x.get("character_id") == c_id)
				if not already_queued:
					available_chars.append(c_data)
					
	available_chars.shuffle()
	while daily_whispers.size() < 3 and available_chars.size() > 0:
		var raw_char = available_chars.pop_back()
		var c_id = raw_char.get("character_id", "")
		var c_name = raw_char.get("name", "")
		
		# Select appropriate scenario condition
		var condition = "routine_early_game"
		var c_finance = characters[c_id]["finance"]
		
		if c_finance < 40 and raw_char.get("scenarios", []).any(func(x): return x.get("condition") == "maddi_critical_low"):
			condition = "maddi_critical_low"
		elif c_id == "1" and completed_story_nodes.has("emil_left_school_flag"): # Emil dropped school
			condition = "emil_left_school"
		elif c_id == "2" and current_day > 7 and not escaped_characters.has("2"):
			condition = "pavel_escape_ready"
			
		var scenario = null
		for scen in raw_char.get("scenarios", []):
			if scen.get("condition") == condition:
				scenario = scen.duplicate()
				break
		if not scenario and raw_char.get("scenarios", []).size() > 0:
			scenario = raw_char["scenarios"][0].duplicate() # fallback to first
			
		if scenario:
			scenario["character_id"] = c_id
			scenario["character_name"] = c_name
			scenario["condition"] = condition
			scenario["is_routine"] = true
			daily_whispers.append(scenario)
			
	# absolute fallback in case list is still small
	if daily_whispers.size() < 3:
		# Just inject background lore or generic
		var lore_array = dialogue_db.get("kuba_background_lore", [])
		if lore_array.size() > 0:
			var lr = lore_array[0].duplicate()
			lr["character_id"] = "kuba_lore"
			lr["character_name"] = "Bilinmeyen Ses"
			lr["is_lore"] = true
			daily_whispers.append(lr)

func _start_next_whisper() -> void:
	if current_whisper_idx >= daily_whispers.size():
		# All whispers for the day are finished
		_start_evening_transition()
		return
		
	current_whisper_data = daily_whispers[current_whisper_idx]
	_start_minigame(current_whisper_data)

func _start_minigame(whisper_data: Dictionary) -> void:
	is_minigame_active = true
	minigame_time_left = 7.0
	minigame_held_time = 0.0
	minigame_time_passed = 0.0
	minigame_progress.value = 0.0
	
	dialog_panel.visible = false
	minigame_panel.visible = true
	
	# Adjust difficulty depending on day
	clarity_zone_speed = 150.0 + (current_day * 8.0)
	clarity_zone_width = max(70.0, 120.0 - (current_day * 4.0))

func _minigame_finished(success_level: String) -> void:
	is_minigame_active = false
	minigame_panel.visible = false
	minigame_success_level = success_level
	
	# Open dialog panel
	dialog_panel.visible = true
	_show_whisper(current_whisper_data)

func _show_whisper(whisper_data: Dictionary) -> void:
	is_dialog_open = true
	var char_id = whisper_data.get("character_id", "")
	var name = whisper_data.get("character_name", "Fısıltı")
	var text = whisper_data.get("whisper_text", "")
	
	speaker_name.text = name
	
	# Clear old procedural nodes
	for child in portrait_left.get_children():
		child.queue_free()
		
	if name == "Kuba":
		portrait_left.texture = load("res://kuba.jpg")
		portrait_left.visible = true
	elif name == "Türk" or name == "Turk":
		portrait_left.texture = load("res://turk.jpg")
		portrait_left.visible = true
	else:
		# Procedural Avatar gradient background based on character name hash
		var char_color = _get_character_color(name)
		var initials = _get_initials(name)
		_draw_procedural_avatar(initials, char_color)
	
	# Distort text based on success level
	var final_text = text
	if minigame_success_level == "failure":
		final_text = _scramble_text_completely(text)
	elif minigame_success_level == "partial":
		final_text = _scramble_text_partial(text)
		
	dialog_text.text = final_text
	dialog_text.visible_characters = 0
	is_animating = true
	hint_label.visible = false
	
	if typewriter_tween:
		typewriter_tween.kill()
		
	typewriter_tween = create_tween()
	var char_count = final_text.length()
	var duration = char_count * 0.03
	typewriter_tween.tween_property(dialog_text, "visible_characters", char_count, duration).from(0)
	typewriter_tween.finished.connect(func():
		is_animating = false
		_show_whisper_choices(whisper_data)
	)

func _show_whisper_choices(whisper_data: Dictionary) -> void:
	hint_label.visible = false
	choice_container.visible = true
	
	for child in choice_container.get_children():
		child.queue_free()
		
	# Populate choices
	if whisper_data.has("is_story_node") or whisper_data.has("is_sanity_loop") or whisper_data.has("is_desperation"):
		var choices = whisper_data.get("choices", [])
		for idx in range(choices.size()):
			var choice = choices[idx]
			var btn = Button.new()
			btn.text = choice.get("choice_text", "Seçim")
			btn.add_theme_font_size_override("font_size", 16)
			btn.custom_minimum_size = Vector2(0, 52)
			_style_button(btn)
			
			btn.pressed.connect(func(): _on_whisper_choice_selected(idx, choice))
			choice_container.add_child(btn)
	else:
		# Routine or Lore Node -> generic Grant/Deny
		var btn_grant = Button.new()
		btn_grant.text = "Dileği Kabul Et (Grant)"
		btn_grant.add_theme_font_size_override("font_size", 16)
		btn_grant.custom_minimum_size = Vector2(0, 52)
		_style_button(btn_grant)
		btn_grant.pressed.connect(func(): _on_routine_choice_selected(true))
		choice_container.add_child(btn_grant)
		
		var btn_deny = Button.new()
		btn_deny.text = "Dileği Reddet (Deny)"
		btn_deny.add_theme_font_size_override("font_size", 16)
		btn_deny.custom_minimum_size = Vector2(0, 52)
		_style_button(btn_deny)
		btn_deny.pressed.connect(func(): _on_routine_choice_selected(false))
		choice_container.add_child(btn_deny)

func _on_whisper_choice_selected(choice_idx: int, choice_data: Dictionary) -> void:
	choice_container.visible = false
	
	# Complete Node
	var node_id = current_whisper_data.get("node_id", "")
	completed_story_nodes.append(node_id)
	
	# Track selection path
	var choice_type = choice_data.get("choice_type", "")
	if choice_type != "":
		completed_story_nodes.append(node_id + "_" + choice_type)
		
	# Apply stat effects
	var effects = choice_data.get("stat_effects", {})
	
	# Character effects
	var char_effs = effects.get("character_effects", [])
	for eff in char_effs:
		var target_id = eff.get("character_id", "")
		if target_id == "TARGET":
			target_id = current_whisper_data.get("character_id", "")
			
		var stat = eff.get("stat", "")
		var val = eff.get("value", 0.0)
		
		if characters.has(target_id) and stat != "":
			characters[target_id][stat.to_lower()] = clamp(characters[target_id][stat.to_lower()] + val, 0.0, 100.0)
			
	# Global effects
	if effects.has("moral_debt_change"):
		moral_debt += effects.get("moral_debt_change", 0)
	if effects.has("kuba_sanity"):
		kuba_sanity = clamp(kuba_sanity + effects.get("kuba_sanity", 0.0), 0.0, 100.0)
	if effects.has("town_attunement"):
		town_attunement = clamp(town_attunement + effects.get("town_attunement", 0.0), -100.0, 100.0)
		
	# Queue Headline
	var headline = choice_data.get("consequence_headline", "")
	if headline != "":
		consequence_headlines_queue.append(headline)
		
	# Show Consequence text
	var consequence_text = choice_data.get("consequence_text", "")
	if consequence_text == "":
		consequence_text = choice_data.get("choice_text", "") + " kararı verildi. Kasaba bu kararla yankılanacak."
		
	_show_consequence_and_advance(consequence_text)

func _on_routine_choice_selected(is_granted: bool) -> void:
	choice_container.visible = false
	
	var char_id = current_whisper_data.get("character_id", "")
	var name = current_whisper_data.get("character_name", "")
	var cond = current_whisper_data.get("condition", "routine_early_game")
	
	# Apply standard routine consequences
	var consequence_text = ""
	var headline = ""
	
	if is_granted:
		consequence_text = current_whisper_data.get("grant_dialogue", "Kabul edildi.")
		headline = "%s fenerin getirdiği berekete şükrediyor." % name
		
		# Custom stat effects based on character
		if char_id == "1": # Marta Voss
			_mod_stat("1", "psychology", 15)
			_mod_stat("1", "health", 15)
			_mod_stat("1", "finance", 10)
			_mod_stat("16", "psychology", -15) # Gregor Wolff angry
			headline = "Limanın Bereketi: Marta Voss'un Ağları Balıkla Doldu."
		elif char_id == "2": # Emil Voss
			_mod_stat("2", "finance", 20)
			_mod_stat("2", "psychology", 10)
			_mod_stat("1", "finance", 15)
			_mod_stat("1", "psychology", -10)
			headline = "Genç Balıkçının Şansı: Emil Voss Seferden Kasa Dolusu Balıkla Döndü."
			if cond == "pavel_escape_ready":
				escaped_characters.append("2")
				headline = "Şehre Kaçış: Emil Voss ve Pavel Kern Kasabadan Trenle Kaçtı."
		elif char_id == "4": # Joao
			_mod_stat("4", "psychology", 25)
			_mod_stat("4", "health", 15)
			_mod_stat("1", "psychology", -15)
			headline = "Limanın Yaşlı Balıkçısı Joao Ferreira Alkolü Bıraktı, Kiliseye Bağış Yaptı."
		elif char_id == "9": # Viktor Haas
			_mod_stat("9", "finance", 30)
			_mod_stat("9", "psychology", 20)
			_mod_stat("41", "psychology", -10)
			headline = "Belediye Tescili Onaylandı: Viktor Haas Feneri Turizme Açıyor."
		elif char_id == "34": # Mary Hickford
			_mod_stat("34", "health", 20)
			_mod_stat("34", "psychology", 15)
			_mod_stat("35", "psychology", 20)
			headline = "James Hickford Terfi Etti, Kiraz Sokak'ta Huzurlu Günler Başladı."
		elif char_id == "35": # James Hickford
			_mod_stat("35", "finance", 20)
			_mod_stat("35", "psychology", 20)
			_mod_stat("34", "health", 15)
			headline = "Fabrikada Yeni Sözleşme: James Hickford İşini Korudu."
		else:
			# Default Grant
			_mod_stat(char_id, "psychology", 15)
			_mod_stat(char_id, "finance", 10)
	else:
		consequence_text = current_whisper_data.get("deny_dialogue", "Reddedildi.")
		headline = "%s dileğinin fener tarafından duyulmadığını düşünüyor." % name
		
		# Custom stat effects on Deny
		if char_id == "1":
			_mod_stat("1", "psychology", -20)
			_mod_stat("1", "finance", -15)
			headline = "Liman Mahallesinde Çaresizlik: Marta Voss Borçları Yüzünden Sokakta Kalabilir."
			completed_story_nodes.append("emil_left_school_flag")
		elif char_id == "2":
			_mod_stat("2", "psychology", -20)
			_mod_stat("1", "psychology", 10)
			headline = "Sıralarda Sessizlik: Emil Voss Okula Geri Döndü Ama Aklı Hala Kaçışta."
			if cond == "pavel_escape_ready":
				_mod_stat("2", "psychology", -30)
				_mod_stat("5", "psychology", 15)
				headline = "Kaçış Girişimi Başarısız: Emil ve Pavel İstasyon Yolunda Yakalandı."
		elif char_id == "4":
			_mod_stat("4", "psychology", -20)
			_mod_stat("4", "health", -20)
			headline = "Barda Ağır Gece: Joao Ferreira Kurt'un Barında Sızmış Halde Bulundu."
		elif char_id == "9":
			_mod_stat("9", "finance", -40)
			_mod_stat("9", "psychology", -30)
			_mod_stat("17", "psychology", 25)
			headline = "Şok Haber! Gazeteci Leila Öz Yolsuzluk Dosyasını Patlattı."
		elif char_id == "34":
			_mod_stat("34", "health", -35)
			_mod_stat("34", "psychology", -20)
			_mod_stat("35", "psychology", -10)
			headline = "Hickford Evinde Kavga: Mary Hickford'ın Yaralandığı Söyleniyor."
		elif char_id == "35":
			_mod_stat("35", "finance", -30)
			_mod_stat("35", "psychology", -30)
			_mod_stat("34", "health", -25)
			headline = "James Hickford İşten Çıkarıldı! Kiraz Sokak'ta Gerilim Tırmanıyor."
		else:
			# Default Deny
			_mod_stat(char_id, "psychology", -15)
			_mod_stat(char_id, "health", -10)
			
	consequence_headlines_queue.append(headline)
	_show_consequence_and_advance(consequence_text)

func _mod_stat(char_id: String, stat: String, val: float) -> void:
	if characters.has(char_id):
		characters[char_id][stat] = clamp(characters[char_id][stat] + val, 0.0, 100.0)

func _show_consequence_and_advance(consequence_text: String) -> void:
	dialog_text.text = consequence_text
	dialog_text.visible_characters = -1
	is_animating = false
	
	# Add temporary screen-click button to advance
	var screen_btn = Button.new()
	screen_btn.flat = true
	screen_btn.size = Vector2(1920, 1080)
	canvas_layer.add_child(screen_btn)
	
	hint_label.text = "sonraki fısıltı için tıklayın"
	hint_label.visible = true
	
	screen_btn.pressed.connect(func():
		screen_btn.queue_free()
		current_whisper_idx += 1
		_start_next_whisper()
	)

# --- EVENING TRANSITION ---
func _start_evening_transition() -> void:
	day_phase = "TRANSITION"
	dialog_panel.visible = false
	
	# Smoothly fade overlay to a warm sunset, then dark night
	dark_overlay.visible = true
	dark_overlay.color = Color(0, 0, 0, 0)
	
	var tween = create_tween()
	# Sunset Dusk
	tween.tween_property(dark_overlay, "color", Color(0.85, 0.45, 0.15, 0.45), 1.5)
	if background_sprite:
		tween.parallel().tween_property(background_sprite, "modulate", Color(0.8, 0.6, 0.5), 1.5)
		
	# Dark Night
	tween.tween_property(dark_overlay, "color", Color(0.02, 0.02, 0.06, 0.75), 1.5)
	if background_sprite:
		tween.parallel().tween_property(background_sprite, "modulate", Color(0.2, 0.2, 0.45), 1.5)
		
	await tween.finished
	_show_newspaper()

# --- NEWSPAPER PHASE ---
func _show_newspaper() -> void:
	day_phase = "NEWSPAPER"
	newspaper_panel.visible = true
	
	news_date.text = "Sayı: %d | Fiyatı: 1 Kuruş | Kasaba Gazetesi" % current_day
	
	# Clear old headlines
	for child in headline_container.get_children():
		child.queue_free()
		
	# Add headlines
	if consequence_headlines_queue.size() == 0:
		consequence_headlines_queue.append("Kasabada Sıradan Bir Gün: Fener Işığı Sislerin Arasından Parladı.")
		consequence_headlines_queue.append("Liman İşçileri Balık Fiyatlarının Düşüklüğünden Şikayetçi.")
		
	for headline in consequence_headlines_queue:
		var rich_lbl = RichTextLabel.new()
		rich_lbl.bbcode_enabled = true
		rich_lbl.text = _format_headline_bbcode(headline)
		rich_lbl.fit_content = true
		rich_lbl.custom_minimum_size = Vector2(0, 80)
		rich_lbl.add_theme_font_size_override("normal_font_size", 22)
		rich_lbl.add_theme_color_override("default_color", Color(0.12, 0.11, 0.1))
		rich_lbl.meta_clicked.connect(_on_newspaper_keyword_clicked)
		headline_container.add_child(rich_lbl)

func _format_headline_bbcode(text: String) -> String:
	var keywords = ["Kavga", "morluklar", "Viktor", "Mary", "Joao", "Marta", "Emil", "Henrik", "Sofija", "Thomas", "Nadia", "Gregor", "Leila", "Elsa", "Daniel", "Ralf", "Dr. Eric"]
	var formatted = text
	for kw in keywords:
		if formatted.contains(kw):
			formatted = formatted.replace(kw, "[url=" + kw + "][color=#c58500][b]" + kw + "[/b][/color][/url]")
	return formatted

func _on_newspaper_keyword_clicked(keyword: Variant) -> void:
	var kw = str(keyword)
	if highlighted_keywords.has(kw):
		_show_toast("Bu ipucu zaten panoya iğnelenmiş.")
		return
		
	highlighted_keywords.append(kw)
	_show_toast("İpucu Panoya İğnelendi: '%s'" % kw)
	
	# Add clues notes
	if kw == "Kavga":
		pinned_clues.append("KAVGA: Joao o gece Henrik Voss ile sahilde kavga ettiğini itiraf etti.")
	elif kw == "morluklar" or kw == "Mary":
		pinned_clues.append("ŞİDDET: Mary Hickford'ın vücudunda morluklar var. Kocası James şüpheli.")
	elif kw == "Viktor":
		pinned_clues.append("YOLSUZLUK: Viktor Haas'ın belediye fonlarını akladığı iddiaları yayılıyor.")
	elif kw == "Emil":
		pinned_clues.append("GENÇ BALIKÇI: Emil ailesini geçindirmek için okulu tamamen bıraktı.")
	else:
		pinned_clues.append("İPUCU: %s hakkında kasaba halkı fısıldaşıyor." % kw)

func _show_toast(message: String) -> void:
	toast_label.text = message
	toast_label.visible = true
	toast_label.modulate.a = 1.0
	
	var tween = create_tween()
	tween.tween_interval(2.0)
	tween.tween_property(toast_label, "modulate:a", 0.0, 1.0)
	tween.finished.connect(func(): toast_label.visible = false)

func _on_newspaper_next_day() -> void:
	newspaper_panel.visible = false
	consequence_headlines_queue.clear()
	
	# 1. Update collapse conditions
	var newly_collapsed = []
	for c_id in characters:
		var c = characters[c_id]
		if not c["collapsed"] and not escaped_characters.has(c_id):
			# Psychology < 40 AND (Health < 40 OR Finance < 40)
			if c["psychology"] < 40 and (c["health"] < 40 or c["finance"] < 40):
				c["collapsed"] = true
				collapsed_days[c_id] = current_day
				newly_collapsed.append(c["name"])
				
				# Queue next day collapse headlines
				consequence_headlines_queue.append("Kasabada Hüzün: %s Evinde Bilincini Yitirmiş Veya Kaybolmuş Halde Bulundu!" % c["name"])
				
	# 2. Check Game Over conditions
	# Game Over 1: Attunement or Sanity depleted
	if kuba_sanity <= 0:
		_trigger_game_over("Kuba zihnini tamamen kaybetti. Fenerin fısıltıları onu deliliğe sürükledi.")
		return
	if town_attunement <= -40:
		_trigger_game_over("Kasaba fenerin sesine inancını yitirdi. Öfkeli bir kalabalık merdivenleri tırmanıyor...")
		return
		
	# Game Over 2: 5 collapses in a 10-day window
	var recent_collapses = 0
	for c_id in collapsed_days:
		var day = collapsed_days[c_id]
		if current_day - day < 10:
			recent_collapses += 1
			
	if recent_collapses >= 5:
		_trigger_game_over("Kasaba çöktü. 10 gün içinde çok fazla karakter krize girerek yok oldu.")
		return
		
	# Game Over 3: Reach Day 30 (Normal Endings)
	if current_day >= 30:
		if moral_debt > 3:
			_trigger_game_over("Fenerin Yükü (Kötü Son): Fenerin duvarlarındaki isimlere kendi adını da kazıdın. Artık çıkışın yok.")
		else:
			_trigger_game_over("Özgürlük (İyi Son): Fenerin sırlarını çözüp görevi devrettin. Trenle şehre doğru uzaklaşıyorsun.")
		return
		
	# 3. Increment Day and proceed
	current_day += 1
	debug_label.text = "Day: %d | TAB Menu: TAB key\n[DEV CHEATS]: 'P' next day | 'O' trigger panic" % current_day
	
	# Reset background overlays to day
	var tween = create_tween()
	tween.tween_property(dark_overlay, "color", Color(0, 0, 0, 0), 1.0)
	if background_sprite:
		tween.parallel().tween_property(background_sprite, "modulate", Color(1.0, 1.0, 1.0), 1.0)
		
	day_phase = "WHISPER"
	_generate_daily_whispers()
	_start_next_whisper()

# --- TAB MENU OVERLAY ---
func _toggle_tab_menu() -> void:
	is_tab_menu_open = not is_tab_menu_open
	tab_menu_panel.visible = is_tab_menu_open
	
	if is_tab_menu_open:
		_show_tab_page(0) # Default to Registry

func _show_tab_page(page_idx: int) -> void:
	# Stylize buttons
	var active_style = StyleBoxFlat.new()
	active_style.bg_color = Color(0.15, 0.25, 0.45)
	active_style.set_corner_radius_all(8)
	
	var inactive_style = StyleBoxFlat.new()
	inactive_style.bg_color = Color(0.08, 0.12, 0.2)
	inactive_style.set_corner_radius_all(8)
	
	if page_idx == 0:
		tab_registry_btn.add_theme_stylebox_override("normal", active_style)
		tab_board_btn.add_theme_stylebox_override("normal", inactive_style)
		registry_container.visible = true
		board_container.visible = false
		_populate_registry()
	else:
		tab_registry_btn.add_theme_stylebox_override("normal", inactive_style)
		tab_board_btn.add_theme_stylebox_override("normal", active_style)
		registry_container.visible = false
		board_container.visible = true
		_populate_board()

func _populate_registry() -> void:
	# Clear old children
	for child in registry_grid.get_children():
		child.queue_free()
		
	for c_id in characters:
		var c = characters[c_id]
		# Only show standard characters we met or side characters
		if c["cluster"] == "cluster_other" and c["psychology"] == 100.0:
			continue # Hide un-interacted side characters
			
		var card = PanelContainer.new()
		card.custom_minimum_size = Vector2(380, 220)
		
		var card_style = StyleBoxFlat.new()
		card_style.bg_color = Color(0.07, 0.1, 0.18, 0.8)
		card_style.set_border_width_all(2)
		if c["collapsed"]:
			card_style.border_color = Color(0.8, 0.1, 0.1, 0.8)
			card_style.bg_color = Color(0.15, 0.05, 0.05, 0.8)
		elif c["psychology"] < 40:
			card_style.border_color = Color(0.95, 0.78, 0.38, 0.8) # Warning yellow
		else:
			card_style.border_color = Color(0.2, 0.3, 0.45, 0.5)
		card_style.set_corner_radius_all(10)
		card.add_theme_stylebox_override("panel", card_style)
		
		var vbox = VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 8)
		card.add_child(vbox)
		
		# Avatar & Name HBox
		var header_hbox = HBoxContainer.new()
		header_hbox.add_theme_constant_override("separation", 12)
		vbox.add_child(header_hbox)
		
		# Draw avatar
		var initials = _get_initials(c["name"])
		var char_color = _get_character_color(c["name"])
		
		var avatar_draw = Control.new()
		avatar_draw.custom_minimum_size = Vector2(50, 50)
		avatar_draw.draw.connect(func():
			avatar_draw.draw_circle(Vector2(25, 25), 23, char_color)
			var font = ThemeDB.get_default_theme().get_default_font()
			var font_size = 14
			var text_size = font.get_string_size(initials, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
			avatar_draw.draw_string(font, Vector2(25 - text_size.x/2, 25 + text_size.y/3), initials, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color.WHITE)
		)
		header_hbox.add_child(avatar_draw)
		
		# Name & Status
		var name_vbox = VBoxContainer.new()
		header_hbox.add_child(name_vbox)
		
		var name_lbl = Label.new()
		name_lbl.text = c["name"]
		name_lbl.add_theme_font_size_override("font_size", 18)
		name_lbl.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
		name_vbox.add_child(name_lbl)
		
		var status_lbl = Label.new()
		if c["collapsed"]:
			status_lbl.text = "ÇÖKTÜ / KAYIP"
			status_lbl.add_theme_color_override("font_color", Color(0.9, 0.2, 0.2))
		elif escaped_characters.has(c_id):
			status_lbl.text = "KAÇTI / ÖZGÜR"
			status_lbl.add_theme_color_override("font_color", Color(0.2, 0.8, 0.4))
		elif c["psychology"] < 40:
			status_lbl.text = "KRİZ: NARİN"
			status_lbl.add_theme_color_override("font_color", Color(0.95, 0.78, 0.38))
		else:
			status_lbl.text = "KARARLI"
			status_lbl.add_theme_color_override("font_color", Color(0.5, 0.7, 0.9))
		status_lbl.add_theme_font_size_override("font_size", 12)
		name_vbox.add_child(status_lbl)
		
		# Stats grid
		var stats_vbox = VBoxContainer.new()
		stats_vbox.add_theme_constant_override("separation", 4)
		vbox.add_child(stats_vbox)
		
		_add_stat_bar(stats_vbox, "Sağlık (HP)", c["health"])
		_add_stat_bar(stats_vbox, "Psikoloji (PSY)", c["psychology"])
		_add_stat_bar(stats_vbox, "Finans (FIN)", c["finance"])
		
		# Card Click detector
		var card_btn = Button.new()
		card_btn.flat = true
		card_btn.custom_minimum_size = card.custom_minimum_size
		card_btn.pressed.connect(func(): _show_character_details(c_id))
		card.add_child(card_btn)
		
		registry_grid.add_child(card)

func _add_stat_bar(container: VBoxContainer, label_text: String, value: float) -> void:
	var label = Label.new()
	label.text = "%s: %d" % [label_text, int(value)]
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
	container.add_child(label)
	
	var bar = ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 6)
	
	# Color code
	var fill_color = Color(0.24, 0.70, 0.44) # Green
	if value < 40:
		fill_color = Color(0.85, 0.25, 0.25) # Red
	elif value < 60:
		fill_color = Color(0.95, 0.76, 0.20) # Yellow
		
	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = fill_color
	fill_style.set_corner_radius_all(3)
	
	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.08, 0.1, 0.14)
	bg_style.set_corner_radius_all(3)
	
	bar.add_theme_stylebox_override("fill", fill_style)
	bar.add_theme_stylebox_override("background", bg_style)
	container.add_child(bar)

func _show_character_details(char_id: String) -> void:
	var c = characters[char_id]
	var text = "KARAKTER DETAYI: %s\n" % c["name"]
	text += "--------------------------------------\n"
	text += "Sağlık: %d/100 | Psikoloji: %d/100 | Finans: %d/100\n" % [int(c["health"]), int(c["psychology"]), int(c["finance"])]
	text += "Durum: " + ("ÇÖKTÜ / MAHSUR" if c["collapsed"] else ("KAÇTI / ÖZGÜR" if escaped_characters.has(char_id) else "GÜVENDE")) + "\n\n"
	
	text += "AÇIĞA ÇIKAN İPUÇLARI VE DETAYLAR:\n"
	var matching_clues = 0
	for clue in pinned_clues:
		# Check if clue is about this character
		if clue.to_lower().contains(c["name"].split(" ")[0].to_lower()):
			text += "- %s\n" % clue
			matching_clues += 1
			
	if matching_clues == 0:
		text += "- Bu karakter hakkında henüz bir ipucu toplanmadı. Gazetedeki kelimeleri inceleyin.\n"
		
	detail_content.text = text
	char_detail_panel.visible = true

func _populate_board() -> void:
	# Clear old children
	for child in board_grid.get_children():
		child.queue_free()
		
	if pinned_clues.size() == 0:
		var empty_lbl = Label.new()
		empty_lbl.text = "Dedektif Panosu Boş.\nGazeteleri okurken önemli anahtar kelimelerin (örneğin isimler veya 'Kavga') üzerine tıklayarak panoya kanıt iğneleyin."
		empty_lbl.add_theme_font_size_override("font_size", 20)
		empty_lbl.add_theme_color_override("font_color", Color(0.5, 0.55, 0.6))
		board_grid.add_child(empty_lbl)
		return
		
	for clue in pinned_clues:
		var paper_card = PanelContainer.new()
		paper_card.custom_minimum_size = Vector2(450, 180)
		
		var paper_style = StyleBoxFlat.new()
		paper_style.bg_color = Color(0.12, 0.15, 0.22, 0.9)
		paper_style.border_color = Color(0.8, 0.6, 0.3, 0.5) # Cork/wood styling
		paper_style.set_border_width_all(2)
		paper_style.set_corner_radius_all(6)
		paper_card.add_theme_stylebox_override("panel", paper_style)
		
		var vbox = VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 10)
		paper_card.add_child(vbox)
		
		var pin_lbl = Label.new()
		pin_lbl.text = "📌 Kanıt Kaydı"
		pin_lbl.add_theme_font_size_override("font_size", 16)
		pin_lbl.add_theme_color_override("font_color", Color(0.85, 0.65, 0.3))
		vbox.add_child(pin_lbl)
		
		var desc_lbl = Label.new()
		desc_lbl.text = clue
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 16)
		desc_lbl.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
		vbox.add_child(desc_lbl)
		
		board_grid.add_child(paper_card)

# --- PROCEDURAL DRAWING & AVATAR GENERATORS ---
func _get_initials(full_name: String) -> String:
	var parts = full_name.split(" ")
	var initials = ""
	if parts.size() > 0:
		initials += parts[0].substr(0, 1)
	if parts.size() > 1:
		initials += parts[1].substr(0, 1)
	return initials.to_upper()

func _get_character_color(full_name: String) -> Color:
	var h = hash(full_name)
	var r = float((h & 0xFF0000) >> 16) / 255.0
	var g = float((h & 0x00FF00) >> 8) / 255.0
	var b = float(h & 0x0000FF) / 255.0
	# Shift color to look vibrant but dark/saturated
	return Color(clamp(r, 0.2, 0.7), clamp(g, 0.2, 0.7), clamp(b, 0.2, 0.7))

func _draw_procedural_avatar(initials: String, bg_color: Color) -> void:
	portrait_left.texture = null
	portrait_left.visible = true
	
	# Clear old procedural nodes
	for child in portrait_left.get_children():
		child.queue_free()
		
	var av_control = Control.new()
	av_control.custom_minimum_size = Vector2(72, 72)
	av_control.draw.connect(func():
		av_control.draw_circle(Vector2(36, 36), 34, bg_color)
		var font = ThemeDB.get_default_theme().get_default_font()
		var font_size = 20
		var text_size = font.get_string_size(initials, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		av_control.draw_string(font, Vector2(36 - text_size.x/2, 36 + text_size.y/3), initials, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color.WHITE)
	)
	portrait_left.add_child(av_control)

# --- TEXT DISTORTION FUNCTIONS ---
func _scramble_text_completely(source: String) -> String:
	var scrambled = ""
	var noise_chars = ["░", "▒", "▓", "█", "🕳️", "☠️", "*", "%", "~", "?", "!"]
	for i in range(source.length()):
		if source[i] == " " or source[i] == "\n":
			scrambled += source[i]
		else:
			scrambled += noise_chars[randi() % noise_chars.size()]
	return scrambled

func _scramble_text_partial(source: String) -> String:
	var words = source.split(" ")
	var scrambled_words = []
	for w in words:
		# 40% chance of blanking out
		if randf() < 0.40 and w.length() > 2:
			scrambled_words.append("___")
		else:
			scrambled_words.append(w)
	return " ".join(scrambled_words)

func _skip_typewriter() -> void:
	if typewriter_tween:
		typewriter_tween.kill()
	dialog_text.visible_characters = -1
	is_animating = false
	hint_label.visible = false

# --- GAME OVER & RESET SYSTEM ---
func _trigger_game_over(reason: String) -> void:
	day_phase = "GAMEOVER"
	dialog_panel.visible = false
	newspaper_panel.visible = false
	minigame_panel.visible = false
	tab_menu_panel.visible = false
	
	game_over_panel.visible = true
	game_over_desc.text = reason

func _reset_game() -> void:
	# Reload Scene
	get_tree().reload_current_scene()
