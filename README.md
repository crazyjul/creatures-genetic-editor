# gene-editor

Browser-based viewer and editor for Creatures 3 / Docking Station genome files. The UI is written in
[Haxe](https://haxe.org) (compiled to JS) on top of Vue 3 and Element Plus, and built with Vue CLI / webpack.

**Try it online: <https://crazyjul.github.io/creatures-genetic-editor/>**

Open a genome (`.gen`) and, optionally, its genome notes (`.gno`), which give the genes their descriptions.

## Features

- **Gene list** with search, filters by kind and by life stage (an age timeline), grouping by organ, and keyboard
  navigation (arrows, Enter, `/`, Esc).
- **Gene cards** for every kind of gene: lobes, tracts, instincts, reactions, receptors, emitters, half lives,
  poses, pigments and so on, with visuals where they help (reaction equations, a half-life chart, a pose figure,
  highlighted SV rules). Chemicals and lobes are named.
- **Brain map**: the lobes and tracts drawn like the original Vat Kit.
- **Chemicals**: every chemical and the genes that use it.
- **Compare** the selected genes side by side, and **export** them as JSON.
- **Editing**: change the age, sex, mutability and flags of a gene, every one of its values (a form built from the
  gene's fields, and a raw bytes grid), then **save** the genome. Undo and redo (Ctrl+Z, Ctrl+Y), revert one gene
  or all of them; modified genes are marked in the list. Ctrl+S saves.
- **Pose and gait editor**: click a body part on the pose figure and pick its code (a digit, `?`, `!` or `X`); give each
  of a gait's eight slots a pose from a list, with a picture of the pose.
- **Creature skins**: poses and gaits can be drawn with the game's own art. The art is not part of this project (it
  is the game's): press "Show with the game's art" and pick your Creatures 3 folder (or its `Images` and `Body Data`
  folders). The body part files (`.c16` sprites and `.att` attachment tables) are read in the browser, on demand,
  and never uploaded. Choose the genus, sex, age, facing and expression; the variant of each part comes from the
  genome's appearance genes. The picture is lost when the page is reloaded.
- Light and dark themes, and a layout for phones.

## Prerequisites

- Node.js and npm
- [Haxe](https://haxe.org/download/) 4.2.5 or 4.3.7 (both build successfully) and `haxelib` on your `PATH`
- Haxe libraries (see `build.hxml`):

```
haxelib install jsprop
haxelib install haxe-loader
haxelib git creatures-genetics-toolbox https://github.com/crazyjul/creatures-genetics-toolbox
```

`haxevx3` turns Haxe classes into Vue 3 components. It is not on haxelib: clone it and point haxelib at the clone:

```
haxelib dev haxevx3 <path to haxevx3>
```

`creatures-genetics-toolbox` reads and writes the genomes: it provides `Genome`, `Gene`, `GenomeNotes`, etc. It is
not on haxelib. To work on it alongside the editor, clone it next to this repository and point haxelib at the clone:

```
haxelib dev creatures-genetics-toolbox ../creatures-genetics-toolbox
```

## Project setup
```
npm install
```

### Compiles and hot-reloads for development
```
npm run serve
```

The Haxe sources of this project reload by themselves, but changes to the toolbox do not: restart the server after
changing it.

### Compiles and minifies for production
```
npm run build
```

`haxe-loader` runs the Haxe compiler on `build.hxml` as part of the webpack build, so Haxe errors
show up as webpack errors. To check the Haxe code alone, run the same command as `build.hxml`
(for example `haxe build.hxml`).

## Publishing on GitHub Pages

`.github/workflows/pages.yml` builds the app and deploys `dist` on every push to `master`. Once, in the repository
settings, set **Pages > Source** to **GitHub Actions**. The workflow installs Haxe 4.3.7 and the Haxe libraries
(`haxevx3` and `creatures-genetics-toolbox` from their GitHub repositories, so push their changes first; the
address of the `haxevx3` repository is read from the `HAXEVX3_REPO` repository variable). The build
uses relative asset paths, so the site works under `https://<user>.github.io/<repository>/`.

## How it fits Vue 3

Each component is a Haxe class extending `haxevx3.Component`, with its template in an `.html` file. The genome, its
genes and the notes are marked raw (`Vue.markRaw`) so that Vue never wraps them in proxies: genes are compared by
identity, and a changed gene is replaced rather than watched.

## Layout

- `src/Main.hx` – entry point, mounts the root Vue component and registers the template filters
- `src/App.hx` – root component: files, selection, filters, editing (undo, save) and keyboard shortcuts
- `src/components/` – `FileSelect`, `GeneView`, `GeneHeader` (the card), `GeneEditor` (edit form and raw bytes),
  `BrainMap`, `CompareView`, and the helpers `GenomeContext` (names, edit hook) and `GeneExport`
- `src/components/genes/` – one panel per gene kind; each `.hx` class has a matching `.html` template

## How editing works

A gene reads and writes its bytes in the genome. When a card changes a value it calls `GenomeContext.edit`, and
the app makes the change, records the undo step if the bytes really changed, rebuilds the gene from the bytes and
puts it in the lists in place of the old one. A new gene object is what makes Vue refresh everything that shows it
(list, cards, brain map, compare, chemicals).

The genome is not reactive. What lists its genes depends on an edit counter, and anything that shows a gene
refreshes because the gene object is replaced, as above.

## Known issues

- The Creatures 4 genes (pattern, color, belly, eyes, special) are not decoded.
- The Vue CLI plugins are kept at `~5.0.8` to match `@vue/cli-service`.
- Webpack warns about the large vendor bundle (Vue with its compiler, and Element Plus); the build still succeeds.
