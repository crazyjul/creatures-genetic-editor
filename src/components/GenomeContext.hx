package components;

import creatures.Genome;
import creatures.gene.AppearanceGene;
import creatures.gene.Gene;
import creatures.gene.LobeGene;
import creatures.gene.PoseGene;
import creatures.gene.notes.GenomeNotes;

/**
 * Names of things that genes refer to by number (lobes by tissue id, poses by pose number).
 * A gene cannot see the rest of the genome, so the app rebuilds this whenever a genome or its notes load.
 */
class GenomeContext {
    static var lobes = new Map<Int, String>();
    static var poses = new Map<Int, String>();
    static var poseStrings = new Map<Int, String>();
    static var variants = new Map<String, Int>();
    static var current : Genome;
    /** Counts the updates. It is reactive, so a template that reads poses refreshes when a pose is edited. */
    static var _state : { var version : Int; };

    /** Created on first use: Vue is only a global once the app has started. */
    static var state(get, never) : { var version : Int; };

    static function get_state() : { var version : Int; } {
        if(_state == null) {
            _state = js.Syntax.code("Vue.observable({ version: 0 })");
        }

        return _state;
    }

    /**
     * Set by the app. A panel that wants to change a gene calls edit() with the change instead of making it
     * itself, so that the app can record an undo step, rebuild the gene and refresh what shows it.
     * The key groups quick successive edits of one value (dragging a number) into a single undo step.
     */
    public static var onEdit : Gene -> (Void -> Void) -> String -> Void;
    public static var onRevert : Gene -> Void;

    public static function edit(gene : Gene, change : Void -> Void, ?key : String) : Void {
        if(onEdit != null) {
            onEdit(gene, change, key);
        }
    }

    public static function revert(gene : Gene) : Void {
        if(onRevert != null) {
            onRevert(gene);
        }
    }

    /** Whether the gene differs from the loaded genome. */
    public static function isModified(gene : Gene) : Bool {
        if(current == null) {
            return false;
        }

        var index = current.genes.indexOf(gene);

        return index != -1 && current.isModified(index);
    }

    public static function update(genome : Genome, notes : GenomeNotes) : Void {
        current = genome;
        lobes = new Map<Int, String>();
        poses = new Map<Int, String>();
        poseStrings = new Map<Int, String>();
        variants = new Map<String, Int>();
        state.version++;

        if(genome == null) {
            return;
        }

        for(gene in genome.genes) {
            var description = notes != null ? notes.getDescription(gene.type, gene.subtype, gene.id) : "";

            if(Std.isOfType(gene, LobeGene)) {
                var lobe : LobeGene = cast gene;

                // 255 means the lobe has no tissue, so nothing can refer to it.
                if(lobe.tissueId != 255 && !lobes.exists(lobe.tissueId)) {
                    lobes[lobe.tissueId] = description != "" ? lobe.token + " - " + description : lobe.token;
                }
            } else if(Std.isOfType(gene, AppearanceGene)) {
                var appearance : AppearanceGene = cast gene;
                var key = appearance.bodyRegion + ":" + appearance.genusVariant;

                if(!variants.exists(key)) {
                    variants[key] = appearance.bodyVariant;
                }

                // The first gene of the region also answers for the genera that have no gene of their own.
                if(!variants.exists(Std.string(appearance.bodyRegion))) {
                    variants[Std.string(appearance.bodyRegion)] = appearance.bodyVariant;
                }
            } else if(Std.isOfType(gene, PoseGene)) {
                var pose : PoseGene = cast gene;

                if(!poses.exists(pose.poseNumber)) {
                    poses[pose.poseNumber] = cleanPoseDescription(description);
                    poseStrings[pose.poseNumber] = pose.poseString;
                }
            }
        }
    }

    /** "013 appr1 (child) - Pose" becomes "appr1 (child)". */
    static function cleanPoseDescription(description : String) : String {
        var result = ~/^\d+\s+/.replace(description, "");
        result = ~/\s*-\s*Pose\s*$/.replace(result, "");

        return StringTools.trim(result);
    }

    public static function lobeLabel(tissue : Int) : String {
        var label = lobes[tissue];

        return label != null ? label : "lobe tissue " + tissue;
    }

    /** The name of a pose, or an empty string when unknown. */
    public static function poseLabel(number : Int) : String {
        var version = state.version;
        var label = poses[number];

        return label != null ? label : "";
    }

    /** The pose string of a pose, or an empty string when no gene defines it. */
    public static function poseString(number : Int) : String {
        var version = state.version;
        var text = poseStrings[number];

        return text != null ? text : "";
    }

    /** The numbers of the poses the genome defines, in order. */
    public static function poseNumbers() : Array<Int> {
        var version = state.version;
        var numbers = [for(number in poses.keys()) number];
        numbers.sort(function(a, b) return a - b);

        return numbers;
    }

    /**
     * The variant (0 is "a") of a region of the body (0 head, 1 body, 2 legs, 3 arms, 4 tail) that the genome gives
     * to a genus, or the first one it gives to the region, or 0.
     */
    public static function appearanceVariant(region : Int, genus : Int) : Int {
        var version = state.version;
        var variant = variants[region + ":" + genus];

        if(variant == null) {
            variant = variants[Std.string(region)];
        }

        return variant != null ? variant : 0;
    }
}
