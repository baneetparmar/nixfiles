# Publish the guide

## Local preview

Run from the checkout root. The preview listens on the local machine only.

```sh
nix run .#docs
```

Open [127.0.0.1:8000](http://127.0.0.1:8000). To choose another port, run `nix run .#docs -- 8080`. Stop with Ctrl + C and rerun after changes. Stage new files before building from a Git checkout.

## Build and inspect

```sh
nix build .#docs
python3 -m http.server 8000 --bind 127.0.0.1 --directory result
```

Only serve the generated files in `result/`. The root of the repository includes private configuration. A static server can host the result under a subpath. The prebuilt site ZIP works with the same Python command by replacing `result` with its extracted folder.

To inspect the public metadata independently, use the following command.

```sh
nix build .#options-json --out-link result-options
python3 -m json.tool result-options
```

## GitHub Pages from dev

1. Review the guide, option descriptions, examples and source links for public visibility.
2. Set **Settings → Pages → Build and deployment → Source** to **GitHub Actions**. Allow `dev` in the `github-pages` deployment environment.
3. Under **Settings → Secrets and variables → Actions → Variables**, set the repository variable `PUBLISH_DOCS` to `true`. This enables automatic deployment after successful builds on pushes to `dev`. Leave the variable unset to build and test only.
4. Push a change to the documentation or configuration. Open the deployment URL in the Actions run. The usual project URL is `https://baneetparmar.github.io/nixfiles/`.

Pull requests only validate. The workflow uploads the built site, and the separate deploy job receives Pages write access. Remove the variable to pause future automatic deployments. Existing pages stay online.

## Edit content

Change descriptions and [reviewed examples](modules.md#what-gets-documented) in their Nix option declarations. Edit tutorials in `docs/src/` and navigation in `docs/mkdocs.yml`. The option list is generated at build time. No generated files need to be committed.

## Write documentation in Nix

At the very top of a host, profile or module, start each public line with `#| `. Keep the lines together. The first unmarked line ends the note. For example, a module can start with this header.

```nix
#| This service runs only on the desktop.
#| Change the timeout here before rebuilding the host.
```

The generator reads Nix files under `home`, `hosts`, `modules`, `packages` and `overlays`, plus the root flake and shell. Notes appear on the [source notes page](notes.md) and on the corresponding option cards. Ordinary comments stay out of the guide. Source links point to the public `dev` branch once pushed.

For exported helpers in `lib/`, put a documentation block immediately above the binding. The [helper reference](helpers.md) uses the exported name and the source position. It supports Markdown paragraphs and fenced Nix examples.

```nix
/** Build a label for a local tool. */
label = name: "Tool ${name}";
```

Use a description to explain a setting, a header comment to explain design choices, and a tutorial for a sequence of steps. Review public comments before enabling Pages. Keep secrets outside the checkout.

```sh
nix build .#source-json --out-link result-source
python3 -m json.tool result-source
nix build .#docs
```

The [architecture page](architecture.md) regenerates from host selections and the `enables` lists in feature declarations. Links point to the correct system and platform. A missing switch or a cycle in a host's selections stops the build.
