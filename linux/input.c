// The Blood Linux host currently exposes neither a drop target nor a native window.
#include <stdint.h>
#include <stddef.h>

void photoslop_install(void) {}
uint64_t photoslop_path_size(void) { return 0; }
void photoslop_take_path(uint8_t *dst, size_t len) { (void)dst; (void)len; }
float photoslop_scale(void) { return 1; }
float photoslop_magnification(void) { return 0; }

#include <cairo/cairo.h>
#include <stdlib.h>
#include <string.h>

uint32_t photoslop_label(const uint8_t *text, size_t n, uint32_t face, float size,
                         uint32_t width, uint8_t *mask, size_t cap) {
    char *utf8 = malloc(n+1);
    if (!utf8 || !width) { free(utf8); return 0; }
    memcpy(utf8, text, n);
    utf8[n] = 0;
    cairo_surface_t *surface = cairo_image_surface_create_for_data(mask, CAIRO_FORMAT_A8, width, cap/width, width);
    cairo_t *cr = cairo_create(surface);
    cairo_select_font_face(cr, face == 1 ? "serif" : face == 2 ? "monospace" : "sans-serif",
                           CAIRO_FONT_SLANT_NORMAL, CAIRO_FONT_WEIGHT_BOLD);
    cairo_set_font_size(cr, size);
    cairo_move_to(cr, size*0.18, size*1.12);
    cairo_text_extents_t ext;
    cairo_text_extents(cr, utf8, &ext);
    cairo_show_text(cr, utf8);
    cairo_surface_flush(surface);
    cairo_destroy(cr);
    cairo_surface_destroy(surface);
    free(utf8);
    return (uint32_t)(ext.x_advance + size*0.36 + 1);
}
