package components;

import haxevx3.NoneT;
import haxevx3.Component;

class FileSelect extends Component<Data, Props> {
    public function new() {
        super();
        Webpack.require("./FileSelect.css");
    }

    override public function Components() {
        return [];
    }

    override function Emits() {
        return ["update:value"];
    }

    override public function Data() : Data {
        return { dragging : false };
    }

    override public function Template() {
        return Webpack.require('./FileSelect.html');
    }

    function handleFileChange(e) {
        // Whenever the file changes, send it as the new value (for v-model:value).
        var file = e.target.files[0];

        if(file != null) {
            emit("update:value", file);
        }

        // Allow picking the same file again
        e.target.value = "";
    }

    function handleDrop(e) {
        dragging = false;
        var file = e.dataTransfer.files[0];

        if(file != null) {
            emit("update:value", file);
        }
    }
}

typedef Props = {
    var value: js.html.File;
    var label: String;
    var hint: String;
    var compact: Bool;
};

typedef Data = {
    var dragging: Bool;
}

