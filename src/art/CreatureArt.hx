package art;

import haxe.io.Bytes;

import components.GenomeContext;

typedef ArtStore = {
    /** Counts every change, so that whatever reads the art refreshes when more of it has loaded. */
    var version : Int;
    /** How many body part files the visitor gave us. */
    var fileCount : Int;
    var loading : Int;
    var genus : Int;
    var sex : Int;
    var age : Int;
    var direction : Int;
    var expression : Int;
    var eyesClosed : Bool;
}

typedef SkinLayer = {
    var part : Int;
    var url : String;
    var x : Int;
    var y : Int;
    var width : Int;
    var height : Int;
}

typedef Skin = {
    var layers : Array<SkinLayer>;
    /** False while some of the files are still being read. */
    var ready : Bool;
}

/**
 * The game's creature art, which the visitor loads from their own copy of the game: nothing of it is part of
 * this application. Files are only read (and decoded) when a pose needs them.
 *
 * A body part is a sprite file PGAV.c16 and an attachment table PGAV.att, where P is the part ("a" head, "b" body,
 * "c"... the limbs), G is the genus plus 4 for a female, A the age and V the variant (a letter here). When a file
 * does not exist the game uses an earlier one, and so do we: a younger age, an earlier variant, the other sex.
 */
class CreatureArt {
    static var spriteFiles = new Map<String, js.html.File>();
    static var attachmentFiles = new Map<String, js.html.File>();
    static var sheets = new Map<String, C16>();
    static var attachments = new Map<String, Array<Array<Int>>>();
    static var requested = new Map<String, Bool>();
    static var _store : ArtStore;
    static var nameFilter = ~/^[a-n][0-9][0-9][a-z]\.(c16|att)$/i;

    /** The parts, in the order of the pose string (after its direction): head, body, left leg, right leg... */
    static inline var PartCount = 14;

    public static var store(get, never) : ArtStore;

    /** Created on first use: Vue is only a global once the app has started. */
    static function get_store() : ArtStore {
        if(_store == null) {
            _store = js.Syntax.code("Vue.observable({ version: 0, fileCount: 0, loading: 0, genus: 0, sex: 1, age: 4, direction: 0, expression: 0, eyesClosed: false })");
        }

        return _store;
    }

    public static var hasArt(get, never) : Bool;

    static function get_hasArt() : Bool {
        return store.fileCount > 0;
    }

    /** Keeps the body part files among the ones the visitor picked (a whole game folder is fine). */
    public static function load(list : js.html.FileList) : Void {
        var found = 0;

        for(i in 0...list.length) {
            var file = list.item(i);
            var name = file.name.toLowerCase();

            if(!nameFilter.match(name)) {
                continue;
            }

            if(StringTools.endsWith(name, ".att")) {
                attachmentFiles[name.substr(0, 4)] = file;
            } else {
                spriteFiles[name.substr(0, 4)] = file;
                found++;
            }
        }

        sheets = new Map<String, C16>();
        attachments = new Map<String, Array<Array<Int>>>();
        requested = new Map<String, Bool>();
        store.fileCount = found;
        store.version++;
    }

    // ---------- finding and reading files ----------

    /** The file name (without extension) to use for a part: the exact one, or what the game falls back to. */
    static function resolve(files : Map<String, js.html.File>, letter : String, genus : Int, sex : Int, age : Int, variant : Int) : String {
        for(s in [sex, 1 - sex]) {
            var v = variant;

            while(v >= 0) {
                var a = age;

                while(a >= 0) {
                    var name = letter + (genus + s * 4) + a + String.fromCharCode(97 + v);

                    if(files.exists(name)) {
                        return name;
                    }

                    a--;
                }

                v--;
            }
        }

        return null;
    }

    static function sheet(name : String) : C16 {
        var found = sheets[name];

        if(found == null && !requested.exists("s" + name)) {
            requested["s" + name] = true;
            readFile(spriteFiles[name], function(buffer) {
                sheets[name] = new C16(Bytes.ofData(buffer));
            });
        }

        return found;
    }

    static function attachment(name : String) : Array<Array<Int>> {
        var found = attachments[name];

        if(found == null && !requested.exists("a" + name)) {
            requested["a" + name] = true;
            readFile(attachmentFiles[name], function(buffer) {
                var text = Bytes.ofData(buffer).toString();
                var table = [];

                for(line in text.split("\n")) {
                    var numbers = [for(piece in StringTools.trim(line).split(" ")) if(piece != "") Std.parseInt(piece)];

                    if(numbers.length > 0) {
                        table.push(numbers);
                    }
                }

                attachments[name] = table;
            });
        }

        return found;
    }

    static function readFile(file : js.html.File, done : js.lib.ArrayBuffer -> Void) : Void {
        var token = _store;
        token.loading++;

        var promise : js.lib.Promise<js.lib.ArrayBuffer> = js.Syntax.code("{0}.arrayBuffer()", file);
        promise.then(function(buffer) {
            done(buffer);
            token.loading--;
            token.version++;
        }).catchError(function(_) {
            token.loading--;
            token.version++;
        });
    }

    // ---------- putting a pose together ----------

    /** The pose string's body parts, from the head, and where each one hangs: the part it hangs on and the attachment point of that part. */
    static var Parent = [
        // part index (1 = head), parent part, point of the parent
        [1, 2, 0], [3, 2, 1], [4, 3, 1], [5, 4, 1], [6, 2, 2], [7, 6, 1], [8, 7, 1],
        [9, 2, 3], [10, 9, 1], [11, 2, 4], [12, 11, 1], [13, 2, 5], [14, 13, 1]
    ];

    /** Which part of the creature a pose string index belongs to in the appearance genes: head, body, legs, arms, tail. */
    static function region(part : Int) : Int {
        return part == 1 ? 0 : (part == 2 ? 1 : (part <= 8 ? 2 : (part <= 12 ? 3 : 4)));
    }

    /** Back to front, so that the parts nearest the viewer are drawn last. */
    static function drawOrder(direction : Int) : Array<Int> {
        return switch(direction) {
            case 2: [13, 14, 6, 7, 8, 3, 4, 5, 2, 11, 12, 9, 10, 1]; // facing the viewer
            case 3: [6, 7, 8, 3, 4, 5, 11, 12, 9, 10, 2, 13, 14, 1]; // seen from behind
            default: [14, 13, 11, 12, 6, 7, 8, 2, 3, 4, 5, 9, 10, 1]; // from the side
        };
    }

    /**
     * Lays out the layers of a creature in the given pose (a pose string: a direction, then a character for each
     * part). The first character picks the direction the creature faces; when it is not a digit the one chosen
     * by the visitor is used. The body is at 0, 0.
     */
    public static function compose(pose : String) : Skin {
        var settings = store;
        var version = settings.version;
        var skin : Skin = { layers : [], ready : true };

        if(!hasArt || pose.length < PartCount + 1) {
            return skin;
        }

        var direction = ~/^[0-3]$/.match(pose.charAt(0)) ? Std.parseInt(pose.charAt(0)) : settings.direction;
        var placed = new Map<Int, SkinLayer>();
        var points = new Map<Int, Array<Int>>();

        for(parentRule in [[2, 0, 0]].concat(Parent)) {
            var part = parentRule[0];
            var code = pose.charAt(part);

            if(code == "X" || code == "!") {
                continue;
            }

            var number = Std.parseInt(code);
            number = number == null ? 0 : Std.int(Math.min(number, 3));

            var letter = String.fromCharCode(96 + part);
            var variant = GenomeContext.appearanceVariant(region(part), settings.genus);
            var spriteName = resolve(spriteFiles, letter, settings.genus, settings.sex, settings.age, variant);
            var attachmentName = resolve(attachmentFiles, letter, settings.genus, settings.sex, settings.age, variant);

            if(spriteName == null || attachmentName == null) {
                continue;
            }

            var file = sheet(spriteName);
            var table = attachment(attachmentName);

            if(file == null || table == null) {
                skin.ready = false;
                continue;
            }

            var frame = direction * 4 + number;

            if(part == 1) {
                frame += (settings.expression * 2 + (settings.eyesClosed ? 1 : 0)) * 16;
            }

            var image = file.frame(frame);
            var line = table[(direction * 4 + number) % table.length];

            if(image == null) {
                continue;
            }

            var x = 0;
            var y = 0;

            if(part != 2) {
                var parent = placed[parentRule[1]];
                var parentPoints = points[parentRule[1]];

                if(parent == null || parentPoints == null) {
                    continue;
                }

                var point = parentRule[2];
                x = parent.x + parentPoints[point * 2] - line[0];
                y = parent.y + parentPoints[point * 2 + 1] - line[1];
            }

            placed[part] = { part : part, url : image.url, x : x, y : y, width : image.width, height : image.height };

            // A limb's next part hangs on its second point; the body's points are all its own.
            points[part] = part == 2 ? line : [0, 0, line[2], line[3]];
        }

        for(part in drawOrder(direction)) {
            if(placed.exists(part)) {
                skin.layers.push(placed[part]);
            }
        }

        return skin;
    }
}
