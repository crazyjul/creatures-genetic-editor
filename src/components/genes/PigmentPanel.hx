package components.genes;

import haxevx3.NoneT;
import haxevx3.Component;

import creatures.gene.PigmentGene;

class PigmentPanel extends Component<NoneT, Props> {
    public function new() {
        super();
    }

    override public function Components() {
        return [ "gene-header" => new components.GeneHeader() ];
    }

    override public function Template() {
        return Webpack.require('./PigmentPanel.html');
    }
}

private typedef Props = {
    var value: PigmentGene;
    var notes : creatures.gene.notes.GenomeNotes;
};
