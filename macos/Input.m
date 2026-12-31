#import <AppKit/AppKit.h>

// Blood owns window lifecycle and rendering. Forward its delegate callbacks
// unchanged and register only the missing file URL destination.
@interface PhotoInput : NSObject <NSWindowDelegate, NSDraggingDestination>
@property (weak) NSWindow *window;
@property (strong) id<NSWindowDelegate> original;
@property (strong) NSArray<NSURL *> *files;
@property NSUInteger index;
@property CGFloat magnification;
@end

@implementation PhotoInput
- (BOOL)respondsToSelector:(SEL)selector {
    return [super respondsToSelector:selector] || [self.original respondsToSelector:selector];
}
- (id)forwardingTargetForSelector:(SEL)selector { return self.original; }
- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)sender {
    return sender.draggingSourceOperationMask & NSDragOperationCopy;
}
- (BOOL)performDragOperation:(id<NSDraggingInfo>)sender {
    self.files = [sender.draggingPasteboard readObjectsForClasses:@[NSURL.class]
        options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}];
    self.index = 0;
    return self.files.count > 0;
}
- (void)zoom:(NSMagnificationGestureRecognizer *)gesture {
    self.magnification += gesture.magnification;
    gesture.magnification = 0;
}
@end

static PhotoInput *input;

void photoslop_install(void) {
    NSWindow *window = NSApp.keyWindow ?: NSApp.mainWindow;
    if (!window) window = NSApp.orderedWindows.firstObject;
    if (!window) return;
    input = [PhotoInput new];
    input.window = window;
    input.original = window.delegate;
    window.delegate = input;
    [window registerForDraggedTypes:@[NSPasteboardTypeFileURL]];
    [window.contentView addGestureRecognizer:[[NSMagnificationGestureRecognizer alloc]
        initWithTarget:input action:@selector(zoom:)]];
}

uint64_t photoslop_path_size(void) {
    return input.index < input.files.count ? [input.files[input.index].path lengthOfBytesUsingEncoding:NSUTF8StringEncoding] : 0;
}

void photoslop_take_path(uint8_t *dst, size_t length) {
    NSString *path = input.files[input.index++].path;
    if (length == [path lengthOfBytesUsingEncoding:NSUTF8StringEncoding]) memcpy(dst, path.UTF8String, length);
    if (input.index == input.files.count) input.files = nil;
}

float photoslop_scale(void) { return input.window.backingScaleFactor ?: 1; }
float photoslop_magnification(void) {
    CGFloat value = input.magnification;
    input.magnification = 0;
    return value;
}

#import <ImageIO/ImageIO.h>

uint64_t photoslop_heic(const uint8_t *data, size_t n, uint8_t *rgba, size_t cap) {
    @autoreleasepool {
        NSData *bytes = [NSData dataWithBytesNoCopy:(void *)data length:n freeWhenDone:NO];
        CGImageSourceRef src = CGImageSourceCreateWithData((__bridge CFDataRef)bytes, NULL);
        if (!src) return 0;
        NSDictionary *meta = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(src, 0, NULL));
        NSUInteger w = [meta[(id)kCGImagePropertyPixelWidth] unsignedIntegerValue];
        NSUInteger h = [meta[(id)kCGImagePropertyPixelHeight] unsignedIntegerValue];
        if ([meta[(id)kCGImagePropertyOrientation] integerValue] >= 5) {
            NSUInteger tmp = w; w = h; h = tmp;
        }
        if (!w || !h || w > 32000000 / h || (cap && cap != w*h*4)) { CFRelease(src); return 0; }
        if (cap) {
            NSDictionary *options = @{(id)kCGImageSourceCreateThumbnailFromImageAlways: @YES,
                (id)kCGImageSourceCreateThumbnailWithTransform: @YES,
                (id)kCGImageSourceThumbnailMaxPixelSize: @(MAX(w,h))};
            CGImageRef image = CGImageSourceCreateThumbnailAtIndex(src, 0, (__bridge CFDictionaryRef)options);
            CGColorSpaceRef rgb = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
            CGContextRef ctx = CGBitmapContextCreate(rgba, w, h, 8, w*4, rgb, kCGImageAlphaPremultipliedLast);
            CGColorSpaceRelease(rgb);
            if (ctx && image) CGContextDrawImage(ctx, CGRectMake(0,0,w,h), image);
            CGContextRelease(ctx);
            CGImageRelease(image);
            if (!ctx || !image) { CFRelease(src); return 0; }
            for (size_t i=0; i<cap; i+=4) {
                unsigned a = rgba[i+3];
                if (a && a<255) for (int j=0; j<3; j++) rgba[i+j] = MIN(255, rgba[i+j]*255/a);
            }
        }
        CFRelease(src);
        return (w << 32) | h;
    }
}

#import <CoreText/CoreText.h>

// White glyph coverage on black. Blood does the same compositing for all hosts.
uint32_t photoslop_label(const uint8_t *text, size_t n, uint32_t face, float size,
                         uint32_t width, uint8_t *mask, size_t cap) {
    @autoreleasepool {
        NSString *s = [[NSString alloc] initWithBytes:text length:n encoding:NSUTF8StringEncoding];
        if (!s || !width || !cap) return 0;
        CGColorSpaceRef grey = CGColorSpaceCreateDeviceGray();
        CGContextRef ctx = CGBitmapContextCreate(mask, width, cap/width, 8, width, grey, kCGImageAlphaNone);
        CGColorSpaceRelease(grey);
        if (!ctx) return 0;
        CFStringRef name = face == 1 ? CFSTR("Georgia-Bold") : face == 2 ? CFSTR("Menlo-Bold") : CFSTR("HelveticaNeue-Bold");
        CTFontRef font = CTFontCreateWithName(name, size, NULL);
        NSDictionary *attrs = @{(id)kCTFontAttributeName: (__bridge id)font,
                                (id)kCTForegroundColorFromContextAttributeName: @YES};
        NSAttributedString *line = [[NSAttributedString alloc] initWithString:s attributes:attrs];
        CTLineRef run = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)line);
        CGContextSetGrayFillColor(ctx, 1, 1);
        CGContextSetTextPosition(ctx, size*0.18, (CGFloat)(cap/width) - size*1.12);
        CTLineDraw(run, ctx);
        CGFloat length = CTLineGetTypographicBounds(run, NULL, NULL, NULL);
        CFRelease(run);
        CFRelease(font);
        CGContextRelease(ctx);
        return (uint32_t)MIN(width, ceil(length + size*0.36));
    }
}
