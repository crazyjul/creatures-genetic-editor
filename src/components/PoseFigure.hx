package components;

import haxevx.vuex.core.NoneT;
import haxevx.vuex.core.VComponent;

import creatures.gene.PoseGene;

typedef FigurePart = {
    var index : Int;
    var name : String;
    var x : Float;
    var y : Float;
    var width : Float;
    var height : Float;
    var code : String;
    /** "set" for a digit, "keep" for '?' and "none" for 'X' and '!'. */
    var state : String;
    var selected : Bool;
}

/**
 * Draws a pose string as a figure: one box per body part, showing its code. When `interactive` is set,
 * a part can be clicked and `pick` is called with its index in the pose string.
 */
class PoseFigure extends VComponent<NoneT, Props> {
    /** Where each body part sits on the figure, by index in the pose string: x, y, width, height. */
    static var Layout : Map<Int, Array<Float>> = [
        1 => [62, 8, 36, 34],
        2 => [60, 46, 40, 62],
        9 => [40, 48, 16, 30],
        10 => [40, 80, 16, 28],
        11 => [104, 48, 16, 30],
        12 => [104, 80, 16, 28],
        3 => [60, 112, 18, 32],
        4 => [60, 146, 18, 30],
        5 => [52, 178, 28, 11],
        6 => [82, 112, 18, 32],
        7 => [82, 146, 18, 30],
        8 => [80, 178, 28, 11],
        13 => [102, 104, 26, 10],
        14 => [130, 104, 26, 10]
    ];

    public function new() {
        super();
    }

    override public function Components() {
        return [];
    }

    override public function Template() {
        return Webpack.require('./PoseFigure.html');
    }

    var figure(get, never):Array<FigurePart>;

    function get_figure() : Array<FigurePart> {
        var result = [];

        for(i in 0...Std.int(Math.min(code.length, 16))) {
            var box = Layout[i];

            if(box == null) {
                continue;
            }

            var c = code.charAt(i);

            result.push({
                index : i,
                name : PoseGene.partName(i),
                x : box[0], y : box[1], width : box[2], height : box[3],
                code : c,
                state : c == "?" ? "keep" : (c == "X" || c == "!" ? "none" : "set"),
                selected : i == selected
            });
        }

        return result;
    }

    function click(part : FigurePart) : Void {
        if(interactive && pick != null) {
            pick(part.index);
        }
    }
}

private typedef Props = {
    var code : String;
    var selected : Int;
    var interactive : Bool;
    var pick : Int -> Void;
};
