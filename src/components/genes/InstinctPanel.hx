package components.genes;

import haxevx3.NoneT;
import haxevx3.Component;

import creatures.gene.InstinctGene;

class InstinctPanel extends Component<NoneT, Props> {
    public function new() {
        super();
    }

    override public function Components() {
        return [ "gene-header" => new components.GeneHeader() ];
    }

    override public function Template() {
        return Webpack.require('./InstinctPanel.html');
    }

    function lobeLabel(tissue : Int) : String {
        return GenomeContext.lobeLabel(tissue);
    }
}

private typedef Props = {
    var value: InstinctGene;
    var notes : creatures.gene.notes.GenomeNotes;
};
