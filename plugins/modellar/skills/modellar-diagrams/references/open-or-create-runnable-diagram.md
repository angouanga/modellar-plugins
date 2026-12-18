# Open or create the diagram of a runnable, and show its access points

A runnable diagram shows one runnable of an atomic component: a frame with the
component, its internal behavior and the runnable in its header, the component's
ports on the frame's border, and the runnable's **access points** inside it. Each
access point is joined by a line to the port it uses. A model has at most one such
diagram per runnable, and it starts empty: every port and access point hidden.

Finding and opening go through the Modellar MCP connector and the address bar, and
so does showing access points. **Creating** the diagram happens in the UI: no
Modellar tool creates diagrams.

## 1. Where am I?

Current URL: `https://<host>/designer/{modelId}/...`. Take `{modelId}` from it.

| URL contains                                    | You are on                     |
| ----------------------------------------------- | ------------------------------ |
| `/diagram/runnable-entity/<diagramId>`          | a runnable diagram             |
| `/diagram/atomic-sw-component-type/<diagramId>` | the component's atomic diagram |

On a runnable diagram, the top-left button shows its name,
`"<component> / <runnable>"`. If that is the runnable asked for, tell the user they
are already there and stop.

## 2. MCP route (default)

1. **Find the runnable.**
   `search_elements({ modelId, elementType: "Runnable", search: "<name>" })`.
   Several matches: ask which one, showing each `qualifiedName` (it starts with the
   component's path). None: the runnable doesn't exist; offer to create it (skill
   `modellar-configuration`).
2. **Find its diagram.**
   `list_diagrams({ modelId, diagramType: "RUNNABLE_ENTITY", stagedElementId: "<the runnable's id>" })`.
3. **Found:** open its `pagePath` (skill `modellar-navigation`). Opening needs no
   confirmation.
4. **None:** create it with the visual route, section 4.

**Show access points** (once the diagram exists):
`set_node_visibility({ diagramId, frame: "<runnable name>", visible: true })` shows
every access point, or `nodes: ["<access point name>", …]` some of them. Each new
one goes in the column on its port's side, and its port is shown on the frame, so
its line appears. `get_diagram_layout({ diagramId })` reads the result. Ports with
no access point: `set_port_visibility` on the frame, as on any diagram (task
`change-diagram-layout.md`).

## 3. Visual route: open an existing diagram

Any of these opens it:

- **From the atomic diagram:** double-click the runnable's node ("Double-click to
  open the runnable diagram"), or open its menu (**Actions for <runnable>**) and
  click **Open Runnable Diagram**. If the diagram doesn't exist yet, this creates
  it and opens it; no form, no confirmation step.
- **From the Diagram menu:** in the top menubar, click **Diagram**, then **Manage
  Runnable Diagrams**. The dialog **Manage Runnable Diagrams** lists the diagrams,
  each named `"<component> / <runnable>"`. Type in **Search by component or
  runnable...**, then click the row button **"Open <name>"**. Never click the trash
  icon next to it (**Delete diagram <name>**): it deletes the diagram at once.

## 4. Visual route: create the diagram

1. **Diagram** → **Manage Runnable Diagrams**, then **Create Diagram** in the
   dialog footer.
2. The dialog **Create Runnable Diagram** opens ("Pick the runnable. If you already
   have a diagram for it, that one opens.").
3. Pick **Software Component**, then **SWC Internal Behavior**, then **Runnable
   Entity**.
4. Tell the user what you're creating and wait for go. Then click **Create
   Diagram**. The new diagram opens, named `"<component> / <runnable>"`.

## 5. Visual route: show access points, or create one

1. Click the frame's header and open the properties panel on the right. Its tabs:
   **Properties**, **Ports**, **Access Points**.
2. **Access Points** lists every access point of the runnable. Each row's eye
   (**Show access point <name> in the diagram**) shows it in the column on its
   port's side, with its port and line.
3. **Create an access point where you want it:** right-click an empty spot inside
   the frame. A small menu **Create here** opens; click **Create access point
   here**. The access point form opens with the runnable filled in (skill
   `modellar-configuration`, element AccessPoint: pick the **Access Type** first,
   then the **Port**, which lists only the ports that fit). Stop before **Create
   Access Point** and wait for go. The new access point appears where you
   right-clicked. The frame's menu (**Actions for <runnable>**) has the same
   **Create access point**, placed at a free spot.

## 6. Report

Say which diagram is open, or that you created it, and which access points and
ports are now shown.

## Traps

- **Layout moves need Save Diagram.** Showing an access point is saved at once;
  dragging boxes afterwards is not, until **Save Diagram**.
- **A portless access point** (a local variable read or write, an internal
  trigger) has no port: it is shown in the middle column, with no line.
- **"… is not linked to its internal behavior …"** on opening: the runnable was
  imported without finding its behavior. The diagram can't be drawn; report it.
- The diagram is for atomic components only. A composition has no runnables.
