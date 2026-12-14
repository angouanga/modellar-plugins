# Convert a value with a compu method

Turn a raw (internal) value into its physical value, or back, with a compu method
or with the conversion of a data type (its compu method, data constraint and unit).
Read-only: nothing is saved.

## 1. MCP route: compute it in the chat

Read the compu method with `search_elements({ modelId, elementType: "CompuMethod",
search: "<name>", includeElementData: true })` (for a data type, read the data type
first: its `compuMethodRef`, `dataConstraintRef`, `unitRef`). Then apply
`internalToPhys.scales` (AUTOSAR TPS Software Component Template, ch. 5.5):

- A limit with no interval type is closed; `INF` / `-INF` is unbounded.
- The first scale whose limits contain the value applies (scales don't overlap,
  except in `BitfieldTexttable`). A `constValue` is the result; else
  `numerator` / `denominator`, coefficients lowest power first
  (`[offset, factor]` / `[1]` → `offset + factor·x`).
- No scale matches: `defaultValue` if there is one, otherwise the method doesn't
  apply.
- `BitfieldTexttable`: every scale where `(value & mask)` lies within its limits
  applies; join their texts with `|`.
- Back to raw: use `physToInternal` when there is one; else invert a linear scale;
  a text gives its scale's `inverseValue`, else the scale's lower limit. A rational
  function of higher degree has no inverse.

When the user wants to see it, or the rules don't settle a case, use the visual
route: the app's converter does exactly this.

## 2. Visual route: Tools → Compu Method converter

1. Menubar **Tools** → **Compu Method converter**. (Or a compu method row's **⋯**
   → **Open in converter**, or **Open in converter** in a compu method's or data
   type's information dialog: it opens with that element picked.)
2. Tabs **Compu method** / **Data type**: pick the source in the picker below
   ("Select a compu method..." / "Select a data type..."). A data type uses its
   compu method, its data constraint and its unit.
3. **Raw to physical:** type in **Raw (internal) value** (a number; `0x1F` hex
   works). **Physical to raw:** type in **Physical value** (a number, or a text of a
   text table; for a bitfield `A|B`).
4. Read the results in the **Raw to physical result** and **Physical to raw
   result** boxes, with notes under them: the scale used ("Scale 2"), "Default
   value: outside every scale", how a raw value was found, "Rounded: n" when it
   isn't whole, and, for a data type, **Inside the data constraint** or **Outside
   the data constraint: …**.
5. The **Scales** table below highlights the scale the raw value matched.

## Traps

- "Pick a compu method." / "This data type has no compu method …": nothing to
  convert yet. A data type without a compu method uses its values as they are.
- "Cannot be reversed …": the method's formula has no inverse in AUTOSAR and it
  has no physical-to-internal conversion.
