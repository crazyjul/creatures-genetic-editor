import haxevx3.Vx;

class Main {
    public function new() {
        var app = Vx.createApp(new App());
        app.use(js.Syntax.code("require('element-plus').default"));

        // What every template can call, besides its own component's methods.
        var globals = app.config.globalProperties;

        globals.to_string = function(a) {
            return Std.string(a);
        };

        globals.num = function(a : Dynamic) {
            if(Std.isOfType(a, Float)) {
                return Std.string(Math.round(a * 1000) / 1000);
            }

            return Std.string(a);
        };

        // A chemical number as its name: 12 becomes "Protein (12)".
        globals.chem = function(a : Int) {
            return creatures.Chemicals.label(a);
        };

        app.mount("#app");
    }

    static function main() {
        new Main();
    }
}
