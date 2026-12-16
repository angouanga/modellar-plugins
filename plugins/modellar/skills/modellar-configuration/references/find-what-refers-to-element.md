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
   - `totalCount` is how many refer to it. When `nextOffset` isn't null, call again
     with `offset: nextOffset` for the next page. Past ~100, summarise by type and
     ask before reading every page.
   - Each item is one referencing element: its `shortName`, `qualifiedName`,
     `elementType`, the fields it refers through (`fieldNames`) and `targets`, what
     it points at. A target with `isElement: true` is the element itself; the
     others are its children (a data element of the interface, an operation …).
3. Answer grouped by type, by short name, with the field ("through Interface") and,
   for a child target, which child ("via DataElement_1"). Never show ids.

Nothing is written, so no confirmation is needed.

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
  list has loaded: **Referenced by (12)**.
- Each row: the referencing element's short name and type, then **through <field>**
  and, when it points at a child, **via <child name>**. Its **ⓘ** ("Information
  about <qualified name>") shows that element in the same dialog; **Back to <name>**
  returns to the list on the same page. Rows can share a short name (an access
  point in each of several runnables): the ⓘ's name, "Information about <qualified
  name>", tells them apart.
- 50 rows a page: **Previous page** / **Next page**, with "1–50 of 4143" beside them.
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
  element is listed too (with **via**). To know who uses the element itself, keep
  the items whose targets include `isElement: true`.
- Only elements the user can read are listed, so the count can differ between users.
- `search_elements` can't do this: it matches names, not the references inside
  other elements.
