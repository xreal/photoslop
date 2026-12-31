OS := $(shell uname -s)
ifeq ($(OS),Darwin)
export SDKROOT := $(shell xcrun --sdk macosx --show-sdk-path)
WEBP_PREFIX ?= /opt/homebrew/opt/webp
CODECS := .build/codecs/libwebp.a .build/codecs/libsharpyuv.a
endif

.PHONY: build run check app
build: $(CODECS)
ifeq ($(OS),Linux)
	# Blood 0.0.23's direct build rejects pkg/ui's .deplibs assembly.
	# Its IR bootstrap compiles the same native sources; LLD reads their library list.
	blood build --release --emit ir -o .build/linux
	ln -sf "$$(command -v ld.lld || command -v ld.lld-19)" .build/linux/ld
	PATH="$(CURDIR)/.build/linux:$$PATH" LIBRARY_PATH=/usr/local/lib sh .build/linux/bootstrap.sh
	cp .build/linux/blood0 photoslop
else
	blood build --release -o photoslop
endif

run: build
	./photoslop

.build/codecs/%.a: $(WEBP_PREFIX)/lib/%.a
	mkdir -p .build/codecs
	cp -L $< $@

check: $(CODECS)
	blood check
	blood test
	blood lint

app: build
	mkdir -p PhotoSlop.app/Contents/MacOS PhotoSlop.app/Contents/Resources
	cp $(WEBP_PREFIX)/COPYING PhotoSlop.app/Contents/Resources/libwebp-LICENSE.txt
	cp assets/PhotoSlop.icns PhotoSlop.app/Contents/Resources/
	cp assets/Info.plist PhotoSlop.app/Contents/
	cp photoslop PhotoSlop.app/Contents/MacOS/PhotoSlop.new
	mv -f PhotoSlop.app/Contents/MacOS/PhotoSlop.new PhotoSlop.app/Contents/MacOS/PhotoSlop
	codesign --force --sign - PhotoSlop.app
