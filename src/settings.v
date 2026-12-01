module main

import os

#include "folder_dialog.c"

// Janela nativa de configurações (Win32, sem dependências externas).
// Criada sob demanda ao clicar em "Configurações…" na bandeja e destruída por completo ao
// fechar, liberando fontes, pincéis e controles para voltar exatamente ao consumo de repouso.

fn C.vshot_init_common_controls() int

fn C.vshot_pick_folder(owner voidptr, initial_dir &u16, title &u16, out_path &u16, out_cap int) int

fn C.GetDpiForWindow(hwnd voidptr) u32

fn C.AdjustWindowRectExForDpi(area &C.RECT, style u32, menu bool, ex_style u32, dpi u32) bool

fn C.SendMessageW(hwnd voidptr, message u32, wparam usize, lparam isize) isize

fn C.SetWindowTextW(hwnd voidptr, text &u16) bool

fn C.GetWindowTextW(hwnd voidptr, buffer &u16, max_count int) int

fn C.GetWindowTextLengthW(hwnd voidptr) int

fn C.IsDialogMessageW(hwnd voidptr, message voidptr) bool

fn C.IsIconic(hwnd voidptr) bool

fn C.IsWindow(hwnd voidptr) bool

fn C.GetFocus() voidptr

fn C.GetSysColor(index int) u32

fn C.MessageBeep(kind u32) bool

fn C.SetBkColor(hdc voidptr, color u32) u32

fn C.MoveWindow(hwnd voidptr, x int, y int, width int, height int, repaint bool) bool

@[typedef]
struct C.TCITEMW {
mut:
	mask        u32
	dwState     u32
	dwStateMask u32
	pszText     &u16
	cchTextMax  int
	iImage      int
	lParam      isize
}

@[typedef]
struct C.NMHDR {
	hwndFrom voidptr
	idFrom   usize
	code     u32
}

const settings_class = 'VShotSettings'
const settings_page_class = 'VShotSettingsPage'
const settings_style = ws_caption | ws_sysmenu | ws_minimizebox | ws_clipchildren

const settings_client_width = 620
const settings_client_height = 472

// Estilos de janelas e controles Win32 usados apenas aqui.
const ws_child = u32(0x40000000)
const ws_visible = u32(0x10000000)
const ws_clipsiblings = u32(0x04000000)
const ws_clipchildren = u32(0x02000000)
const ws_tabstop = u32(0x00010000)
const ws_vscroll = u32(0x00200000)
const ws_ex_clientedge = u32(0x00000200)
const ws_ex_controlparent = u32(0x00010000)

const bs_pushbutton = u32(0x0000)
const bs_defpushbutton = u32(0x0001)
const bs_autocheckbox = u32(0x0003)
const es_autohscroll = u32(0x0080)
const cbs_dropdownlist = u32(0x0003)
const ss_left = u32(0x0000)
const ss_noprefix = u32(0x0080)

const wm_close = u32(0x0010)
const wm_setfont = u32(0x0030)
const wm_notify = u32(0x004e)
const wm_seticon = u32(0x0080)
const wm_syskeydown = u32(0x0104)
const wm_syschar = u32(0x0106)
const wm_ctlcolorstatic = u32(0x0138)
const wm_ctlcolorbtn = u32(0x0135)
const wm_activate = u32(0x0006)

const icon_small = usize(0)
const icon_big = usize(1)
const sw_hide = 0
const sw_restore = 9
const wa_inactive = u32(0)

// Mensagens de controles padrão.
const bm_getcheck = u32(0x00f0)
const bm_setcheck = u32(0x00f1)
const bst_unchecked = usize(0)
const bst_checked = usize(1)
const bn_clicked = u32(0)

const cb_addstring = u32(0x0143)
const cb_getcursel = u32(0x0147)
const cb_setcursel = u32(0x014e)
const cb_getdroppedstate = u32(0x0157)

const tcm_first = u32(0x1300)
const tcm_getcursel = tcm_first + 11
const tcm_setcursel = tcm_first + 12
const tcm_adjustrect = tcm_first + 40
const tcm_insertitemw = tcm_first + 62
const tcif_text = u32(0x0001)
const tcn_selchange = u32(0xfffffdd9) // (UINT)(-551) = TCN_FIRST - 1

const color_btnface = 15

// Teclas virtuais adicionais usadas pelo gravador de atalhos.
const vk_return = u32(0x0d)
const vk_menu = 0x12
const vk_snapshot = u32(0x2c)
const vk_lwin = 0x5b
const vk_rwin = 0x5c
const vk_lshift = 0xa0
const vk_rshift = 0xa1
const vk_lcontrol = 0xa2
const vk_rcontrol = 0xa3
const vk_lmenu = 0xa4
const vk_rmenu = 0xa5

// Identificador temporário usado apenas para testar se um atalho global está livre no Windows.
const hotkey_probe_id = 99

// Identificadores dos controles filhos.
const ctrl_tab = 1000
const ctrl_folder_edit = 1010
const ctrl_folder_choose = 1011
const ctrl_folder_open = 1012
const ctrl_zoom_combo = 1013
const ctrl_autostart = 1014
const ctrl_all_monitors = 1015
const ctrl_snap_edges = 1016
const ctrl_recorder_base = 1100
const ctrl_error_label = 1200
const ctrl_restore = 1201
const ctrl_edit_ini = 1202
const ctrl_cancel = 1203
const ctrl_save = 1204

const recorder_capture_count = 4
const recorder_editor_count = 4
const recorder_total_count = 21 // 4 captura + 4 editor + 13 ferramentas

// Cores da janela de configurações (formato COLORREF: 0x00BBGGRR).
const settings_page_bg = u32(0x00ffffff)
const settings_text_color = u32(0x001e1e1e)
const settings_muted_color = u32(0x00666666)
const settings_error_color = u32(0x001c2bc4)
const settings_ok_bg = u32(0x00edf7ed)
const settings_ok_border = u32(0x0084c781)
const settings_ok_text = u32(0x00205723)
const settings_warn_bg = u32(0x00e5f4ff)
const settings_warn_border = u32(0x000b9ef5)
const settings_warn_text = u32(0x000c4a8a)

const wheel_display_names = ['Roda (sem tecla)', 'Ctrl + Roda', 'Shift + Roda']

const capture_shortcut_labels = ['Capturar tela', 'Capturar área', 'Capturar e editar',
	'Capturar texto / QR']
const editor_shortcut_labels = ['Copiar', 'Salvar', 'Desfazer', 'Refazer']

// RecorderMode define as regras de captura de teclas de cada gravador.
enum RecorderMode {
	global_combo
	editor_combo
	tool_key
}

// KeyRecordStatus é o resultado da interpretação de uma tecla pressionada durante a gravação.
enum KeyRecordStatus {
	ignore
	cancel
	accepted
	rejected
}

struct KeyRecordResult {
	status KeyRecordStatus
	hotkey Hotkey
	reason string
}

// SettingsState guarda todo o estado transitório da janela de configurações enquanto ela está aberta.
struct SettingsState {
mut:
	owner voidptr
	app   &App = unsafe { nil }
	hwnd  voidptr
	dpi   u32 = 96

	draft      Config
	active_tab int
	done       bool

	// Índice do gravador em escuta (0..20), ou -1 quando nenhum está gravando.
	recording_slot int = -1
	hotkeys_paused bool

	// Banner de status/conflitos na aba Atalhos.
	has_conflict  bool
	conflict_text string
	banner_rect   C.RECT

	// Controles principais.
	tab_hwnd voidptr
	pages    [3]voidptr

	// Aba Geral.
	folder_edit        voidptr
	autostart_check    voidptr
	all_monitors_check voidptr
	snap_edges_check   voidptr
	zoom_combo         voidptr

	// Botões gravadores (0..3 captura, 4..7 editor, 8..20 ferramentas).
	recorders [21]voidptr

	// Rodapé e rótulos com cor diferenciada.
	error_label  voidptr
	muted_labels []voidptr

	// Recursos GDI criados na abertura e devolvidos no fechamento.
	font         voidptr
	font_bold    voidptr
	font_small   voidptr
	font_mono    voidptr
	page_brush   voidptr
	dialog_brush voidptr
}

// open_settings abre a janela de configurações sob demanda. Se já estiver aberta, apenas a traz
// para frente; enquanto uma captura ou o editor estiver rodando, não empilha outra janela.
fn open_settings(owner voidptr, mut app App) {
	if app.settings_hwnd != unsafe { nil } && C.IsWindow(app.settings_hwnd) {
		if C.IsIconic(app.settings_hwnd) {
			C.ShowWindow(app.settings_hwnd, sw_restore)
		}
		C.SetForegroundWindow(app.settings_hwnd)
		return
	}
	if app.busy {
		return
	}
	app.busy = true
	defer {
		app.busy = false
	}

	mut state := SettingsState{
		owner: owner
		app:   unsafe { &app }
		draft: app.config.clone()
	}
	defer {
		stop_recording(mut state)
		app.settings_hwnd = unsafe { nil }
		state.release_gdi()
	}

	hwnd := create_settings_window(mut state) or {
		tray_notify(owner, app_name, 'Falha ao abrir configurações: ${err}')
		return
	}
	app.settings_hwnd = hwnd

	C.ShowWindow(hwnd, sw_show)
	C.SetForegroundWindow(hwnd)

	mut message := C.MSG{}
	for !state.done && C.GetMessageW(&message, unsafe { nil }, 0, 0) > 0 {
		if handle_settings_message(hwnd, mut state, &message) {
			continue
		}
		if !C.IsDialogMessageW(hwnd, &message) {
			C.TranslateMessage(&message)
			C.DispatchMessageW(&message)
		}
	}
	stop_recording(mut state)
	end_nested_loop(hwnd, state.done)
}

// create_settings_window registra as classes, constrói a janela e todos os controles das 3 abas.
fn create_settings_window(mut state SettingsState) !voidptr {
	C.vshot_init_common_controls()
	instance := C.GetModuleHandleW(unsafe { nil })
	register_settings_classes(instance)

	_, work := monitor_at(cursor_position())
	// Cria primeiro fora da área visível para descobrir o DPI exato do monitor alvo e ajustar
	// todas as medidas antes de mostrar.
	hwnd := C.CreateWindowExW(0, settings_class.to_wide(), 'Configurações do VShot'.to_wide(),
		settings_style, work.x, work.y, settings_client_width, settings_client_height,
		unsafe { nil }, unsafe { nil }, instance, &state)
	if hwnd == unsafe { nil } {
		return error('CreateWindowExW falhou')
	}
	state.hwnd = hwnd
	dpi := C.GetDpiForWindow(hwnd)
	state.dpi = if dpi >= 96 { dpi } else { u32(96) }

	// Ícone da aplicação na barra de título e na barra de tarefas.
	C.SendMessageW(hwnd, wm_seticon, icon_big, isize(app_icon(C.GetSystemMetrics(sm_cxicon))))
	C.SendMessageW(hwnd, wm_seticon, icon_small, isize(app_icon(C.GetSystemMetrics(sm_cxsmicon))))

	client_w := scale_dpi(settings_client_width, state.dpi)
	client_h := scale_dpi(settings_client_height, state.dpi)
	mut outer := C.RECT{
		right:  client_w
		bottom: client_h
	}
	if !C.AdjustWindowRectExForDpi(&outer, settings_style, false, 0, state.dpi) {
		C.AdjustWindowRect(&outer, settings_style, false)
	}
	place := centered_in(work, outer.right - outer.left, outer.bottom - outer.top)
	C.MoveWindow(hwnd, place.x, place.y, place.width, place.height, false)

	state.create_gdi()
	build_settings_ui(mut state, instance, client_w, client_h)
	populate_settings_fields(mut state)
	refresh_conflict_banner(mut state)
	switch_settings_tab(mut state, 0)
	return hwnd
}

// register_settings_classes registra a janela principal de configurações e o contêiner das abas.
fn register_settings_classes(instance voidptr) {
	main_name := settings_class.to_wide()
	main_class := C.WNDCLASSW{
		lpfnWndProc:   voidptr(settings_proc)
		hInstance:     instance
		hIcon:         app_icon(C.GetSystemMetrics(sm_cxicon))
		hCursor:       C.LoadCursorW(unsafe { nil }, idc_arrow)
		hbrBackground: voidptr(usize(color_btnface + 1))
		lpszClassName: voidptr(main_name)
	}
	C.RegisterClassW(&main_class)

	page_name := settings_page_class.to_wide()
	page_class := C.WNDCLASSW{
		lpfnWndProc:   voidptr(settings_page_proc)
		hInstance:     instance
		hCursor:       C.LoadCursorW(unsafe { nil }, idc_arrow)
		lpszClassName: voidptr(page_name)
	}
	C.RegisterClassW(&page_class)
}

// scale_dpi converte uma medida lógica (96 DPI) para pixels físicos no DPI atual.
fn scale_dpi(value int, dpi u32) int {
	return (value * int(dpi) + 48) / 96
}

// create_gdi cria fontes e pincéis da janela. Todos são liberados em release_gdi().
fn (mut s SettingsState) create_gdi() {
	s.font = C.CreateFontW(-scale_dpi(14, s.dpi), 0, 0, 0, 400, 0, 0, 0, default_charset, 0, 0,
		antialiased_quality, 0, 'Segoe UI'.to_wide())
	s.font_bold = C.CreateFontW(-scale_dpi(14, s.dpi), 0, 0, 0, 600, 0, 0, 0, default_charset, 0,
		0, antialiased_quality, 0, 'Segoe UI'.to_wide())
	s.font_small = C.CreateFontW(-scale_dpi(12, s.dpi), 0, 0, 0, 400, 0, 0, 0, default_charset, 0,
		0, antialiased_quality, 0, 'Segoe UI'.to_wide())
	s.font_mono = C.CreateFontW(-scale_dpi(13, s.dpi), 0, 0, 0, 600, 0, 0, 0, default_charset, 0,
		0, antialiased_quality, 0, 'Consolas'.to_wide())
	s.page_brush = C.CreateSolidBrush(settings_page_bg)
	s.dialog_brush = C.CreateSolidBrush(C.GetSysColor(color_btnface))
}

// release_gdi devolve cada fonte e pincel ao Windows, zerando os ponteiros para poder ser
// chamada mais de uma vez com segurança.
fn (mut s SettingsState) release_gdi() {
	for handle in [s.font, s.font_bold, s.font_small, s.font_mono, s.page_brush, s.dialog_brush] {
		if handle != unsafe { nil } {
			C.DeleteObject(handle)
		}
	}
	s.font = unsafe { nil }
	s.font_bold = unsafe { nil }
	s.font_small = unsafe { nil }
	s.font_mono = unsafe { nil }
	s.page_brush = unsafe { nil }
	s.dialog_brush = unsafe { nil }
}

// set_control_font aplica a fonte a um controle nativo.
fn set_control_font(ctrl voidptr, font voidptr) {
	if ctrl != unsafe { nil } && font != unsafe { nil } {
		C.SendMessageW(ctrl, wm_setfont, usize(font), 1)
	}
}

// make_child cria um controle Win32 filho e já aplica a fonte escolhida.
fn make_child(parent voidptr, instance voidptr, class_name string, text string, style u32, ex_style u32, x int, y int, w int, h int, id int, font voidptr) voidptr {
	ctrl := C.CreateWindowExW(ex_style, class_name.to_wide(), text.to_wide(), ws_child | ws_visible | style,
		x, y, w, h, parent, voidptr(usize(id)), instance, unsafe { nil })
	set_control_font(ctrl, font)
	return ctrl
}

// build_settings_ui monta o controle de abas, as 3 páginas internas e o rodapé fixo.
fn build_settings_ui(mut s SettingsState, instance voidptr, client_w int, client_h int) {
	d := s.dpi
	margin := scale_dpi(14, d)
	tab_top := scale_dpi(12, d)
	tab_h := scale_dpi(374, d)
	tab_w := client_w - 2 * margin

	s.tab_hwnd = make_child(s.hwnd, instance, 'SysTabControl32', '', ws_clipsiblings | ws_tabstop,
		0, margin, tab_top, tab_w, tab_h, ctrl_tab, s.font)

	for idx, label in ['Geral', 'Atalhos', 'Ferramentas'] {
		mut item := C.TCITEMW{
			mask:    tcif_text
			pszText: label.to_wide()
		}
		C.SendMessageW(s.tab_hwnd, tcm_insertitemw, usize(idx), isize(voidptr(&item)))
	}

	// Área útil dentro do controle de abas, descontando a faixa dos títulos e as bordas.
	mut inner := C.RECT{
		left:   margin
		top:    tab_top
		right:  margin + tab_w
		bottom: tab_top + tab_h
	}
	C.SendMessageW(s.tab_hwnd, tcm_adjustrect, 0, isize(voidptr(&inner)))
	page_x := inner.left + scale_dpi(2, d)
	page_y := inner.top + scale_dpi(2, d)
	page_w := inner.right - inner.left - scale_dpi(4, d)
	page_h := inner.bottom - inner.top - scale_dpi(4, d)

	for i in 0 .. 3 {
		page := C.CreateWindowExW(ws_ex_controlparent, settings_page_class.to_wide(), ''.to_wide(),
			ws_child | ws_clipchildren, page_x, page_y, page_w, page_h, s.hwnd,
			voidptr(usize(900 + i)), instance, &s)
		s.pages[i] = page
	}

	build_general_page(mut s, instance, s.pages[0], page_w)
	build_shortcuts_page(mut s, instance, s.pages[1], page_w)
	build_tools_page(mut s, instance, s.pages[2], page_w)

	// Rótulo de erro fixo acima dos botões do rodapé.
	err_y := tab_top + tab_h + scale_dpi(8, d)
	s.error_label = make_child(s.hwnd, instance, 'STATIC', '', ss_left | ss_noprefix, 0,
		margin + scale_dpi(2, d), err_y, tab_w - scale_dpi(4, d), scale_dpi(20, d),
		ctrl_error_label, s.font_bold)

	// Botões fixos do rodapé.
	btn_h := scale_dpi(30, d)
	btn_y := client_h - margin - btn_h
	gap := scale_dpi(8, d)
	left_w := scale_dpi(128, d)
	right_w := scale_dpi(90, d)

	make_child(s.hwnd, instance, 'BUTTON', 'Restaurar padrão', bs_pushbutton | ws_tabstop, 0,
		margin, btn_y, left_w, btn_h, ctrl_restore, s.font)
	make_child(s.hwnd, instance, 'BUTTON', 'Editar vshot.ini…', bs_pushbutton | ws_tabstop, 0,
		margin + left_w + gap, btn_y, left_w, btn_h, ctrl_edit_ini, s.font)

	save_x := client_w - margin - right_w
	cancel_x := save_x - gap - right_w
	make_child(s.hwnd, instance, 'BUTTON', 'Cancelar', bs_pushbutton | ws_tabstop, 0, cancel_x,
		btn_y, right_w, btn_h, ctrl_cancel, s.font)
	make_child(s.hwnd, instance, 'BUTTON', 'Salvar', bs_defpushbutton | ws_tabstop, 0, save_x,
		btn_y, right_w, btn_h, ctrl_save, s.font)
}

// build_general_page constrói os controles da aba Geral.
fn build_general_page(mut s SettingsState, instance voidptr, page voidptr, page_w int) {
	d := s.dpi
	pad := scale_dpi(18, d)
	full_w := page_w - 2 * pad
	gap := scale_dpi(8, d)

	make_child(page, instance, 'STATIC', 'Pasta das capturas', ss_left | ss_noprefix, 0, pad,
		scale_dpi(16, d), full_w, scale_dpi(20, d), 0, s.font_bold)

	choose_w := scale_dpi(92, d)
	open_w := scale_dpi(68, d)
	edit_w := full_w - choose_w - open_w - 2 * gap
	row_y := scale_dpi(42, d)
	ctrl_h := scale_dpi(26, d)

	s.folder_edit = make_child(page, instance, 'EDIT', '', es_autohscroll | ws_tabstop,
		ws_ex_clientedge, pad, row_y, edit_w, ctrl_h, ctrl_folder_edit, s.font)
	make_child(page, instance, 'BUTTON', 'Escolher…', bs_pushbutton | ws_tabstop, 0,
		pad + edit_w + gap, row_y, choose_w, ctrl_h, ctrl_folder_choose, s.font)
	make_child(page, instance, 'BUTTON', 'Abrir', bs_pushbutton | ws_tabstop, 0,
		pad + edit_w + gap + choose_w + gap, row_y, open_w, ctrl_h, ctrl_folder_open, s.font)

	folder_hint := make_child(page, instance, 'STATIC',
		'Caminho completo (ex.: C:\\Imagens\\VShot) ou um nome de pasta criado ao lado do executável.',
		ss_left | ss_noprefix, 0, pad, scale_dpi(74, d), full_w, scale_dpi(34, d), 0, s.font_small)
	s.muted_labels << folder_hint

	zoom_y := scale_dpi(120, d)
	zoom_label_w := scale_dpi(252, d)
	make_child(page, instance, 'STATIC', 'Zoom no editor com a roda do mouse:',
		ss_left | ss_noprefix, 0, pad, zoom_y + scale_dpi(4, d), zoom_label_w, scale_dpi(20, d),
		0, s.font)

	s.zoom_combo = make_child(page, instance, 'COMBOBOX', '',
		cbs_dropdownlist | ws_vscroll | ws_tabstop, 0, pad + zoom_label_w + gap, zoom_y,
		scale_dpi(196, d), scale_dpi(140, d), ctrl_zoom_combo, s.font)
	for label in wheel_display_names {
		C.SendMessageW(s.zoom_combo, cb_addstring, 0, isize(voidptr(label.to_wide())))
	}

	zoom_hint := make_child(page, instance, 'STATIC',
		'As outras combinações da roda ajustam o tamanho da ferramenta selecionada.',
		ss_left | ss_noprefix, 0, pad, scale_dpi(154, d), full_w, scale_dpi(20, d), 0, s.font_small)
	s.muted_labels << zoom_hint

	make_child(page, instance, 'STATIC', 'Comportamento', ss_left | ss_noprefix, 0, pad,
		scale_dpi(192, d), full_w, scale_dpi(20, d), 0, s.font_bold)

	check_h := scale_dpi(24, d)
	s.autostart_check = make_child(page, instance, 'BUTTON', 'Iniciar com o Windows',
		bs_autocheckbox | ws_tabstop, 0, pad, scale_dpi(218, d), full_w, check_h, ctrl_autostart,
		s.font)
	s.all_monitors_check = make_child(page, instance, 'BUTTON',
		'Capturar todos os monitores no editor', bs_autocheckbox | ws_tabstop, 0, pad,
		scale_dpi(248, d), full_w, check_h, ctrl_all_monitors, s.font)
	s.snap_edges_check = make_child(page, instance, 'BUTTON',
		'Alinhar marcações às bordas (guias e encaixe)', bs_autocheckbox | ws_tabstop, 0, pad,
		scale_dpi(278, d), full_w, check_h, ctrl_snap_edges, s.font)
}

// build_shortcuts_page constrói os 8 gravadores de atalhos (4 globais + 4 do editor) e o banner.
fn build_shortcuts_page(mut s SettingsState, instance voidptr, page voidptr, page_w int) {
	d := s.dpi
	pad := scale_dpi(18, d)
	full_w := page_w - 2 * pad
	col_gap := scale_dpi(22, d)
	col_w := (full_w - col_gap) / 2
	right_x := pad + col_w + col_gap

	tip := make_child(page, instance, 'STATIC',
		'Clique em um atalho e pressione a nova combinação. Pressione Esc para cancelar.',
		ss_left | ss_noprefix, 0, pad, scale_dpi(14, d), full_w, scale_dpi(20, d), 0, s.font_small)
	s.muted_labels << tip

	make_child(page, instance, 'STATIC', 'Captura global', ss_left | ss_noprefix, 0, pad,
		scale_dpi(44, d), col_w, scale_dpi(20, d), 0, s.font_bold)
	make_child(page, instance, 'STATIC', 'Ações do editor', ss_left | ss_noprefix, 0, right_x,
		scale_dpi(44, d), col_w, scale_dpi(20, d), 0, s.font_bold)

	btn_w := scale_dpi(128, d)
	btn_h := scale_dpi(28, d)
	lbl_w := col_w - btn_w - scale_dpi(8, d)
	row_step := scale_dpi(38, d)
	start_y := scale_dpi(72, d)

	for i in 0 .. recorder_capture_count {
		y := start_y + i * row_step
		make_child(page, instance, 'STATIC', capture_shortcut_labels[i], ss_left | ss_noprefix,
			0, pad, y + scale_dpi(5, d), lbl_w, scale_dpi(20, d), 0, s.font)
		s.recorders[i] = make_child(page, instance, 'BUTTON', '', bs_pushbutton | ws_tabstop, 0,
			pad + col_w - btn_w, y, btn_w, btn_h, ctrl_recorder_base + i, s.font_mono)
	}

	for i in 0 .. recorder_editor_count {
		slot := recorder_capture_count + i
		y := start_y + i * row_step
		make_child(page, instance, 'STATIC', editor_shortcut_labels[i], ss_left | ss_noprefix, 0,
			right_x, y + scale_dpi(5, d), lbl_w, scale_dpi(20, d), 0, s.font)
		s.recorders[slot] = make_child(page, instance, 'BUTTON', '', bs_pushbutton | ws_tabstop,
			0, right_x + col_w - btn_w, y, btn_w, btn_h, ctrl_recorder_base + slot, s.font_mono)
	}

	banner_top := start_y + 4 * row_step + scale_dpi(14, d)
	s.banner_rect = C.RECT{
		left:   pad
		top:    banner_top
		right:  pad + full_w
		bottom: banner_top + scale_dpi(56, d)
	}
}

// build_tools_page constrói a grade em 2 colunas com as 13 ferramentas do editor.
fn build_tools_page(mut s SettingsState, instance voidptr, page voidptr, page_w int) {
	d := s.dpi
	pad := scale_dpi(18, d)
	full_w := page_w - 2 * pad
	col_gap := scale_dpi(24, d)
	col_w := (full_w - col_gap) / 2
	right_x := pad + col_w + col_gap

	tip := make_child(page, instance, 'STATIC',
		'Tecla única (sem modificador) no editor. As teclas 1, 2, F10 e PrintScreen são reservadas.',
		ss_left | ss_noprefix, 0, pad, scale_dpi(14, d), full_w, scale_dpi(20, d), 0, s.font_small)
	s.muted_labels << tip

	btn_w := scale_dpi(84, d)
	btn_h := scale_dpi(26, d)
	lbl_w := col_w - btn_w - scale_dpi(8, d)
	row_step := scale_dpi(38, d)
	start_y := scale_dpi(46, d)
	split := (toolbar_tools.len + 1) / 2 // 7 à esquerda, 6 à direita

	for idx, tool in toolbar_tools {
		slot := recorder_capture_count + recorder_editor_count + idx
		col_x := if idx < split { pad } else { right_x }
		row := if idx < split { idx } else { idx - split }
		y := start_y + row * row_step
		label := settings_tool_label(tool)
		make_child(page, instance, 'STATIC', label, ss_left | ss_noprefix, 0, col_x,
			y + scale_dpi(4, d), lbl_w, scale_dpi(20, d), 0, s.font)
		s.recorders[slot] = make_child(page, instance, 'BUTTON', '', bs_pushbutton | ws_tabstop,
			0, col_x + col_w - btn_w, y, btn_w, btn_h, ctrl_recorder_base + slot, s.font_mono)
	}
}

// settings_tool_label devolve o nome curto da ferramenta para a grade de configurações.
fn settings_tool_label(tool Tool) string {
	if tool == .select {
		return 'Selecionar / Recortar'
	}
	return tool_name(tool)
}

// populate_settings_fields preenche todos os controles a partir de state.draft.
fn populate_settings_fields(mut s SettingsState) {
	C.SetWindowTextW(s.folder_edit, s.draft.folder.to_wide())
	C.SendMessageW(s.zoom_combo, cb_setcursel, usize(int(s.draft.zoom)), 0)
	set_checked(s.autostart_check, s.draft.autostart)
	set_checked(s.all_monitors_check, s.draft.all_monitors)
	set_checked(s.snap_edges_check, s.draft.snap_edges)

	for slot in 0 .. recorder_total_count {
		update_recorder_caption(s, slot)
	}
	set_error(mut s, '')
}

fn set_checked(ctrl voidptr, checked bool) {
	C.SendMessageW(ctrl, bm_setcheck, if checked { bst_checked } else { bst_unchecked }, 0)
}

fn is_checked(ctrl voidptr) bool {
	return C.SendMessageW(ctrl, bm_getcheck, 0, 0) == isize(bst_checked)
}

// window_text lê o texto atual de um controle Win32 como string UTF-8.
fn window_text(hwnd voidptr) string {
	len := C.GetWindowTextLengthW(hwnd)
	if len <= 0 {
		return ''
	}
	mut buf := []u16{len: len + 1}
	got := C.GetWindowTextW(hwnd, buf.data, len + 1)
	if got <= 0 {
		return ''
	}
	return unsafe { string_from_wide2(buf.data, got) }
}

// switch_settings_tab mostra apenas a página da aba escolhida e cancela qualquer gravação em curso.
fn switch_settings_tab(mut s SettingsState, tab int) {
	if tab < 0 || tab >= 3 {
		return
	}
	stop_recording(mut s)
	s.active_tab = tab
	C.SendMessageW(s.tab_hwnd, tcm_setcursel, usize(tab), 0)
	for i in 0 .. 3 {
		C.ShowWindow(s.pages[i], if i == tab { sw_show } else { sw_hide })
	}
	if tab == 1 {
		refresh_conflict_banner(mut s)
	}
}

// recorder_mode informa qual conjunto de regras vale para o gravador de índice `slot`.
fn recorder_mode(slot int) RecorderMode {
	if slot < recorder_capture_count {
		return .global_combo
	}
	if slot < recorder_capture_count + recorder_editor_count {
		return .editor_combo
	}
	return .tool_key
}

// recorder_text devolve o rótulo de exibição do atalho atualmente salvo em draft para o slot.
fn recorder_text(draft Config, slot int) string {
	return match slot {
		0 { draft.screen.str() }
		1 { draft.region.str() }
		2 { draft.editor.str() }
		3 { draft.ocr.str() }
		4 { draft.copy.str() }
		5 { draft.save.str() }
		6 { draft.undo.str() }
		7 { draft.redo.str() }
		else {
			tool_idx := slot - (recorder_capture_count + recorder_editor_count)
			if tool_idx >= 0 && tool_idx < draft.tools.len {
				key_name(draft.tools[tool_idx])
			} else {
				'?'
			}
		}
	}
}

// apply_recorded_hotkey grava a combinação capturada no campo correspondente do rascunho.
fn apply_recorded_hotkey(mut draft Config, slot int, key Hotkey) {
	match slot {
		0 { draft.screen = key }
		1 { draft.region = key }
		2 { draft.editor = key }
		3 { draft.ocr = key }
		4 { draft.copy = key }
		5 { draft.save = key }
		6 { draft.undo = key }
		7 { draft.redo = key }
		else {
			tool_idx := slot - (recorder_capture_count + recorder_editor_count)
			if tool_idx >= 0 && tool_idx < draft.tools.len {
				draft.tools[tool_idx] = key.key
			}
		}
	}
}

// update_recorder_caption atualiza o texto do botão gravador.
fn update_recorder_caption(s SettingsState, slot int) {
	if slot < 0 || slot >= recorder_total_count {
		return
	}
	text := if s.recording_slot == slot { 'Pressione…' } else { recorder_text(s.draft, slot) }
	C.SetWindowTextW(s.recorders[slot], text.to_wide())
}

// start_recording ativa o gravador no slot pedido e pausa os atalhos globais do Windows para
// que apertar o atalho atual não dispare uma captura durante a gravação.
fn start_recording(mut s SettingsState, slot int) {
	if slot < 0 || slot >= recorder_total_count {
		return
	}
	if s.recording_slot == slot {
		stop_recording(mut s)
		return
	}
	prev := s.recording_slot
	s.recording_slot = slot
	if prev >= 0 {
		update_recorder_caption(s, prev)
	}
	if !s.hotkeys_paused {
		s.hotkeys_paused = true
		if s.app != unsafe { nil } {
			s.app.recording_hotkey = true
		}
		if s.owner != unsafe { nil } && C.IsWindow(s.owner) {
			unregister_hotkeys(s.owner)
		}
	}
	set_error(mut s, '')
	update_recorder_caption(s, slot)
}

// stop_recording encerra a gravação em andamento e re-registra os atalhos globais em vigor.
fn stop_recording(mut s SettingsState) {
	if s.recording_slot >= 0 {
		prev := s.recording_slot
		s.recording_slot = -1
		update_recorder_caption(s, prev)
	}
	if s.hotkeys_paused {
		s.hotkeys_paused = false
		if s.app != unsafe { nil } {
			s.app.recording_hotkey = false
		}
		if s.owner != unsafe { nil } && C.IsWindow(s.owner) && s.app != unsafe { nil } {
			register_hotkeys(s.owner, s.app.config) or {}
		}
	}
}

// is_modifier_vk diz se o código virtual é apenas uma tecla modificadora (Ctrl, Shift, Alt, Win).
fn is_modifier_vk(vk u32) bool {
	return vk in [u32(vk_shift), u32(vk_control), u32(vk_menu), u32(vk_lwin), u32(vk_rwin),
		u32(vk_lshift), u32(vk_rshift), u32(vk_lcontrol), u32(vk_rcontrol), u32(vk_lmenu),
		u32(vk_rmenu)]
}

// current_modifiers lê os modificadores pressionados agora na convenção do RegisterHotKey.
fn current_modifiers() u32 {
	mut mods := u32(0)
	if C.GetKeyState(vk_control) < 0 {
		mods |= mod_control
	}
	if C.GetKeyState(vk_shift) < 0 {
		mods |= mod_shift
	}
	if C.GetKeyState(vk_menu) < 0 {
		mods |= mod_alt
	}
	if C.GetKeyState(vk_lwin) < 0 || C.GetKeyState(vk_rwin) < 0 {
		mods |= mod_win
	}
	return mods
}

// record_key_event converte um evento de teclado (WM_KEYDOWN/WM_SYSKEYDOWN + modificadores) no
// resultado do gravador, respeitando as mesmas regras de src/config.v.
fn record_key_event(mode RecorderMode, vk u32, modifiers u32) KeyRecordResult {
	if vk == vk_escape {
		return KeyRecordResult{
			status: .cancel
		}
	}
	if is_modifier_vk(vk) {
		return KeyRecordResult{
			status: .ignore
		}
	}
	if !is_supported_key(vk) {
		return KeyRecordResult{
			status: .rejected
			reason: 'Tecla não suportada como atalho.'
		}
	}
	match mode {
		.global_combo {
			return KeyRecordResult{
				status: .accepted
				hotkey: Hotkey{
					modifiers: modifiers
					key:       vk
				}
			}
		}
		.editor_combo {
			key := Hotkey{
				modifiers: modifiers
				key:       vk
			}
			validate_editor_hotkey(key) or {
				return KeyRecordResult{
					status: .rejected
					reason: err.msg()
				}
			}
			return KeyRecordResult{
				status: .accepted
				hotkey: key
			}
		}
		.tool_key {
			if modifiers != 0 {
				return KeyRecordResult{
					status: .rejected
					reason: 'a tecla de ferramenta não aceita modificador'
				}
			}
			validate_tool_key(vk) or {
				return KeyRecordResult{
					status: .rejected
					reason: err.msg()
				}
			}
			return KeyRecordResult{
				status: .accepted
				hotkey: Hotkey{
					modifiers: 0
					key:       vk
				}
			}
		}
	}
}

// handle_settings_message intercepta teclas no laço de mensagens antes do IsDialogMessageW:
// quando um gravador está ativo, captura a combinação (incluindo Alt, F10 e PrintScreen);
// fora da gravação, trata Esc (Cancelar) e Enter (Salvar).
fn handle_settings_message(hwnd voidptr, mut s SettingsState, msg &C.MSG) bool {
	if s.recording_slot >= 0 {
		// No Windows, PrintScreen frequentemente chega apenas em WM_KEYUP.
		is_key := msg.message == wm_keydown || msg.message == wm_syskeydown
			|| (msg.message == wm_keyup && u32(msg.wParam) == vk_snapshot)
		if is_key {
			vk := u32(msg.wParam)
			result := record_key_event(recorder_mode(s.recording_slot), vk, current_modifiers())
			match result.status {
				.ignore {
					return true
				}
				.cancel {
					stop_recording(mut s)
					set_error(mut s, '')
					return true
				}
				.rejected {
					set_error(mut s, result.reason)
					C.MessageBeep(mb_iconwarning)
					return true
				}
				.accepted {
					slot := s.recording_slot
					apply_recorded_hotkey(mut s.draft, slot, result.hotkey)
					stop_recording(mut s)
					update_recorder_caption(s, slot)
					set_error(mut s, '')
					if s.active_tab == 1 {
						refresh_conflict_banner(mut s)
					} else if s.active_tab == 2 {
						s.draft.check_tools() or { set_error(mut s, err.msg()) }
					}
					return true
				}
			}
		}
		if msg.message == wm_char || msg.message == wm_syschar {
			return true
		}
		return false
	}

	if msg.message == wm_keydown {
		vk := u32(msg.wParam)
		if vk == vk_escape {
			if C.SendMessageW(s.zoom_combo, cb_getdroppedstate, 0, 0) != 0 {
				return false
			}
			C.DestroyWindow(hwnd)
			return true
		}
		if vk == vk_return {
			focused := C.GetFocus()
			// Se o foco está no campo de pasta (ou na própria janela), Enter salva.
			// Em outros botões, deixa o IsDialogMessageW acionar o botão focado.
			if focused == s.folder_edit || focused == hwnd {
				save_settings(mut s)
				return true
			}
		}
	}
	return false
}

// detect_draft_conflicts verifica conflitos internos no rascunho e testa no Windows se algum
// atalho global novo já está ocupado por outro programa (via RegisterHotKey temporário).
fn detect_draft_conflicts(draft Config, active Config, probe_hwnd voidptr) string {
	draft.check_hotkeys() or { return 'Conflito na configuração: ${err}.' }

	if probe_hwnd == unsafe { nil } {
		return ''
	}
	active_globals := [active.screen, active.region, active.editor, active.ocr]
	draft_globals := [draft.screen, draft.region, draft.editor, draft.ocr]
	mut busy := []string{}
	for idx, key in draft_globals {
		if key in active_globals {
			continue
		}
		if C.RegisterHotKey(probe_hwnd, hotkey_probe_id, key.modifiers | mod_norepeat, key.key) {
			C.UnregisterHotKey(probe_hwnd, hotkey_probe_id)
		} else {
			busy << '${capture_shortcut_labels[idx]} (${key})'
		}
	}
	if busy.len > 0 {
		return 'Conflito no Windows — em uso por outro programa: ${busy.join(', ')}.'
	}
	return ''
}

// refresh_conflict_banner atualiza o texto e a cor do aviso de conflitos na aba Atalhos.
fn refresh_conflict_banner(mut s SettingsState) {
	active := if s.app != unsafe { nil } { s.app.config } else { default_config() }
	// Só sonda o Windows quando os atalhos do próprio VShot não estão pausados.
	mut probe := voidptr(unsafe { nil })
	if !s.hotkeys_paused {
		probe = s.hwnd
	}
	conflict := detect_draft_conflicts(s.draft, active, probe)
	if conflict != '' {
		s.has_conflict = true
		s.conflict_text = conflict
	} else {
		s.has_conflict = false
		s.conflict_text = 'Nenhum conflito detectado nos atalhos globais do Windows.'
	}
	if s.pages[1] != unsafe { nil } {
		C.InvalidateRect(s.pages[1], &s.banner_rect, true)
	}
}

// set_error mostra (ou limpa) a mensagem de erro no rodapé da janela.
fn set_error(mut s SettingsState, message string) {
	if s.error_label != unsafe { nil } {
		C.SetWindowTextW(s.error_label, message.to_wide())
	}
}

// choose_folder_action abre o seletor nativo de pasta do Windows e atualiza o campo.
fn choose_folder_action(mut s SettingsState) {
	stop_recording(mut s)
	mut temp := s.draft.clone()
	current := window_text(s.folder_edit).trim_space()
	if current != '' {
		temp.folder = current
	}
	start_dir := temp.output_path()
	mut buf := []u16{len: 1024}
	initial := if os.is_dir(start_dir) { start_dir } else { os.dir(os.executable()) }
	if C.vshot_pick_folder(s.hwnd, initial.to_wide(), 'Escolher pasta das capturas'.to_wide(),
		buf.data, buf.len) != 0 {
		picked := unsafe { string_from_wide(buf.data) }
		if picked != '' {
			s.draft.folder = picked
			C.SetWindowTextW(s.folder_edit, picked.to_wide())
			set_error(mut s, '')
		}
	}
}

// open_folder_action abre a pasta atual das capturas no Explorador de Arquivos.
fn open_folder_action(mut s SettingsState) {
	stop_recording(mut s)
	mut temp := s.draft.clone()
	current := window_text(s.folder_edit).trim_space()
	if current != '' {
		temp.folder = current
	}
	dir := temp.output_path()
	ensure_dir(dir) or {
		set_error(mut s, 'Não foi possível criar/abrir a pasta: ${err}')
		return
	}
	open_folder_in_explorer(s.hwnd, dir)
}

// sync_general_to_draft copia os valores dos controles da aba Geral para state.draft.
fn sync_general_to_draft(mut s SettingsState) {
	s.draft.folder = window_text(s.folder_edit).trim_space()
	sel := int(C.SendMessageW(s.zoom_combo, cb_getcursel, 0, 0))
	if sel >= 0 && sel < wheel_names.len {
		s.draft.zoom = unsafe { Wheel(sel) }
	}
	s.draft.autostart = is_checked(s.autostart_check)
	s.draft.all_monitors = is_checked(s.all_monitors_check)
	s.draft.snap_edges = is_checked(s.snap_edges_check)
}

// save_settings valida o rascunho, aplica atalhos com rollback em caso de conflito, grava
// vshot.ini, atualiza o carimbo de data para evitar releitura duplicada e fecha a janela.
fn save_settings(mut s SettingsState) {
	stop_recording(mut s)
	sync_general_to_draft(mut s)

	s.draft.validate() or {
		set_error(mut s, err.msg())
		C.MessageBeep(mb_iconwarning)
		return
	}

	if s.owner != unsafe { nil } && C.IsWindow(s.owner) && s.app != unsafe { nil } {
		unregister_hotkeys(s.owner)
		register_hotkeys(s.owner, s.draft) or {
			register_hotkeys(s.owner, s.app.config) or {}
			msg := '${err}. Os atalhos anteriores continuam valendo.'
			set_error(mut s, msg)
			s.has_conflict = true
			s.conflict_text = 'Conflito no Windows: ${err}.'
			if s.pages[1] != unsafe { nil } {
				C.InvalidateRect(s.pages[1], &s.banner_rect, true)
			}
			C.MessageBeep(mb_iconwarning)
			return
		}
	}

	path := config_path()
	os.write_file(path, s.draft.text()) or {
		if s.owner != unsafe { nil } && C.IsWindow(s.owner) && s.app != unsafe { nil } {
			unregister_hotkeys(s.owner)
			register_hotkeys(s.owner, s.app.config) or {}
		}
		set_error(mut s, 'Falha ao gravar ${config_file}: ${err}')
		C.MessageBeep(mb_iconwarning)
		return
	}

	if s.app != unsafe { nil } {
		s.app.config = s.draft.clone()
		s.app.config_stamp = os.file_last_mod_unix(path)
		if s.owner != unsafe { nil } && C.IsWindow(s.owner) {
			tray_retip(s.owner, s.app.config)
			apply_autostart(s.app.config.autostart) or { tray_notify(s.owner, app_name, err.msg()) }
			tray_notify(s.owner, 'Configurações aplicadas', tray_tip(s.app.config))
		}
	}

	C.DestroyWindow(s.hwnd)
}

// settings_command despacha cliques de botões das 3 abas e do rodapé.
fn settings_command(mut s SettingsState, id int, notify u32) {
	if notify != bn_clicked {
		return
	}
	if id >= ctrl_recorder_base && id < ctrl_recorder_base + recorder_total_count {
		start_recording(mut s, id - ctrl_recorder_base)
		return
	}
	match id {
		ctrl_folder_choose {
			choose_folder_action(mut s)
		}
		ctrl_folder_open {
			open_folder_action(mut s)
		}
		ctrl_restore {
			stop_recording(mut s)
			s.draft = default_config()
			populate_settings_fields(mut s)
			refresh_conflict_banner(mut s)
		}
		ctrl_edit_ini {
			stop_recording(mut s)
			path := config_path()
			if !os.exists(path) {
				os.write_file(path, s.draft.text()) or {}
			}
			open_config_file(s.hwnd)
		}
		ctrl_cancel {
			stop_recording(mut s)
			C.DestroyWindow(s.hwnd)
		}
		ctrl_save {
			save_settings(mut s)
		}
		else {}
	}
}

// settings_proc é a rotina de janela da janela principal de configurações.
fn settings_proc(hwnd voidptr, message u32, wparam usize, lparam isize) isize {
	if message == wm_create {
		create := unsafe { &C.CREATESTRUCTW(lparam) }
		C.SetWindowLongPtrW(hwnd, gwlp_userdata, isize(create.lpCreateParams))
		return 0
	}
	pointer := voidptr(C.GetWindowLongPtrW(hwnd, gwlp_userdata))
	if pointer == unsafe { nil } {
		return C.DefWindowProcW(hwnd, message, wparam, lparam)
	}
	mut s := unsafe { &SettingsState(pointer) }

	match message {
		wm_command {
			id := int(u32(wparam) & 0xffff)
			notify := u32((wparam >> 16) & 0xffff)
			settings_command(mut s, id, notify)
			return 0
		}
		wm_notify {
			hdr := unsafe { &C.NMHDR(lparam) }
			if hdr.hwndFrom == s.tab_hwnd && hdr.code == tcn_selchange {
				sel := int(C.SendMessageW(s.tab_hwnd, tcm_getcursel, 0, 0))
				switch_settings_tab(mut s, sel)
				return 0
			}
		}
		wm_ctlcolorstatic {
			hdc := voidptr(wparam)
			ctrl := voidptr(lparam)
			C.SetBkMode(hdc, transparent_bk)
			if ctrl == s.error_label {
				C.SetTextColor(hdc, settings_error_color)
			} else {
				C.SetTextColor(hdc, settings_text_color)
			}
			C.SetBkColor(hdc, C.GetSysColor(color_btnface))
			return isize(s.dialog_brush)
		}
		wm_activate {
			if u32(wparam & 0xffff) == wa_inactive {
				stop_recording(mut s)
			} else if s.active_tab == 1 {
				refresh_conflict_banner(mut s)
			}
		}
		wm_close {
			stop_recording(mut s)
			C.DestroyWindow(hwnd)
			return 0
		}
		wm_destroy {
			stop_recording(mut s)
			s.done = true
			return 0
		}
		else {}
	}
	return C.DefWindowProcW(hwnd, message, wparam, lparam)
}

// settings_page_proc trata cada página interna de aba: fundo branco coerente com o estilo
// visual moderno, cor dos textos auxiliares, banner de conflitos e encaminhamento de comandos.
fn settings_page_proc(hwnd voidptr, message u32, wparam usize, lparam isize) isize {
	if message == wm_create {
		create := unsafe { &C.CREATESTRUCTW(lparam) }
		C.SetWindowLongPtrW(hwnd, gwlp_userdata, isize(create.lpCreateParams))
		return 0
	}
	pointer := voidptr(C.GetWindowLongPtrW(hwnd, gwlp_userdata))
	if pointer == unsafe { nil } {
		return C.DefWindowProcW(hwnd, message, wparam, lparam)
	}
	mut s := unsafe { &SettingsState(pointer) }

	match message {
		wm_erasebkgnd {
			hdc := voidptr(wparam)
			mut rect := C.RECT{}
			C.GetClientRect(hwnd, &rect)
			C.FillRect(hdc, &rect, s.page_brush)
			return 1
		}
		wm_paint {
			mut paint := C.PAINTSTRUCT{}
			hdc := C.BeginPaint(hwnd, &paint)
			C.FillRect(hdc, &paint.rcPaint, s.page_brush)
			if hwnd == s.pages[1] {
				paint_conflict_banner(hdc, s)
			}
			C.EndPaint(hwnd, &paint)
			return 0
		}
		wm_ctlcolorstatic, wm_ctlcolorbtn {
			hdc := voidptr(wparam)
			ctrl := voidptr(lparam)
			C.SetBkColor(hdc, settings_page_bg)
			if ctrl in s.muted_labels {
				C.SetTextColor(hdc, settings_muted_color)
			} else {
				C.SetTextColor(hdc, settings_text_color)
			}
			return isize(s.page_brush)
		}
		wm_command {
			id := int(u32(wparam) & 0xffff)
			notify := u32((wparam >> 16) & 0xffff)
			settings_command(mut s, id, notify)
			return 0
		}
		else {}
	}
	return C.DefWindowProcW(hwnd, message, wparam, lparam)
}

// paint_conflict_banner desenha a faixa de status/conflito na base da aba Atalhos.
fn paint_conflict_banner(hdc voidptr, s &SettingsState) {
	bg_color := if s.has_conflict { settings_warn_bg } else { settings_ok_bg }
	banner_border := if s.has_conflict { settings_warn_border } else { settings_ok_border }
	text_color := if s.has_conflict { settings_warn_text } else { settings_ok_text }

	brush := C.CreateSolidBrush(bg_color)
	pen := C.CreatePen(ps_solid, 1, banner_border)
	old_brush := C.SelectObject(hdc, brush)
	old_pen := C.SelectObject(hdc, pen)
	radius := scale_dpi(8, s.dpi)
	C.RoundRect(hdc, s.banner_rect.left, s.banner_rect.top, s.banner_rect.right,
		s.banner_rect.bottom, radius, radius)
	C.SelectObject(hdc, old_brush)
	C.SelectObject(hdc, old_pen)
	C.DeleteObject(brush)
	C.DeleteObject(pen)

	old_font := C.SelectObject(hdc, s.font_small)
	C.SetBkMode(hdc, transparent_bk)
	C.SetTextColor(hdc, text_color)
	pad_x := scale_dpi(12, s.dpi)
	pad_y := scale_dpi(8, s.dpi)
	mut text_rect := C.RECT{
		left:   s.banner_rect.left + pad_x
		top:    s.banner_rect.top + pad_y
		right:  s.banner_rect.right - pad_x
		bottom: s.banner_rect.bottom - pad_y
	}
	C.DrawTextW(hdc, s.conflict_text.to_wide(), -1, &text_rect,
		dt_wordbreak | dt_noprefix | dt_end_ellipsis | dt_editcontrol)
	C.SelectObject(hdc, old_font)
}
