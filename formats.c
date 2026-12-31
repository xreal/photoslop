#include <stdint.h>
#include <stdlib.h>
#include <string.h>

// The stable, simple libwebp ABI; no codec-owned pointer crosses into Blood.
extern int WebPGetInfo(const uint8_t *, size_t, int *, int *);
extern uint8_t *WebPDecodeRGBAInto(const uint8_t *, size_t, uint8_t *, size_t, int);
extern size_t WebPEncodeRGBA(const uint8_t *, int, int, int, float, uint8_t **);
extern void WebPFree(void *);

uint64_t photoslop_webp(const uint8_t *data, size_t n, uint8_t *rgba, size_t cap) {
    int w, h;
    if (!WebPGetInfo(data, n, &w, &h) || w < 1 || h < 1) return 0;
    if (cap && ((uint64_t)w*h*4 != cap || !WebPDecodeRGBAInto(data, n, rgba, cap, w*4))) return 0;
    return ((uint64_t)w << 32) | (unsigned)h;
}

uint64_t photoslop_compress(const uint8_t *rgba, size_t len, uint32_t w, uint32_t h,
                            uint32_t quality, uint8_t *dst, size_t cap) {
    if (!w || !h || w > 16383 || h > 16383 || (uint64_t)w*h*4 != len) return 0;
    uint8_t *encoded = NULL;
    size_t n = WebPEncodeRGBA(rgba, w, h, w*4, quality, &encoded);
    if (n && n <= cap) memcpy(dst, encoded, n);
    WebPFree(encoded);
    return n;
}

#ifndef __APPLE__
#include <libheif/heif.h>
uint64_t photoslop_heic(const uint8_t *data, size_t n, uint8_t *rgba, size_t cap) {
    struct heif_context *ctx = heif_context_alloc();
    if (!ctx) return 0;
    struct heif_image_handle *handle = NULL;
    struct heif_image *image = NULL;
    uint64_t size = 0;
    if (heif_context_read_from_memory_without_copy(ctx, data, n, NULL).code ||
        heif_context_get_primary_image_handle(ctx, &handle).code) goto done;
    int w = heif_image_handle_get_width(handle), h = heif_image_handle_get_height(handle);
    if (w <= 0 || h <= 0) goto done;
    if (cap) {
        if ((uint64_t)w*h*4 != cap ||
            heif_decode_image(handle, &image, heif_colorspace_RGB, heif_chroma_interleaved_RGBA, NULL).code ||
            heif_image_get_width(image, heif_channel_interleaved) != w ||
            heif_image_get_height(image, heif_channel_interleaved) != h) goto done;
        int stride;
        const uint8_t *src = heif_image_get_plane_readonly(image, heif_channel_interleaved, &stride);
        if (!src || stride < w*4) goto done;
        for (int y=0; y<h; y++) memcpy(rgba + (size_t)y*w*4, src + (size_t)y*stride, w*4);
    }
    size = ((uint64_t)w << 32) | (unsigned)h;
done:
    if (image) heif_image_release(image);
    if (handle) heif_image_handle_release(handle);
    heif_context_free(ctx);
    return size;
}
#endif
