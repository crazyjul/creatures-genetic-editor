package components;

import haxevx3.NoneT;
import haxevx3.Component;

import art.CreatureArt;

/** A pose drawn with the game's own art. Shows nothing when no art is loaded. */
class SkinFigure extends Component<NoneT, Props> {
    public function new() {
        super();
    }

    override public function Components() {
        return [];
    }

    override public function Template() {
        return Webpack.require('./SkinFigure.html');
    }

    var skin(get, never):art.CreatureArt.Skin;

    function get_skin() : art.CreatureArt.Skin {
        return CreatureArt.compose(pose);
    }
}

private typedef Props = {
    var pose : String;
    /** Index in the pose string of a part to outline, -1 for none. */
    var selected : Int;
};
