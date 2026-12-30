package components.genes;

import haxevx3.NoneT;
import haxevx3.Component;

import creatures.gene.Gene;

class ExpressionPanel extends Component<NoneT, Props> {
    public function new() {
        super();
    }

    override public function Components() {
        return [ "gene-header" => new components.GeneHeader() ];
    }

    override public function Template() {
        return Webpack.require('./ExpressionPanel.html');
    }

}

private typedef Props = {
    var value: Gene;
    var notes : creatures.gene.notes.GenomeNotes;
};

