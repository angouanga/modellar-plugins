# See an element's information

Show the user what an element is: its fields, what it references (data type,
interface, compu method, unit …) and, for some types, its children. Read-only.

## 1. MCP route (default): answer in the chat

- `search_elements({ modelId, search: "<name>", includeElementData: true, limit: 10 })`
  gives the element and its stored fields. A reference is stored twice: `<x>Ref`
  (the qualified name) and `<x>Id`. Look the target up by its name, not by the id.
- Children: `search_elements` with `qualifiedNamePrefix: "<qualified name>/"`
  (`find-in-tables.md`).
- What refers to it: `list_referencing_elements` (`find-what-refers-to-element.md`).
- Never show ids to the user. Name elements by their short name, and give the
  qualified name when two could be confused.

## 2. Visual route: the information dialog

Every place opens the **same** movable, resizable dialog titled
**"<Type>: <short name>"** (e.g. "Data Type: AppType_1_Speed"), with the qualified
name under the title.

### Open it

- **Configuration table:** the row's **⋯** menu (**Actions for <name>**) →
  **Information**, or **Referenced by** to open it at that section.
- **A form's picker** (data type, compu method, unit, data constraint, interface):
  the **ⓘ** button next to the picked value, named **"Information about <qualified
  name>"**. It opens above the form; closing it returns to the form unchanged.
- **Diagram:** a node's **⋮** menu → **Show Details**; a port's right-click menu →
  **Show Info** (the port) or **Interface Details** (its interface); a connection's
  toolbar → **Show data** (disabled on an ECU mapping with several ComSpecs).

### Read it

- Fields are a list of label and value. Ids are never shown.
- A reference shows the target's short name and its own **ⓘ** ("Information about
  <qualified name>"). Clicking it shows the target **in the same dialog**;
  **Back to <name>** returns. "(not resolved)" means the reference's target isn't
  in the model.
- By type:
  - **Data type:** a **Conversion** section with its compu method, data constraint
    and unit, each with a one-line summary, and **Open in converter**.
  - **Compu method:** category, unit, display format and the **Internal to
    physical** scales table (lower and upper limit, `[` closed `(` open, constant or
    formula, label, mask), plus **Physical to internal** when the method has one,
    the default value, and **Open in converter**.
  - **Port interface:** an **Elements** section listing its data elements,
    operations, mode groups, parameters or triggers, each with an ⓘ.
  - **SW component type:** **Ports** (direction, interface) and **Internal
    behaviors**, each with an ⓘ.
- **Referenced by** (collapsed, below the fields): the elements that refer to this
  one, grouped by type, then those that refer only to its children, loaded when
  opened. See `find-what-refers-to-element.md`.
- **Open edit page** (top right) goes to the element's edit page and closes the
  dialog.

## Traps

- The dialog is read-only. To change something, use **Open edit page** or
  `edit-element.md`.
- "Other fields" lists whatever the type view didn't show; it's absent when there
  is nothing left.
