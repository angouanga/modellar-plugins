# Create several elements at once

Create two or more related elements in **one** `stage_elements` call: a component
with its behavior, runnables and events; an interface with its data elements or
operations; a mode group with its modes; ports with their ComSpecs. The call is all
or nothing: every element is staged, or none is.

Use this whenever a request needs more than one new element in the same batch.
For one element, use `create-element.md` (or the task of the element's own skill).
The UI has no bulk form: this task is MCP only.

## 1. Where am I?

URL: `https://<host>/designer/{modelId}/...`. Take `{modelId}` from it for every MCP
call. No `/designer/` in the URL: call `list_accessible_models`. Exactly one model:
use it and say which. Several: ask which one.

## 2. Gather and check

Do steps 2.1 to 2.6 of `create-element.md` **for the whole set at once**, not
element by element:

1. **The values** of every element. Ask once for everything missing.
2. **The parents that already exist** (search them as `create-element.md` says).
   Keep each one's `id`, `qualifiedName`, `batchId` and `elementData.sourceFile`.
   A parent that is part of this request is not searched: it gets a ref (step 3).
3. **Referenced elements** (data types, interfaces, …): look each one up, or put it
   in the set if the user asked for it to be created too.
4. **No duplicates**: search each new element's short name, as in step 2.4.
5. **The batch.** One call writes into one batch:
   - children of existing parents: the parents' `batchId`. Parents in **different
     batches**: one call per batch;
   - a new top-level element (and everything under it): a batch the user chooses
     from `list_staging_batches`, as in step 2.5.
6. **Source file**: from the parent, or from the top-level element of the set.

## 3. MCP route

1. **Shape.** `describe_element_type` once for each type in the set (once per
   conversation).
2. **Build the items**, one per element:
   - `ref`: a short name of your own, unique in the call, e.g. `beh`, `run-10ms`;
   - `elementType`, `absoluteQualifiedName` (the catalog's **Qname**), `elementData`
     (without `elementType`), as for `stage_element`;
   - a **parent in the same call** has no id yet: put `"$ref:<its ref>"` in the
     child's `*Id` field (for example `behaviorId: "$ref:beh"`), and its qualified
     name in the `*Qname` / `*Ref` field as usual. A parent that already exists keeps
     its real `id`;
   - `idempotencyKey` on **every** item (or on none), e.g. `"<type>-<short name>-1"`.

   The order of the items doesn't matter. At most 200 per call: for more, split by
   subtree, parents in the first call.
3. **Confirm.** One summary for the whole set: each element's type and qualified
   name, its parent, the batch. Wait for go.
4. **Stage.** `stage_elements({ modelId, batchId, items })`.
5. **Validation issues** (`"Validation failed - nothing was staged."`): each issue's
   path starts with the item's ref (`run-10ms: symbol`). Fix them **all**, then send
   the whole call again with the same keys.
6. **Next.** Offer to open what was created (skill `modellar-navigation`), or to
   show it on a diagram.

## 4. Report

A short table: ref, type, qualified name, new id (`stagedElementId`). Say the batch.
If some came back `alreadyStaged: true`, say they existed from the earlier try.

## Traps

- **One batch per call.** A child of a parent in another batch goes in a separate
  call to that batch; never pick another batch to make it fit.
- **Nothing was staged** after a validation error: don't search for half a tree.
- **A timeout or a dropped connection**: retry the **same** call with the **same**
  keys. Elements already staged come back with `alreadyStaged: true`; nothing is
  staged twice. Without keys, search for the elements before trying again.
- **"Write limit"**: the hourly limit counts elements, not calls, and nothing was
  staged. The message says how many are left and how many the call needed: tell
  the user both. Send a smaller call that fits only if they ask for it.
- Signal groups, PDUs and signals have their own tools (skill
  `modellar-communication`): `stage_elements` refuses a signal group.
