# Edit several elements at once

Change two or more existing elements in **one** `update_elements` call: point
several ports at a new interface, change the period of several RTE events,
rename a set of runnables, and so on. The call is all or nothing: every element
is updated, or none is.

Use this whenever a request changes more than one element. For one element, use
`edit-element.md` (or the edit task of the element's own skill: `edit-port.md`,
`edit-connector.md`). The UI has no bulk form: this task is MCP only.

## 1. Where am I?

URL: `https://<host>/designer/{modelId}/...`. Take `{modelId}` from it for every MCP
call. No `/designer/` in the URL: call `list_accessible_models`. Exactly one model:
use it and say which. Several: ask which one.

## 2. Look up

1. **Each element**, as in section 2 of `edit-element.md` (or of the element's own
   edit task): `search_elements` with `includeElementData: true` and the whole
   name. Keep each one's `id`, `qualifiedName`, `updatedAt`, `updateElementType`
   and `elementData`. Several matches for a name: ask which, showing each
   `qualifiedName`.
2. **New references** (an interface, a data type …): look each one up once, and
   keep its `id` and `qualifiedName`.
3. **New names**: check that no sibling has the name yet.

The elements may be in different batches and of different types: one call takes
them all.

## 3. MCP route

1. **Confirm.** One summary for the whole set: each element's `qualifiedName` and
   each field old → new. Say which elements get a new name. Wait for go.
2. **Build the items**, one per element:
   - `stagedElementId`: the `id`;
   - `elementType`: the `updateElementType` (a connector is stored as
     `SwConnector` but updated as `AssemblySwConnector` or
     `DelegationSwConnector`);
   - `elementData`: the **complete** field set, built exactly as in
     `edit-element.md`, step 3.2, with only the asked fields changed;
   - `expectedUpdatedAt`: the `updatedAt` from section 2;
   - `idempotencyKey` on **every** item (or on none): **new** keys for every new
     edit, e.g. `"<id>-<field>-<new value>"`.

   At most 200 items per call.
3. **Update.** `update_elements({ modelId, items })`.
4. **Validation issues** (`"Validation failed - nothing was updated."`): each
   issue's path starts with the element's id (`<id>: period`). Fix them **all**,
   then send the whole call again.
5. **"This element changed after you read it"** on an item: read that element
   again, re-apply only the user's change, and send the call again with its new
   `updatedAt`.

## Renaming

A changed `shortName` in an item **renames** the element: its path, its
children's paths and every element that refers to it follow, as with
`rename_staged_element`. Each result gives the element's `qualifiedName` after the
call.

- There is **no impact preview** in a bulk call. Rename this way only names the
  user asked for. To show the user first what a rename reaches (by file), use
  `rename_staged_element` without `confirm`, one element at a time.
- **A rename and the elements that refer to it can share a call.** An item that
  refers to an element the call renames (an RTE event naming a renamed runnable)
  may send the old path, as you read it, or the new one: either way it ends on the
  new path. So may a **child** of a renamed element.
- Two renamed elements whose data each name the other by the **old** path can't
  go in one call (it is refused, nothing updated): send one rename, then the other.
- **Connectors don't follow a port rename** (they link to ports by path only).
  After renaming a port, update its connectors' port refs too: in the same call,
  with the port's **new** path.
- **Don't rename a PDU** this way: a PDU's system, frame and ECU ports find it by
  its old name (skill `modellar-communication`, `create-pdu-and-signals.md`).

## 4. Report

A short table: element, `qualifiedName` (the new one after a rename), each field
old → new. If some came back `alreadyApplied: true`, see Traps.

## Traps

- **Nothing was updated** after a validation error: don't check for half a set.
- **A timeout or a dropped connection**: retry the **same** call with the **same**
  keys. Items already applied come back `alreadyApplied: true`; nothing is written
  twice. Without keys, read the elements again before trying again.
- **`alreadyApplied` on a call you did not resend**: its keys were used before, and
  this call's data was **not** written. Send the edit again with new keys.
- **"Write limit"**: the hourly limit counts elements, not calls, and nothing was
  updated. Tell the user how many are left and how many the call needed.
- Changing a kind, a direction or a reference can break what uses the element, as
  in `edit-element.md`. A port's direction change is refused while a connector or
  access point can't follow it.
- Signal groups have their own tools (skill `modellar-communication`), and a
  signal-mapping ComSpec is read only: `update_elements` refuses both.
