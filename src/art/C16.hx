package art;

import haxe.io.Bytes;

typedef Frame = {
    var url : String;
    var width : Int;
    var height : Int;
}

private typedef FrameHeader = {
    var width : Int;
    var height : Int;
    /** Where each line of the image starts. A raw (S16) image has one offset and its lines follow each other. */
    var lines : Array<Int>;
}

/**
 * A Creatures sprite file (.c16 compressed, .s16 raw). Frames are decoded when asked for, into a PNG
 * data URL that an SVG image can show. The header says how the pixels are stored: 565 or 555.
 */
class C16 {
    var bytes : Bytes;
    var is565 : Bool;
    var compressed : Bool;
    var headers : Array<FrameHeader> = [];
    var cache = new Map<Int, Frame>();

    public var count(default, null) : Int;

    public function new(bytes : Bytes) {
        this.bytes = bytes;

        var flags = bytes.getInt32(0);
        is565 = (flags & 1) != 0;
        compressed = (flags & 2) != 0;
        count = bytes.getUInt16(4);

        var position = 6;

        for(i in 0...count) {
            var offset = bytes.getInt32(position);
            var width = bytes.getUInt16(position + 4);
            var height = bytes.getUInt16(position + 6);
            position += 8;

            var lines = [offset];

            if(compressed) {
                for(line in 1...height) {
                    lines.push(bytes.getInt32(position));
                    position += 4;
                }
            }

            headers.push({ width : width, height : height, lines : lines });
        }
    }

    /** The frame as an image, or null when the file has no such frame. */
    public function frame(index : Int) : Frame {
        if(index < 0 || index >= count) {
            return null;
        }

        var cached = cache[index];

        if(cached == null) {
            cached = decode(headers[index]);
            cache[index] = cached;
        }

        return cached;
    }

    function decode(header : FrameHeader) : Frame {
        var width = header.width;
        var height = header.height;
        var canvas = js.Browser.document.createCanvasElement();
        canvas.width = width;
        canvas.height = height;

        var context = canvas.getContext2d();
        var image = context.createImageData(width, height);
        var pixels = image.data;

        for(y in 0...height) {
            if(compressed) {
                decodeLine(header.lines[y], y, width, pixels);
            } else {
                var position = header.lines[0] + y * width * 2;

                for(x in 0...width) {
                    setPixel(pixels, (y * width + x) * 4, bytes.getUInt16(position + x * 2));
                }
            }
        }

        context.putImageData(image, 0, 0);

        return { url : canvas.toDataURL("image/png"), width : width, height : height };
    }

    /** A line is a list of runs. Each starts with a tag: 0 ends the line, otherwise the tag is the run length times 2, plus 1 when pixels follow and 0 when the run is transparent. */
    function decodeLine(start : Int, y : Int, width : Int, pixels : js.lib.Uint8ClampedArray) : Void {
        var position = start;
        var x = 0;

        while(true) {
            var tag = bytes.getUInt16(position);
            position += 2;

            if(tag == 0) {
                break;
            }

            var run = tag >> 1;

            if((tag & 1) != 0) {
                for(i in 0...run) {
                    if(x < width) {
                        setPixel(pixels, (y * width + x) * 4, bytes.getUInt16(position));
                    }

                    position += 2;
                    x++;
                }
            } else {
                x += run;
            }
        }
    }

    function setPixel(pixels : js.lib.Uint8ClampedArray, at : Int, value : Int) : Void {
        var r, g, b;

        if(is565) {
            r = (value >> 11) & 31;
            g = (value >> 5) & 63;
            b = value & 31;
            g = (g << 2) | (g >> 4);
        } else {
            r = (value >> 10) & 31;
            g = (value >> 5) & 31;
            b = value & 31;
            g = (g << 3) | (g >> 2);
        }

        pixels[at] = (r << 3) | (r >> 2);
        pixels[at + 1] = g;
        pixels[at + 2] = (b << 3) | (b >> 2);
        pixels[at + 3] = 255;
    }
}
