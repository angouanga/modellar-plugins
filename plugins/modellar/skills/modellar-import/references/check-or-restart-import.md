# Check an import, or start it again

See what an import did, explain the files that failed, and start an unfinished import
again.

## Where am I?

`/designer/{modelId}/arxml`, tab **Process Batches**:

- **Staged Batches**: this model's batches, finished imports included.
- **Unfinished Imports**: imports that are waiting, running, stopped, or had every
  file fail. The card is missing when there are none. An import that is not finished
  shows in every model of the user, so check its id.

## MCP route (default)

`get_arxml_import({ batchId })`. The `batchId` comes from `create_arxml_import`, or
for a finished import from `list_staging_batches`.

| `state`            | Meaning                                                                |
| ------------------ | ---------------------------------------------------------------------- |
| `not_started`      | Waiting for its files or for `start_arxml_import`                      |
| `running`          | Queued or running. Ask again in 20 seconds, later for many files       |
| `finished`         | The files that passed are staged                                       |
| `all_files_failed` | Nothing was staged. Can be started again, with other releases          |
| `stopped`          | The run ended early. Can be started again                              |
| `unknown`          | The run can't be read right now. Ask again later; don't start it again |

To start again: tell the user what will be different (usually the releases), wait for
the go, then `start_arxml_import` with the same `batchId`. The files are still there.

## Visual route

1. Open the tab **Process Batches**. Click the arrow at the left of the batch (**Files
   of batch …**): **Uploaded** and **Processed** count the files, then comes each
   imported file with its number of elements, and **Not imported (n)** with the reason
   per file.
2. To start an import again: under **Unfinished Imports**, click **Stage**. In the
   window **Stage batch**, set **AUTOSAR releases** and the level, and after the
   user's go click **Stage**. The toast **Import started** confirms it.

## Why a file failed

| `reason` (text on the page)                                                       | What to do                                                              |
| --------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| `SERIES_NOT_SELECTED` (Its release was not selected)                              | Accept its release (`detectedSeries`)                                   |
| `XSD_VALIDATION_FAILED` (Does not match its release's schema)                     | Show the first errors. The file must be fixed in the tool that wrote it |
| `INVALID_XML` (Not valid XML)                                                     | Often a template or a cut-off file, not ARXML                           |
| `XMLNS_ABSENT` (Not an AUTOSAR file), `XMLNS_AMBIGUOUS` (Unknown AUTOSAR release) | The file's first lines are wrong or of an unsupported release           |
| `DOWNLOAD_FAILED`, `CONVERSION_FAILED`, `EXTRACTION_FAILED`                       | A problem on ModellAR's side: try once more, then report the file       |

If some files were imported, the import is `finished` and can't be started again:
import only the failed files, as a new import.

## Report

How many files were imported and how many elements they gave, then each failed file
with its reason and what would fix it.

## Traps

- **Fewer elements than in the file is normal.** Some element kinds are not imported
  as elements yet: units, CompuMethods, data constraints, data type mapping sets and
  constants, among others. They are skipped without a message, and the file still
  counts as imported. Say so if the user compares the counts.
- **"Pending" elements are fine:** they are staged but not validated yet.
- **Batches Available for Import** are batches of other models. **Import** there moves
  a batch into this model; it uploads nothing.
- **Delete Batch** deletes the batch's elements for good. Never use it to retry an
  import.
