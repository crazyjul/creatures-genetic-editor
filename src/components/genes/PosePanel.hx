package components.genes;

import haxevx.vuex.core.VComponent;

import creatures.gene.PoseGene;

typedef Data = {
    /** Index in the pose string of the body part being edited, -1 for none. */
    var selectedPart : Int;
}

typedef CodeChoice = {
    var code : String;
    var hint : String;
}

class PosePanel extends VComponent<Data, Props> {
    static var Codes : Array<CodeChoice> = [
        { code : "0", hint : "Pose 0" }, { code : "1", hint : "Pose 1" }, { code : "2", hint : "Pose 2" },
        { code : "3", hint : "Pose 3" }, { code : "4", hint : "Pose 4" }, { code : "5", hint : "Pose 5" },
        { code : "6", hint : "Pose 6" }, { code : "7", hint : "Pose 7" }, { code : "8", hint : "Pose 8" },
        { code : "9", hint : "Pose 9" },
        { code : "?", hint : "Leave this part unchanged" },
        { code : "!", hint : "No pose (same as X)" },
        { code : "X", hint : "No pose" }
    ];

    public function new() {
        super();
    }

    override public function Data() : Data {
        return { selectedPart : 2 };
    }

    override public function Components() {
        return [
            "gene-header" => new components.GeneHeader(),
            "pose-figure" => new components.PoseFigure(),
            "skin-figure" => new components.SkinFigure(),
            "skin-controls" => new components.SkinControls()
        ];
    }

    override public function Template() {
        return Webpack.require('./PosePanel.html');
    }

    var codes(get, never):Array<CodeChoice>;

    function get_codes() : Array<CodeChoice> {
        return Codes;
    }

    var hasArt(get, never):Bool;

    function get_hasArt() : Bool {
        return art.CreatureArt.hasArt;
    }

    var direction(get, never):String;

    /** The first character of the pose string: which way the creature faces. */
    function get_direction() : String {
        return value.parts[0].code;
    }

    var selectedName(get, never):String;

    function get_selectedName() : String {
        return PoseGene.partName(selectedPart);
    }

    var selectedCode(get, never):String;

    function get_selectedCode() : String {
        return selectedPart >= 0 ? value.parts[selectedPart].code : "";
    }

    function pickPart(index : Int) : Void {
        selectedPart = index;
    }

    function setCode(code : String) : Void {
        if(selectedPart < 0) {
            return;
        }

        var part = selectedPart;
        var pose = value;

        GenomeContext.edit(pose, function() {
            pose.setPart(part, code);
        }, pose.type + "." + pose.subtype + "." + pose.id + ":part" + part);
    }
}

private typedef Props = {
    var value: PoseGene;
    var notes : creatures.gene.notes.GenomeNotes;
};
