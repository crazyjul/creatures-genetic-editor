package components.genes;

import haxevx3.NoneT;
import haxevx3.Component;

import creatures.gene.BrainOrganGene;

class BrainOrganPanel extends Component<NoneT, Props> {
    public function new() {
        super();
    }

    override public function Components() {
        return [ "gene-header" => new components.GeneHeader() ];
    }

    override public function Template() {
        return Webpack.require('./BrainOrganPanel.html');
    }
}

private typedef Props = {
    var value: BrainOrganGene;
    var notes : creatures.gene.notes.GenomeNotes;
};
