# Map data types: data type mapping sets

Say which **implementation data type** each **application data type** is
implemented as, and which implementation type carries each **mode declaration
group**'s values. The maps live in a **data type mapping set**; a set applies where
it is linked: on an SWC internal behavior (atomic components), or on a composition
or parameter SWC type itself. A set that nothing links to does nothing.

Use it when the user asks to map an application type, to fix "unmapped" types or a
mode group with no (or two) mode request maps, to create or change a mapping set,
or to link a set to a behavior or a composition.

## Where am I?

- `…/configuration/data-type-mapping-sets`: the sets (heading **Data Type Mapping
  Sets**).
- `…/configuration/data-type-maps`: every map of the model, one row per map
  (**Data Type Mappings**).
- A dialog titled **Data Type Mappings — <name>** or **Data Type Mapping Sets —
  <name>**: the same lists, limited to one component or behavior.

## 1. MCP route (default)

1. **Find the owner and its sets.** `search_elements` for the behavior (atomic SWC)
   or the SwComponent (Composition, RootComposition or Parameter) with
   `includeElementData: true`. Its `dataTypeMappingRefs` lists the sets it uses
   (qualified names). A key that is **missing** (not an empty list) means the
   element was imported before mapping sets were read: its sets are unknown, so
   tell the user to re-import its ARXML file before linking anything.
2. **Read the sets.** `search_elements({ elementType: "DataTypeMappingSet",
   includeElementData: true })`. Each has `dataTypeMaps` (`applicationDataTypeRef`,
   `implementationDataTypeRef`) and `modeRequestTypeMaps` (`modeGroupRef`,
   `implementationDataTypeRef`). Call `describe_element_type` for
   `DataTypeMappingSet` before writing.
3. **Check the rules** before you propose a map:
   - the source is an application type (`ApplicationPrimitiveDataType`,
     `ApplicationArrayDataType`, `ApplicationRecordDataType`), the target an
     `ImplementationDataType`;
   - within all the sets one owner uses, an application type maps to **exactly
     one** implementation type;
   - a mode group's target is a `Value` implementation type (unsigned integer), and
     each mode group of the owner's mode switch ports needs **exactly one** mode
     request map;
   - the categories fit: an application `Value`/primitive to a `Value` (or a
     `TypeReference` to one), an array to an `Array`, a record to a `Structure`.
4. **Summary and go.** Show the set, the maps you add or change, and (if any) the
   owner you link it to. Wait for the user's go.
5. **Write.**
   - New set: `stage_element` with `elementType: "DataTypeMappingSet"`,
     `packagePath`, `shortName`, `sourceFile`, and the map lists. The user picks
     the batch.
   - Change a set: `update_staged_element` with the **whole** `dataTypeMaps` (or
     `modeRequestTypeMaps`) list: the list you send replaces the stored one. Leave
     a list out to keep it as it is.
   - Link a set: `update_staged_element` on the behavior or the SwComponent with
     the **whole** `dataTypeMappingRefs` list (the existing refs plus the new one).
     An empty list unlinks every set; leaving the key out keeps them.
6. Check with `search_elements` that the change is there, then offer the page
   **Data Type Mappings** to see the result and its remaining issues.

## 2. Visual route

### See what is mapped and what is missing

1. **Configuration** → **Types** → **Data Type Mappings** (whole model), or, for one
   owner, its row's **⋯** on **SW Component Types** or **SWC Internal Behaviors**
   → **Open Data Type Mappings**.
2. The line above the table counts sets, maps, errors and warnings. Column
   **Issues** shows each map's errors and warnings; filter **Issues** → **With
   issues**, **Kind** → **Data type** / **Mode request**.
3. Scoped to an owner only: the boxes **Application types with no map** and **Mode
   groups of mode switch ports with no mode request map**, each line with an **Add
   map** button.

### Add a map for an unmapped type

1. In the scoped dialog, click **Add map** on the type's line.
2. The owner names one set: it opens in **Edit Data Type Mapping Set** with the new
   map filled in. Several sets: pick one in **Add the map to which set?**. None: a
   toast says so; create a set first and link it (below).
3. Check the filled **Implementation Data Type** (the picker lists only the types
   that fit), then **Update Mapping Set**.

### Create or edit a set

1. **Configuration** → **Types** → **Data Type Mapping Sets** → **New Mapping Set**
   (dialog **Create New Data Type Mapping Set**), or a row's **⋯** → **Edit**.
2. Fill **Staging Batch**, **Short Name**, **Package Path**, **Source File**.
3. **Data Type Maps**: **Add data type map**, then per map **Application Data
   Type** and **Implementation Data Type**. **Mode Request Type Maps**: **Add mode
   request type map**, then **Mode Declaration Group** and **Implementation Data
   Type**. The trash buttons remove a map.
4. Submit: **Create Mapping Set** / **Update Mapping Set**.

### Link a set to a behavior or a composition

1. Edit the behavior (**SWC Internal Behaviors** → row **⋯** → **Edit**), or the
   composition or parameter SWC type (**SW Component Types** → row **⋯** →
   **Edit**). Atomic SWC types don't show the field: link the set on their
   behavior.
2. Section **Data Type Mapping Sets**: pick in **Add a mapping set** ("Select a
   data type mapping set..."); the **×** next to a linked set unlinks it.
3. Save the form as usual.

Row menus elsewhere: a set's **⋯** → **Open Mappings** (its maps), **Information**;
a map's **⋯** → **Edit Mapping Set**, **Mapping Set Information**, **Application
Type Information** (or **Mode Group Information**), **Implementation Type
Information**.

## Report

The set and its maps as they are now, the owner they apply to, and the issues the
**Data Type Mappings** page still shows for it.

## Traps

- The section says "… was imported before mapping sets were read …" instead of the
  picker: that element's sets are unknown. Re-import its ARXML file; don't link a
  set over it.
- "Named but not found in this model: …" above the maps: the owner names a set
  that isn't in the model (another file not imported). Maps from it are missing.
- The **Add map** buttons and the missing-type boxes show only in the dialog opened
  from an owner's row, not on the whole-model page.
- Two sets of one owner may map the same application type differently: that is an
  error, even though each set alone is fine.
