package components.genes;

import haxevx3.NoneT;
import haxevx3.Component;

import creatures.gene.NeuroEmitterGene;

class NeuroEmitterPanel extends Component<NoneT, Props> {
    public function new() {
        super();
    }

    override public function Components() {
        return [ "gene-header" => new components.GeneHeader() ];
    }

    override public function Template() {
        return Webpack.require('./NeuroEmitterPanel.html');
    }

    function lobeLabel(tissue : Int) : String {
        return GenomeContext.lobeLabel(tissue);
    }
}

private typedef Props = {
    var value: NeuroEmitterGene;
    var notes : creatures.gene.notes.GenomeNotes;
};
