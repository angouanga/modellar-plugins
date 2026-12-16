# Import ARXML files

Upload ARXML files and import them into one model, as one new staging batch.

## Where am I?

- `/designer/{modelId}/arxml`: the page **AUTOSAR XML File Management**, with the tabs
  **Import ARXML**, **Export ARXML**, **Process Batches** and **Baselines**. You are
  there.
- Any other `/designer/{modelId}/…` page: the model is `{modelId}`.
- A project page (`/projects/…`) has no import button: open the model first.

## Which releases?

Every import needs the list of **AUTOSAR releases** (schema series) to accept. A file
of another release is not imported, so the list must cover all the files. A file says
its release at its top, in `xsi:schemaLocation`:

| The file names                                          | Series                    |
| ------------------------------------------------------- | ------------------------- |
| `AUTOSAR_4-0-x.xsd`, or no numbered XSD (`schema/r4.0`) | `00041`                   |
| `AUTOSAR_4-1-x.xsd`                                     | `00042`                   |
| `AUTOSAR_4-2-x.xsd`                                     | `00043`                   |
| `AUTOSAR_4-3-x.xsd`                                     | `00044`                   |
| `AUTOSAR_00044.xsd` and higher                          | that number, e.g. `00046` |
| the namespace `http://autosar.org/schema/r3.2`          | `00040`                   |

`AUTOSAR_00042.xsd` and `AUTOSAR_00043.xsd` (Adaptive) can't be imported. The
validation level is `PLAIN` (**Standard** on the page) unless the user asks for
another.

## MCP route (with a shell on the user's machine)

1. **The model.** Take `modelId` from the URL, or call `list_accessible_models`.
2. **The files.** In the folder the user named, count the `.arxml` files and find the
   releases they declare. The connector's own instructions have the commands.
3. **Summary and go.** "Import 12 files from `…/arxml` into **MyModel**, releases
   00043 and 00046?" Wait for the go.
4. `create_arxml_import({ modelId })` returns `batchId` and `uploadCommand`.
5. **Upload.** Run `uploadCommand` as it is, with bash (on Windows: Git Bash), in that
   folder. It uploads every `.arxml` file below the folder, so for a few files only,
   copy them to an empty folder first. With many files, run it in the background.
6. **Check.** `get_arxml_import({ batchId })`: `fileCount` must equal your count.
   Lower: run the same command again, then tell the user which files say `FAILED`.
7. `start_arxml_import({ modelId, batchId, xsdSeries: ["00043", "00046"] })`.
8. `get_arxml_import({ batchId })` every 20 seconds or slower until it is
   `finished`, `all_files_failed` or `stopped`. Then task
   `check-or-restart-import.md`.

For a script without Claude, the page **API reference** (sidebar) has the same steps
as `curl` calls.

## Visual route

1. **Open the page.** In the model: **Model** menu → **ARXML Management**, or
   **Go to…** (Ctrl+K) → "ARXML Management". The address can also fill in the
   settings: `/designer/{modelId}/arxml?xsdSeries=00043,00046&xsdStrictness=PLAIN`,
   with the model's `id`.
2. **The folder.** The left card, **File System Browser**, may already show the folder
   used last time. If it shows **No Folder Selected** or another folder, ask the user
   to click **Browse Folder** and pick it: that opens a window of their computer,
   which you can't operate. (Firefox and Safari have a drop area for `.arxml` files
   instead.)
3. **Pick the files** in the left card:
   - all of them: **Select All ARXML Files**;
   - some: click a folder to open it, click a file to select it, Ctrl+click for more.
     Ctrl+click on a folder selects all its ARXML files. **Filter ARXML files...**
     narrows the list.
4. Click **Add(n)** between the two cards (or drag a file to the right card; a
   selected file brings the whole selection). The files move to the right card,
   **ARXML Files to Import**. Remove one with its **Remove <file name>** button.
5. **The releases.** Read the lines under the settings in the right card. "1 file:
   00046 · …, **not selected**" means that file would not be imported: click
   **Add 00046** next to it, if the user agrees. "no known AUTOSAR release, will not
   be imported" can't be fixed there. No such line: every file is accepted.
6. **Summary and go**, as in the MCP route.
7. Click **Import All (n)**. If the window **Some files will not be imported** opens, a
   release is still missing: **Add 00046 and import** accepts it, **Import anyway**
   goes on without those files, **Cancel** goes back. Follow what the user agreed
   to, or ask. Then the button shows **Uploading x/n**: stay on the page until the
   dialog opens.
   - **Import started**: the dialog shows the files as they are processed. It can be
     closed; the import goes on.
   - **Import failed**: the dialog says why.
8. Read the result: task `check-or-restart-import.md`.

## No shell and no browser

The user imports; you read the result.

1. Give the user the address of step 1 on their ModellAR host, with the releases
   filled in if you know them (leave out `xsdSeries` otherwise), and the steps
   **Browse Folder** → select → **Add** → **Import All**. Ask them to say when the
   import has started.
2. When they say so, `list_staging_batches({ modelId })`: their import is the newest
   batch, at the top. If it isn't clear which one (it was not created in the last
   minutes, or there are several), ask the user for the batch's first 8 characters,
   as the page shows them.
3. `get_arxml_import({ batchId })`. Still `running`: tell the user, and read it
   again when they ask. Otherwise task `check-or-restart-import.md`.

## Report

The model, how many files were imported, how many elements, the batch (its first 8
characters, as the page shows it), each file that failed with its reason, and any
release you added to the list. The elements are staged: the user reviews, validates
and promotes them.

## Traps

- **The releases chosen on the page are not saved.** Adding one changes only this
  import; the next visit starts with the model's own release again.
- **After the start, an import takes no more files.** A forgotten file needs a new
  import.
- **Importing a file again makes a second copy** of its elements, in a new batch.
  Ask first if the model already has them.
- **A file attached to the chat is in Claude's cloud workspace,** which usually can't
  reach ModellAR. The user's own copy of the file is what gets imported: use the page.
- **An import created but never uploaded** stays as an empty batch under **Unfinished
  Imports**. Tell the user; they can delete it there.
- **Uploads count toward the user's upload limit** (30 days), imported or not. One
  file can be at most 200 MB.
- **The upload token lasts one hour.** If it expired before all files were uploaded,
  create a new import.
