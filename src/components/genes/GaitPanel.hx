package components.genes;

import haxevx.vuex.core.NoneT;
import haxevx.vuex.core.VComponent;

import creatures.gene.GaitGene;

typedef PoseOption = {
    var number : Int;
    var label : String;
}

class GaitPanel extends VComponent<NoneT, Props> {
    public function new() {
        super();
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
        return Webpack.require('./GaitPanel.html');
    }

    var hasArt(get, never):Bool;

    function get_hasArt() : Bool {
        return art.CreatureArt.hasArt;
    }

    function poseString(number : Int) : String {
        return GenomeContext.poseString(number);
    }

    function noPick(index : Int) : Void {
    }

    /** The poses the genome defines, to pick from. A pose the gait already uses stays selectable even when undefined. */
    function options(current : Int) : Array<PoseOption> {
        var numbers = GenomeContext.poseNumbers();
        var result = [{ number : 0, label : "0 - unused" }];

        for(number in numbers) {
            if(number != 0) {
                result.push({ number : number, label : option(number) });
            }
        }

        if(current != 0 && numbers.indexOf(current) == -1) {
            result.push({ number : current, label : current + " - not defined" });
        }

        return result;
    }

    function option(number : Int) : String {
        var label = GenomeContext.poseLabel(number);

        return label != "" ? number + " - " + label : Std.string(number);
    }

    function setPose(slot : Int, text : String) : Void {
        var number = Std.parseInt(text);

        if(number == null) {
            return;
        }

        var gait = value;
        var name = "pose" + slot;
        var field = gait.fields().filter(function(f) return f.name == name)[0];

        GenomeContext.edit(gait, function() {
            gait.setFieldValue(field, number);
        }, gait.type + "." + gait.subtype + "." + gait.id + ":" + name);
    }
}

private typedef Props = {
    var value: GaitGene;
    var notes : creatures.gene.notes.GenomeNotes;
};
