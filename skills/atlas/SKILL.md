---
name: atlas
description: Build an interactive map of a repository and see which parts changed in recent commits.
disable-model-invocation: true
---

# Atlas

Turn a repo into a map of people, software containers, and outside services. Double-click a container to open it in place. Label arrows with how the parts communicate.

1. **Survey.** Use the repo path in the arguments, or find the Git root from the current directory. Read its project instructions. Sample manifests, entry points, and integrations until you can name the main containers and how they connect. Use filenames, not secret values, when looking for configuration. Atlas infers imports for JS/TS, Python, Java/Kotlin, and Salesforce Apex/LWC. For other languages, use `extensions` to include files and add verified links yourself.
2. **Model.** Read [the Shelf example](examples/shelf.json) for the schema. Create a private directory with `mktemp -d` and write `model.json` there with `repo` set to the absolute repo path. Group files by responsibility, not by folder. Use short names and summaries of at most 10 words. Add labelled `links` for relationships verified in code or config that imports cannot show. Set `exclude` for generated code, sensitive files or directories, and symlinks the scanner could follow. Keep the model and report outside the checkout.
3. **Build.** Run `node <skill-dir>/build.mjs <output-dir>/model.json --summary --no-source --no-diffs`. It writes `atlas.html` next to the model and includes the last 100 first-parent commits by default. Use `--no-history` if requested or if the repo has an existing Atlas turn log (`git -C <repo> rev-parse --path-format=absolute --git-path atlas/turns.jsonl`), since that log can contain private prompts. Check the reported connections and account for unplaced files. Adjust the model and rebuild if needed.
4. **Deliver.** Link to `/api/download?path=<URL-encoded absolute path to atlas.html>` in pi-terms. Tell the user to open the downloaded file in a browser. The page loads its layout library from a CDN, so it needs an internet connection. In one sentence, name the main containers and disclose any material gaps. Keep the report private: it can still contain file names, inferred schema, and commit subjects.

Uses the builder and viewer from [Atlas](https://github.com/papapitufo/atlas/tree/aec0ef11b72780a37164570037d93f81daea9a75). This Pi skill does not install Claude hooks or publish artifacts.
