# Export a file

Get a model's analytics (PDF report or Excel workbook) or its validation issues
(Excel) into a file on the user's computer. Files are generated in the
background, then downloaded with a plain link: one current file per model and
export, shared by everyone who can open the model.

| Export              | Formats   | Filters | Page and control                                                                                                                                                  |
| ------------------- | --------- | ------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `model-analytics`   | pdf, xlsx | none    | **Model Analytics** page: **Export** (top right) → **Generate** / **Regenerate**, then **Download PDF** / **Download Excel**                                       |
| `validation-issues` | xlsx      | yes     | **Validation Dashboard**, card **Validation Issues**: **Export to Excel**, next to **Add Filter** → **Generate with the current filters**, then **Download Excel** |

- **PDF report:** one section per page (Overview, Components, Ports, Interfaces,
  Behavior) with headline figures, bar charts and tables. A long table is cut in
  the PDF, with a note pointing to the Excel file.
- **Excel workbook (analytics):** the same content, one sheet per chart or table,
  tables in full. One generation makes both the PDF and the Excel file.
- **Excel (validation issues):** one row per open issue (severity, issue type,
  element, message, owning component or interface, field, expected and actual
  values, batch, source file), plus a **Filters** sheet listing the filters used.

## Where am I?

- `/designer/{modelId}/analytics`: the **Model Analytics** page. The **Export**
  button is at the top right.
- `/designer/{modelId}/validation`: the **Validation Dashboard** (cards
  **Validation Summary** and **Validation Issues**). **Export to Excel** is in the
  **Validation Issues** card. **Generate with the current filters** uses the
  filters set in the list.
- Any other `/designer/{modelId}/…` page: the model is `{modelId}`. Use the MCP
  route, or open the page first.

## MCP route (default)

1. **The model.** Take `modelId` from the URL, or call `list_accessible_models` if
   the user named the model in words.
2. **What can be exported.** If the user's wish doesn't clearly match one export,
   call `list_exports({ modelId })` and offer the choices with their formats.
3. **The current file.** `get_export_link({ modelId, export, format, filters? })`:
   - analytics: `export: "model-analytics"`, `format: "pdf"` for a report to read
     or print, `"xlsx"` for Excel.
   - validation issues: `export: "validation-issues"`, `format: "xlsx"`. Add
     `filters` only for what the user asked:
     `{ severity: ["error"|"warning"|"info"], elementType: ["PortPrototype"], component: ["<component or interface short name>"], batchId: [...], sourceFile: [...], search: "<text>" }`.

   The answer's `status`:
   - `ready`: hand over `downloadPath` (step 5). Say when it was generated
     (`generatedAt`, `generatedBy`). If `modelChangedSince` is true, say the model
     has changed since and offer a new one (step 4). For validation issues this
     also counts changed issues (for example after re-validation), not only
     changed elements.
   - `generating`: a file is being made. Tell the user, and call
     `get_export_link` again after about 30 seconds.
   - `not_generated`: there is no file for this request. For validation issues,
     `existingFileFilters` shows what the current file holds instead: offer it,
     or generate one with the user's filters (step 4).
4. **Generate.** `generate_export({ modelId, export, filters? })` makes every
   format of the export in one run and replaces the model's current file. It
   answers `generating` (also when someone else's generation is already going;
   then it joins it, and a joined validation-issues run keeps the filters it was
   started with: if `get_export_link` then answers `not_generated` for the
   user's filters, call `generate_export` again). It takes from a few seconds
   up to about 3 minutes on a large model: call `get_export_link` again after
   about 30 seconds.
   For validation issues, filter values must be exact, or the file would be
   empty. The answer's `matchingIssueCount` says how many issues the file will
   hold; when it is 0, nothing is generated and there is a `warning`: fix the
   values (from these sources) and call again:
   - element type: as `list_validation_issues` shows it (`elementType`);
   - component: the owning component's or interface's short name
     (`search_elements`);
   - batch: the id from `list_staging_batches`;
   - source file: no tool lists them. Ask the user for the path, or let them
     pick it under **Add Filter** on the page and generate there.
5. **Hand it over.** `downloadPath` is relative to the ModellAR host, like
   `pagePath`.
   - If you drive the user's browser: open `downloadPath` on the ModellAR host
     their tab is on. The download starts at once and shows in the browser's
     downloads.
   - Otherwise: give the full link (`https://<their ModellAR host>` +
     `downloadPath`) for them to click while signed in.
   - Also name the button that does the same (`pagePath` + `control`), for next time.

## Visual route

1. Open the page with skill `modellar-navigation`, or from the header: **Model** →
   **Analytics** (the **Model Analytics** page), or **Model** → **Validation**
   (the **Validation Dashboard**).
2. **Validation issues only:** set the filters first, if the user wants only some
   issues (**Add Filter**). Next to **Active filters:** a chip per filter shows how
   many values are set, e.g. **Severity: 1**, not the values themselves; **Clear
   all** removes them.
3. Click **Export** (analytics) or **Export to Excel** (validation issues). The
   menu's first line says when the current file was generated and by whom, or
   **Not generated yet.** For validation issues the next line shows the filters
   the file was made with and how many issues it holds. **The model has changed
   since** means the file is older than the latest change.
4. If there is no file, or it is out of date or has other filters, click
   **Generate** / **Regenerate** (validation issues: **Generate with the current
   filters**). The button shows **Generating…** and a toast says **Generating…**.
   The user may leave the page: the file is generated anyway. When it is ready
   and they are still on the page, a toast **The file is ready** offers the
   download.
5. Click **Download PDF** or **Download Excel** (each shows the file size). The
   browser downloads it like any other file, into its downloads folder (unless
   the browser is set to ask where).

## Report

Tell the user which file they got (export, format, the filters or "all open
issues"), when it was generated, where it went (the link you gave, or their
downloads folder), and the page button they can use next time.

## Traps

- **Generating replaces the model's file for everyone,** for example another
  user's filtered validation file. Generate only for what the user asked.
- **A model has one generation of an export at a time.** A second **Generate**
  while one runs joins it; the menu shows **Generating** and who started it.
  For validation issues the joined run keeps the first one's filters, not the
  second one's.
- **Large models take a while,** up to about 3 minutes. Don't wait inside a single
  tool call or script that times out: generate, then check again later.
- **"The last generation failed. Try again."** can be temporary (the server was
  busy). Generate once more before reporting it.
- **The file is as old as its "Last generated" date,** not current when it is
  downloaded. Check **The model has changed since**.
- **The file name says what it holds:** validation exports are named after the
  filters and the generation time (UTC), e.g. "Brake validation issues (errors,
  Kessy) 2026-10-08 1432.xlsx".
- **A link from the tool can't be opened by you.** It needs the user's signed-in
  browser. Don't retry it, and don't call it a failure.
- **Validation issues have no PDF.** If the user asks for one, offer Excel, or the
  analytics PDF report if they wanted an overview.
