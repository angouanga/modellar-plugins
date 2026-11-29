# Signal groups of a PDU

List, create and change the **signal groups** of a PDU: a named set of at least
two of its signals (an I-SIGNAL-GROUP). An SWC port's **record** data element is
then connected to a group as one, each record field paired with one signal of
the group (task `map-port-to-pdu.md`, "A signal group").

A group comes from the imported ARXML (**Imported**) or is made in the app
(**Made here**). Only a group made here can be changed. The export writes a group
made here as an I-SIGNAL-GROUP, its SYSTEM-SIGNAL-GROUP and its mapping into the
PDU.

## 1. Where am I?

- The System Description editor (task `find-pdus-and-signals.md`, section 1),
  tab **PDU based**. **Expand** a PDU's row: under its signal layout, the section
  **Signal groups (<n>)** lists its groups, each with its badge **Imported** or
  **Made here**, "<n> signals", and one badge per member signal. "PDU <PDU> has no
  signal groups." when there is none.
- The editor opened as a panel on a diagram is view only: **Edit** first, or the
  **New signal group** button isn't there.

## 2. MCP route (default)

**List**: `get_pdu({ modelId, pduId })`, its `signalGroups`: each with `id`,
`shortName`, `qualifiedName`, `origin` (`imported` or `designer`), `signals` (the
member signals) and `systemSignalGroupRef`.

**Create**:

1. `get_pdu` for the PDU's `signals` (their `id`s) and its existing
   `signalGroups` (the name must be new).
2. **Summary and go**: PDU, group name, its signals in order. It goes into the
   PDU's own batch: no batch to ask for. Wait for go.
3. `create_signal_group({ modelId, pduId, name, busDataIds: [<at least two signal ids>] })`.
4. Read it back with `get_pdu`: the group is in `signalGroups`, `origin`
   `designer`.

**Change the signals of a group made here**: no MCP tool yet; use the visual
route.

Then show it: the System Description page (`pagePath` of `get_pdu`); tell the
user to search the PDU's name and **Expand** its row.

## 3. Visual route

1. Open the editor, search the PDU in **Search PDUs, frames, ECUs...**, click
   **Expand** on its row. Scroll to **Signal groups**.
2. **Create**: click **New signal group** (disabled, with the tooltip "A signal
   group needs at least two signals of the PDU", when the PDU has fewer than two
   signals). Dialog **New signal group**:
   - **Name** (placeholder `SG_Example`): a letter, then letters, digits or `_`.
     Messages: "A letter, then letters, digits or _", "PDU <PDU> already has a
     signal group of this name".
   - **Signals (<n> chosen, at least 2)**: one checkbox per signal of the PDU, by
     name. The order you tick them in is the group's order.
   - Summarise and wait for go. **Create** (reads **Saving…**). Toast **Signal
     group <name> created**; failure: **Signal group not created** with the
     reason.
3. **Change the signals** (a group **Made here** only): the pencil button on its
   row, named **Edit signals of <group>**. Dialog **Edit signals of <group>**: the
   name is read only; tick or untick signals (at least two). **Save signals**.
   Toast **Signals of <group> changed**, or **Signals not changed** with the
   reason.

## 4. Report

The PDU, the group's name and its signals, and that it can now be connected to a
record data element on the ECU diagram (task `map-port-to-pdu.md`).

## Traps

- **An imported group can't be changed** in the app: it has no pencil or trash
  button.
- **A group connected to a port can't change its signals**: "Signal group <group>
  is connected to <n> port(s) on the ECU diagram, whose record fields are paired
  with its current signals. Delete those connections first." Connections can't be
  deleted yet (task `map-port-to-pdu.md`, Traps), so get the signals right first.
- **Deleting a group doesn't work yet.** The trash button **Delete signal group
  <group>** opens a delete dialog whose button reads **Delete (not available
  yet)**, disabled. Say so.
- **Names**: unique on the PDU and among the other groups of the model's signal
  package; `create_signal_group` refuses a taken name, a signal that is not the
  PDU's, and a signal given twice.
- **The batch is the PDU's**: refused when it belongs to another user.
- **`stage_element` and `update_staged_element` refuse a signal group**, imported
  or made here: create it with `create_signal_group`, change its signals in the
  app (visual route, step 3).
- Name a group after the record data element it will carry (`SG_<data
  element>`, or the data element's own name): the connect dialog then picks that
  data element by itself.
