package components.genes;

import haxevx3.NoneT;
import haxevx3.Component;

import creatures.gene.PigmentbleedGene;

class PigmentBleedPanel extends Component<NoneT, Props> {
    public function new() {
        super();
    }

    override public function Components() {
        return [ "gene-header" => new components.GeneHeader() ];
    }

    override public function Template() {
        return Webpack.require('./PigmentBleedPanel.html');
    }
}

private typedef Props = {
    var value: PigmentbleedGene;
    var notes : creatures.gene.notes.GenomeNotes;
};
