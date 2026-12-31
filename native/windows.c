#include <windows.h>
#include <commctrl.h>
#include <shellapi.h>
#include <stdint.h>

static HDROP files;
static UINT index_in_drop;
static HWND window;

static LRESULT CALLBACK receive_drop(HWND hwnd, UINT msg, WPARAM w, LPARAM l, UINT_PTR id, DWORD_PTR data) {
    if (msg == WM_DROPFILES) {
        if (files) DragFinish(files);
        files = (HDROP)w;
        index_in_drop = 0;
        return 0;
    }
    if (msg == WM_NCDESTROY) {
        RemoveWindowSubclass(hwnd, receive_drop, id);
        if (files) DragFinish(files);
        files = NULL;
    }
    return DefSubclassProc(hwnd, msg, w, l);
}

void photoslop_install(void) {
    window = GetActiveWindow();
    if (window && SetWindowSubclass(window, receive_drop, 1, 0)) DragAcceptFiles(window, TRUE);
}

static WCHAR path[32768];
uint64_t photoslop_path_size(void) {
    if (!files) return 0;
    UINT n = DragQueryFileW(files, index_in_drop, path, ARRAYSIZE(path));
    return WideCharToMultiByte(CP_UTF8, 0, path, n, NULL, 0, NULL, NULL);
}

void photoslop_take_path(uint8_t *dst, size_t len) {
    WideCharToMultiByte(CP_UTF8, 0, path, (int)wcslen(path), (char *)dst, (int)len, NULL, NULL);
    if (++index_in_drop >= DragQueryFileW(files, 0xFFFFFFFF, NULL, 0)) {
        DragFinish(files);
        files = NULL;
    }
}
float photoslop_scale(void) { return window ? GetDpiForWindow(window) / 96.0f : 1; }
float photoslop_magnification(void) { return 0; }

uint32_t photoslop_label(const uint8_t *text, size_t n, uint32_t face, float size,
                         uint32_t width, uint8_t *mask, size_t cap) {
    WCHAR label[512];
    int count = MultiByteToWideChar(CP_UTF8, 0, (const char*)text, (int)n, label, 512);
    if (count < 1 || !width) return 0;
    HDC dc = CreateCompatibleDC(NULL);
    BITMAPINFO info = {0};
    info.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
    info.bmiHeader.biWidth = width;
    info.bmiHeader.biHeight = -(int)(cap/width);
    info.bmiHeader.biPlanes = 1;
    info.bmiHeader.biBitCount = 32;
    uint8_t *bits = NULL;
    HBITMAP image = CreateDIBSection(dc, &info, DIB_RGB_COLORS, (void**)&bits, NULL, 0);
    if (!image) { DeleteDC(dc); return 0; }
    HFONT font = CreateFontW(-(int)size, 0, 0, 0, FW_BOLD, FALSE, FALSE, FALSE, DEFAULT_CHARSET,
        OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, ANTIALIASED_QUALITY, DEFAULT_PITCH,
        face == 1 ? L"Georgia" : face == 2 ? L"Consolas" : L"Arial");
    HGDIOBJ oldImage = SelectObject(dc, image), oldFont = SelectObject(dc, font);
    SetTextColor(dc, RGB(255,255,255));
    SetBkColor(dc, RGB(0,0,0));
    SetTextAlign(dc, TA_BASELINE);
    SIZE ext = {0};
    GetTextExtentPoint32W(dc, label, count, &ext);
    TextOutW(dc, (int)(size*0.18), (int)(size*1.12), label, count);
    GdiFlush();
    for (size_t i=0; i<cap; i++) mask[i] = bits[4*i];
    SelectObject(dc, oldImage);
    SelectObject(dc, oldFont);
    DeleteObject(font);
    DeleteObject(image);
    DeleteDC(dc);
    return (uint32_t)(ext.cx + size*0.36 + 1);
}
