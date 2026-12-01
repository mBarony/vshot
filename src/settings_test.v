module main

fn C.GetGuiResources(process voidptr, flags u32) u32

const gr_gdiobjects_settings = u32(0)
const gr_userobjects_settings = u32(1)

// destroy_settings_window fecha a janela de teste e devolve todos os objetos GDI criados.
fn destroy_settings_window(mut state SettingsState) {
	stop_recording(mut state)
	if state.hwnd != unsafe { nil } && C.IsWindow(state.hwnd) {
		C.DestroyWindow(state.hwnd)
	}
	state.hwnd = unsafe { nil }
	state.release_gdi()
}

// A validação do rascunho aplica as mesmas regras da leitura do vshot.ini: pasta não vazia,
// atalhos do editor com Ctrl ou Alt e sem Win, teclas de ferramenta válidas e todas únicas.
fn test_validacao_do_rascunho() ! {
	mut draft := default_config()
	draft.validate()!

	// clone isola o vetor de ferramentas para o rascunho não mutar a configuração ativa.
	mut copy := draft.clone()
	copy.tools[0] = u32(`Q`)
	assert draft.tools[0] != u32(`Q`)

	// Pasta vazia é recusada.
	mut empty_folder := default_config()
	empty_folder.folder = '   '
	if _ := empty_folder.validate() {
		assert false, 'pasta vazia deveria ser recusada'
	}

	// Atalho do editor sem Ctrl/Alt é recusado.
	mut no_mod_editor := default_config()
	no_mod_editor.copy = Hotkey{mod_shift, u32(`C`)}
	if _ := no_mod_editor.validate() {
		assert false, 'atalho do editor só com Shift deveria ser recusado'
	}

	// Atalho do editor com Win é recusado.
	mut win_editor := default_config()
	win_editor.save = Hotkey{mod_win | mod_control, u32(`S`)}
	if _ := win_editor.validate() {
		assert false, 'atalho do editor com Win deveria ser recusado'
	}
}

// Duplicatas entre atalhos globais/editor ou entre ferramentas são detectadas com motivo claro.
fn test_deteccao_de_duplicatas_no_rascunho() {
	mut dup_global := default_config()
	dup_global.region = dup_global.screen
	if _ := dup_global.validate() {
		assert false, 'atalhos globais duplicados deveriam ser recusados'
	} else {
		assert err.msg().contains('captura_tela') && err.msg().contains('captura_area')
	}

	mut dup_cross := default_config()
	dup_cross.copy = dup_cross.ocr
	if _ := dup_cross.validate() {
		assert false, 'atalho do editor igual a global deveria ser recusado'
	} else {
		assert err.msg().contains('captura_texto') && err.msg().contains('copiar')
	}

	mut dup_tool := default_config()
	dup_tool.tools[1] = dup_tool.tools[0]
	if _ := dup_tool.validate() {
		assert false, 'teclas de ferramentas duplicadas deveriam ser recusadas'
	} else {
		assert err.msg().contains('selecionar') && err.msg().contains('seta')
	}
}

// As teclas 1, 2, F10 e PrintScreen continuam reservadas e são recusadas para ferramentas.
fn test_teclas_reservadas_de_ferramentas() {
	for reserved in [u32(0x31), 0x32, 0x79, 0x2c] {
		assert is_reserved_tool_key(reserved)
		mut draft := default_config()
		draft.tools[0] = reserved
		if _ := draft.validate() {
			assert false, 'tecla reservada ${key_name(reserved)} deveria ser recusada'
		} else {
			assert err.msg().contains('não serve para ferramenta')
		}
	}
	assert !is_reserved_tool_key(u32(`Q`))
}

// Conversão de WM_KEYDOWN/WM_SYSKEYDOWN + modificadores para combinação de teclas no gravador.
fn test_conversao_teclado_no_gravador() {
	// Modificadores sozinhos são ignorados enquanto o usuário monta a combinação.
	for mod_vk in [u32(vk_shift), u32(vk_control), u32(vk_menu), u32(vk_lwin), u32(vk_rcontrol)] {
		res := record_key_event(.global_combo, mod_vk, mod_control)
		assert res.status == .ignore
	}

	// Esc cancela a gravação em qualquer modo.
	for mode in [RecorderMode.global_combo, .editor_combo, .tool_key] {
		res := record_key_event(mode, vk_escape, 0)
		assert res.status == .cancel
	}

	// Global aceita combinações com Ctrl/Shift/Alt/Win, teclas de função e PrintScreen.
	g1 := record_key_event(.global_combo, u32(`4`), mod_control | mod_shift)
	assert g1.status == .accepted && g1.hotkey == Hotkey{mod_control | mod_shift, u32(`4`)}

	g2 := record_key_event(.global_combo, vk_snapshot, mod_alt)
	assert g2.status == .accepted && g2.hotkey.str() == 'Alt+PrintScreen'

	g3 := record_key_event(.global_combo, u32(0x7b), 0) // F12
	assert g3.status == .accepted && g3.hotkey.str() == 'F12'

	// Tecla não suportada (Enter, Espaço) é rejeitada.
	bad := record_key_event(.global_combo, vk_return, mod_control)
	assert bad.status == .rejected

	// Editor exige Ctrl ou Alt e proíbe Win.
	e_ok := record_key_event(.editor_combo, u32(`Z`), mod_control | mod_shift)
	assert e_ok.status == .accepted && e_ok.hotkey.str() == 'Ctrl+Shift+Z'

	e_no_mod := record_key_event(.editor_combo, u32(`Z`), mod_shift)
	assert e_no_mod.status == .rejected && e_no_mod.reason.contains('Ctrl ou Alt')

	e_win := record_key_event(.editor_combo, u32(`S`), mod_win | mod_control)
	assert e_win.status == .rejected && e_win.reason.contains('Win')

	// Ferramenta exige tecla única sem modificador e sem teclas reservadas.
	t_ok := record_key_event(.tool_key, u32(`Q`), 0)
	assert t_ok.status == .accepted && t_ok.hotkey == Hotkey{0, u32(`Q`)}

	t_mod := record_key_event(.tool_key, u32(`Q`), mod_control)
	assert t_mod.status == .rejected && t_mod.reason.contains('modificador')

	for reserved in [u32(0x31), 0x32, 0x79, 0x2c] {
		t_res := record_key_event(.tool_key, reserved, 0)
		assert t_res.status == .rejected && t_res.reason.contains('não serve para ferramenta')
	}
}

// Iniciar a gravação pausa os atalhos globais (sinalizado em App.recording_hotkey) e cancelar
// com Esc ou fechar restaura o estado limpo.
fn test_estado_de_gravacao_pausa_e_restaura_atalhos() ! {
	mut app := App{
		config: default_config()
	}
	mut state := SettingsState{
		app:   unsafe { &app }
		draft: app.config.clone()
	}
	create_settings_window(mut state)!
	defer {
		destroy_settings_window(mut state)
	}

	assert !app.recording_hotkey
	start_recording(mut state, 0)
	assert state.recording_slot == 0
	assert state.hotkeys_paused
	assert app.recording_hotkey
	assert window_text(state.recorders[0]) == 'Pressione…'

	// Esc cancela a gravação e devolve o rótulo original.
	esc_msg := C.MSG{
		message: wm_keydown
		wParam:  usize(vk_escape)
	}
	assert handle_settings_message(state.hwnd, mut state, &esc_msg)
	assert state.recording_slot == -1
	assert !state.hotkeys_paused
	assert !app.recording_hotkey
	assert window_text(state.recorders[0]) == app.config.screen.str()

	// Notificação WM_NOTIFY/TCN_SELCHANGE do controle de abas alterna a aba ativa.
	assert tcn_selchange == u32(C.TCN_SELCHANGE)
	C.SendMessageW(state.tab_hwnd, tcm_setcursel, usize(1), 0)
	hdr := C.NMHDR{
		hwndFrom: state.tab_hwnd
		idFrom:   usize(ctrl_tab)
		code:     tcn_selchange
	}
	C.SendMessageW(state.hwnd, wm_notify, usize(ctrl_tab), isize(voidptr(&hdr)))
	assert state.active_tab == 1
}

// Quando outro programa/janela já registrou um atalho global no Windows, detect_draft_conflicts
// identifica o conflito pelo RegisterHotKey.
fn test_deteccao_de_conflito_externo_registerhotkey() ! {
	mut state := SettingsState{
		draft: default_config()
	}
	hwnd := create_settings_window(mut state)!
	defer {
		destroy_settings_window(mut state)
	}

	// Registra um atalho incomum (Ctrl+Alt+Shift+F22) como se fosse outro programa no Windows.
	taken := Hotkey{mod_control | mod_alt | mod_shift, u32(0x85)} // F22
	if C.RegisterHotKey(hwnd, 200, taken.modifiers | mod_norepeat, taken.key) {
		defer {
			C.UnregisterHotKey(hwnd, 200)
		}
		mut draft := default_config()
		draft.screen = taken
		msg := detect_draft_conflicts(draft, default_config(), hwnd)
		assert msg.contains('outro programa') && msg.contains('F22')
	}
}

// Abrir, trocar abas, restaurar padrões e fechar a janela de configurações repetidas vezes
// não pode vazar objetos GDI nem USER no processo.
fn test_ciclo_de_vida_sem_vazamento_gdi_e_user() ! {
	proc := C.GetCurrentProcess()

	// Primeira rodada aquece a carga sob demanda do comctl32 e das classes da janela.
	mut warmup := SettingsState{
		draft: default_config()
	}
	create_settings_window(mut warmup)!
	assert C.IsWindow(warmup.hwnd)
	switch_settings_tab(mut warmup, 1)
	switch_settings_tab(mut warmup, 2)
	switch_settings_tab(mut warmup, 0)
	destroy_settings_window(mut warmup)
	assert !C.IsWindow(warmup.hwnd)

	gdi_before := C.GetGuiResources(proc, gr_gdiobjects_settings)
	user_before := C.GetGuiResources(proc, gr_userobjects_settings)

	for _ in 0 .. 5 {
		mut s := SettingsState{
			draft: default_config()
		}
		hwnd := create_settings_window(mut s)!
		assert C.IsWindow(hwnd)
		assert window_text(s.folder_edit) == default_config().folder

		// Altera campos e testa troca entre as 3 abas e "Restaurar padrão".
		C.SetWindowTextW(s.folder_edit, 'C:\\Temp\\VShotTeste'.to_wide())
		switch_settings_tab(mut s, 1)
		assert s.active_tab == 1
		switch_settings_tab(mut s, 2)
		assert s.active_tab == 2
		settings_command(mut s, ctrl_restore, bn_clicked)
		assert window_text(s.folder_edit) == default_config().folder

		destroy_settings_window(mut s)
		assert !C.IsWindow(hwnd)
	}

	gdi_after := C.GetGuiResources(proc, gr_gdiobjects_settings)
	user_after := C.GetGuiResources(proc, gr_userobjects_settings)
	assert gdi_after == gdi_before, 'vazou objeto GDI: antes=${gdi_before}, depois=${gdi_after}'
	assert user_after == user_before, 'vazou objeto USER: antes=${user_before}, depois=${user_after}'
}
