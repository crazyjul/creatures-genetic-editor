package components.genes;

import haxevx3.NoneT;
import haxevx3.Component;

import creatures.gene.TractGene;

class TractPanel extends Component<NoneT, Props> {
    public function new() {
        super();
    }

    override public function Components() {
        return [ "gene-header" => new components.GeneHeader() ];
    }

    override public function Template() {
        return Webpack.require('./TractPanel.html');
    }
}

private typedef Props = {
    var value: TractGene;
    var notes : creatures.gene.notes.GenomeNotes;
};
