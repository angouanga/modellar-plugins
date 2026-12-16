# Find what refers to an element ("Referenced by")

List the elements that point at one element or at anything inside it: the ports
that use an interface, the data elements typed by a data type, the RTE events that
start a runnable, and so on. Use it before a change or a rename that could break
them, or to answer "where is this used?". Read-only.

## Where am I?

- Any designer page (URL contains `/designer/<model>/`) will do. The configuration
  tables are under `/designer/<model>/configuration/…`.
- The information dialog is open when a dialog titled **"<Type>: <short name>"**
  shows; its **Referenced by** section is collapsed until clicked.

## 1. MCP route (default): answer in the chat

1. Find the element and its id: `search_elements({ modelId, search: "<name>", limit: 10 })`.
   When several match, ask which one (show their qualified names).
2. `list_referencing_elements({ modelId, elementId, limit: 50 })`.
   - `groups` counts every referencer by `pointsAt` and `elementType`, whatever the
     filter: `pointsAt: "element"` points at the element itself, `"children"` only at
     one of its children (a data element of the interface, an operation …). On a
     big element read `groups` first, then ask for one group:
     `list_referencing_elements({ modelId, elementId, pointsAt: "element", elementType: "PortPrototype" })`.
   - `totalCount` is how many match the filter. When `nextOffset` isn't null, call
     again with `offset: nextOffset` for the next page. Past ~100, summarise by type
     and ask before reading every page.
   - Each item is one referencing element: its `shortName`, `qualifiedName`,
     `elementType`, `pointsAt`, the fields it refers through (`fieldNames`) and
     `targets`, what it points at (`isElement: true` is the element itself).
   - Two items with the same `qualifiedName` are the same element staged twice (two
     files or batches): tell them apart by `sourceFile` and `batchName`.
3. Answer grouped by type, the element's own referencers first, by short name with
   its owner (the parent in the qualified name: "DataReadAccess_Speed in
   Runnable_Read"), the field ("through Interface") and, for a child target, which
   child ("via DataElement_1"). Never show ids.

Nothing is written, so no confirmation is needed.

**What nothing uses** (cleanup after an import: "which data types are unused?"):
`list_unused_elements({ modelId, elementType: "DataType", limit: 50 })` lists the
elements of that type that nothing outside them refers to, neither the element nor
anything inside it, by qualified name with `sourceFile`. A delete would break nothing
for them, but check one with `get_deletion_impact` before suggesting to delete it, and
say that references held only by name (a PDU's frame mappings) aren't seen. Some
types are never referenced by design (access points, ComSpecs): asking for those
lists them all. An element used only by other unused ones shows up once those are
deleted: after a cleanup, call again. One call checks the whole type (a few seconds
on a full import).

## 2. Visual route: the information dialog

### Open it

- **Configuration table, fastest:** the row's **⋯** menu (**Actions for <name>**)
  → **Referenced by**. The information dialog opens with the **Referenced by**
  section open, above the element's fields.
- **From the information dialog** (any way of opening it, see
  `see-element-information.md`): click **Referenced by** (below the fields) to open
  the section. It loads only when opened.

### Read it

- The heading reads **Referenced by** while collapsed. The count appears once the
  section has loaded: **Referenced by (4143)**.
- Inside, one collapsible group per type for what points at the element itself,
  e.g. **Port Prototypes (1)** (a lone group opens by itself). Below them,
  collapsed, **Through its children (4142)**: what points only at one of its
  children, again one group per type (**Access Points (2071)**, **Com Specs
  (2071)**). Each group loads its rows when opened.
- Each row: the referencing element's short name and **in <owner>** (the parent in
  its qualified name), then **through <field>** and, when it points at a child,
  **via <child name>**. When the same qualified name appears twice (the element
  staged from two files or batches), those rows add **batch <name> · <source
  file>**. Its **ⓘ** ("Information about <qualified name>") shows that element in
  the same dialog; **Back to <name>** returns to the same open groups and pages.
- 50 rows a page per group: **Previous page of <group>** / **Next page of
  <group>**, with "1–50 of 2071" beside them.
- Nothing refers to it: "No element refers to this one or to anything inside it."

## Report

How many elements refer to it, grouped by type, with the names (or the first ones
and the count when there are many), and through which field. When the user asked
because of a change, say which of them the change would affect.

## Traps

- **References held only by name are not listed.** The list comes from the model's
  dependency links. A PDU's frame mappings and communication ports refer by path
  with no link, so they are missing; the dialog says so under the list. After a
  rename, an empty list doesn't prove that no field still holds the old path.
- **Children count.** A referencer of a data element, an operation or a port of the
  element is listed too, under **Through its children** (`pointsAt: "children"`). To
  know who uses the element itself, read the other groups (`pointsAt: "element"`).
- Only elements the user can read are listed, so the count can differ between users.
- `search_elements` can't do this: it matches names, not the references inside
  other elements.
