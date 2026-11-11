package components;

import haxevx.vuex.core.NoneT;
import haxevx.vuex.core.VComponent;

import art.CreatureArt;

typedef Choice = {
    var value : Int;
    var label : String;
}

/** Loads the game's creature art and chooses which creature to draw the poses with. */
class SkinControls extends VComponent<NoneT, NoneT> {
    public function new() {
        super();
    }

    override public function Components() {
        return [];
    }

    override public function Template() {
        return Webpack.require('./SkinControls.html');
    }

    var settings(get, never):art.CreatureArt.ArtStore;
    var hasArt(get, never):Bool;
    var genera(get, never):Array<Choice>;
    var sexes(get, never):Array<Choice>;
    var ages(get, never):Array<Choice>;
    var directions(get, never):Array<Choice>;
    var expressions(get, never):Array<Choice>;

    function get_settings() : art.CreatureArt.ArtStore {
        return CreatureArt.store;
    }

    function get_hasArt() : Bool {
        return CreatureArt.hasArt;
    }

    function get_genera() : Array<Choice> {
        return [{ value : 0, label : "Norn" }, { value : 1, label : "Grendel" }, { value : 2, label : "Ettin" }];
    }

    function get_sexes() : Array<Choice> {
        return [{ value : 0, label : "Male" }, { value : 1, label : "Female" }];
    }

    function get_ages() : Array<Choice> {
        return [for(i in 0...7) { value : i, label : ["Baby", "Child", "Adolescent", "Youth", "Adult", "Old", "Senile"][i] }];
    }

    function get_directions() : Array<Choice> {
        return [{ value : 0, label : "Right" }, { value : 1, label : "Left" }, { value : 2, label : "Front" }, { value : 3, label : "Back" }];
    }

    function get_expressions() : Array<Choice> {
        return [for(i in 0...6) { value : i, label : ["Normal", "Happy", "Sad", "Angry", "Scared", "Sleepy"][i] }];
    }

    function onFiles(event : js.html.Event) : Void {
        var input : js.html.InputElement = cast event.target;

        if(input.files != null && input.files.length > 0) {
            CreatureArt.load(input.files);
        }
    }

    function choose(name : String, text : String) : Void {
        var value = Std.parseInt(text);
        js.Syntax.code("{0}[{1}] = {2}", CreatureArt.store, name, value);
    }

    function setEyesClosed(closed : Bool) : Void {
        CreatureArt.store.eyesClosed = closed;
    }
}
