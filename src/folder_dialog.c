/* Helpers Win32 em C para a janela de configurações:
 * 1. Inicialização sob demanda do comctl32.dll (InitCommonControlsEx), evitando carregar a DLL na partida.
 * 2. Seletor nativo de pastas do Windows (IFileOpenDialog com FOS_PICKFOLDERS), carregando ole32.dll
 *    e SHCreateItemFromParsingName dinamicamente para manter consumo zero em repouso. */
#ifndef VSHOT_FOLDER_DIALOG_C
#define VSHOT_FOLDER_DIALOG_C

#include <windows.h>
#include <commctrl.h>
#include <shobjidl.h>
#include <string.h>

typedef BOOL(WINAPI *vshot_init_cc_fn)(const INITCOMMONCONTROLSEX *);
typedef HRESULT(WINAPI *vshot_co_init_fn)(LPVOID, DWORD);
typedef void(WINAPI *vshot_co_uninit_fn)(void);
typedef HRESULT(WINAPI *vshot_co_create_fn)(REFCLSID, LPUNKNOWN, DWORD, REFIID, LPVOID *);
typedef void(WINAPI *vshot_co_free_fn)(LPVOID);
typedef HRESULT(WINAPI *vshot_sh_create_item_fn)(PCWSTR, IBindCtx *, REFIID, void **);

static const GUID VSHOT_CLSID_FileOpenDialog = {
    0xdc1c5a9c, 0xe88a, 0x4dde, {0xa5, 0xa1, 0x60, 0xf8, 0x2a, 0x20, 0xae, 0xf7}
};
static const GUID VSHOT_IID_IFileOpenDialog = {
    0xd57c7288, 0xd4ad, 0x4768, {0xbe, 0x02, 0x9d, 0x96, 0x95, 0x32, 0xd9, 0x60}
};
static const GUID VSHOT_IID_IShellItem = {
    0x43826d1e, 0xe718, 0x42ee, {0xbc, 0x55, 0xa1, 0xe2, 0x61, 0xc3, 0x7b, 0xfe}
};

/* Carrega o comctl32 sob demanda e registra as classes de abas e controles padrão. */
static int vshot_init_common_controls(void) {
    HMODULE mod = LoadLibraryW(L"comctl32.dll");
    if (!mod) {
        return 0;
    }
    vshot_init_cc_fn init_fn = (vshot_init_cc_fn)GetProcAddress(mod, "InitCommonControlsEx");
    if (!init_fn) {
        return 0;
    }
    INITCOMMONCONTROLSEX icc;
    icc.dwSize = sizeof(icc);
    icc.dwICC = ICC_TAB_CLASSES | ICC_STANDARD_CLASSES;
    return init_fn(&icc) ? 1 : 0;
}

/* Abre o seletor nativo de pastas do Windows (IFileOpenDialog com FOS_PICKFOLDERS).
 * Retorna 1 se o usuário escolheu uma pasta (gravada em out_path), ou 0 se cancelou/falhou. */
static int vshot_pick_folder(HWND owner, PCWSTR initial_dir, PCWSTR title, PWSTR out_path, int out_cap) {
    if (!out_path || out_cap <= 1) {
        return 0;
    }
    out_path[0] = L'\0';

    HMODULE ole32 = LoadLibraryW(L"ole32.dll");
    if (!ole32) {
        return 0;
    }
    vshot_co_init_fn co_init = (vshot_co_init_fn)GetProcAddress(ole32, "CoInitializeEx");
    vshot_co_uninit_fn co_uninit = (vshot_co_uninit_fn)GetProcAddress(ole32, "CoUninitialize");
    vshot_co_create_fn co_create = (vshot_co_create_fn)GetProcAddress(ole32, "CoCreateInstance");
    vshot_co_free_fn co_free = (vshot_co_free_fn)GetProcAddress(ole32, "CoTaskMemFree");
    if (!co_init || !co_uninit || !co_create || !co_free) {
        FreeLibrary(ole32);
        return 0;
    }

    HRESULT hr_init = co_init(NULL, COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    int need_uninit = SUCCEEDED(hr_init);
    if (FAILED(hr_init) && hr_init != RPC_E_CHANGED_MODE) {
        FreeLibrary(ole32);
        return 0;
    }

    int picked = 0;
    IFileOpenDialog *dialog = NULL;
    IShellItem *result = NULL;
    IShellItem *start_folder = NULL;
    PWSTR folder_path = NULL;

    HRESULT hr = co_create(
        &VSHOT_CLSID_FileOpenDialog,
        NULL,
        CLSCTX_INPROC_SERVER,
        &VSHOT_IID_IFileOpenDialog,
        (void **)&dialog
    );
    if (FAILED(hr) || !dialog) {
        goto done;
    }

    DWORD options = 0;
    if (SUCCEEDED(dialog->lpVtbl->GetOptions(dialog, &options))) {
        dialog->lpVtbl->SetOptions(
            dialog,
            options | FOS_PICKFOLDERS | FOS_FORCEFILESYSTEM | FOS_PATHMUSTEXIST
        );
    }

    if (title && title[0] != L'\0') {
        dialog->lpVtbl->SetTitle(dialog, title);
    }

    if (initial_dir && initial_dir[0] != L'\0') {
        HMODULE shell32 = GetModuleHandleW(L"shell32.dll");
        if (shell32) {
            vshot_sh_create_item_fn create_item = (vshot_sh_create_item_fn)GetProcAddress(
                shell32,
                "SHCreateItemFromParsingName"
            );
            if (create_item && SUCCEEDED(create_item(initial_dir, NULL, &VSHOT_IID_IShellItem, (void **)&start_folder))) {
                dialog->lpVtbl->SetFolder(dialog, start_folder);
            }
        }
    }

    if (SUCCEEDED(dialog->lpVtbl->Show(dialog, owner))) {
        if (SUCCEEDED(dialog->lpVtbl->GetResult(dialog, &result)) && result) {
            if (SUCCEEDED(result->lpVtbl->GetDisplayName(result, SIGDN_FILESYSPATH, &folder_path)) && folder_path) {
                wcsncpy(out_path, folder_path, (size_t)(out_cap - 1));
                out_path[out_cap - 1] = L'\0';
                picked = 1;
            }
        }
    }

done:
    if (folder_path) {
        co_free(folder_path);
    }
    if (start_folder) {
        start_folder->lpVtbl->Release(start_folder);
    }
    if (result) {
        result->lpVtbl->Release(result);
    }
    if (dialog) {
        dialog->lpVtbl->Release(dialog);
    }
    if (need_uninit) {
        co_uninit();
    }
    FreeLibrary(ole32);
    return picked;
}

#endif
