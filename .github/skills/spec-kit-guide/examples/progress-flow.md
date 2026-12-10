# Progress Flow Example

Use this diagram fragment and its evidence rules when shaping the read-only response.

## Progress Flow

Include one small fenced `mermaid` diagram using `flowchart LR`, rectangular boxes and connecting
arrows. Keep five to seven short stage labels, adapting this outline to the installed workflow:

```mermaid
flowchart LR
   spec["Specify"] --> plan["Plan"] --> tasks["Tasks"] --> work["Implement"] --> verify["Verify / converge"] --> deliver["Review / deliver"]
```

Mark the evidence-supported current box with `NOW:`, the recommended next box with `NEXT:` when
different, and include a short blocker in the current label when useful. Mark completion only when
supported, not because an artifact exists. If the current stage is unknown, say so instead of placing
a misleading marker. Optional clarification/checklist/analysis stages may be omitted or shown as
dashed side paths; arrows are orientation, not permission to skip prerequisites or approval gates.

Always include a plain-text current/next summary below the diagram as a fallback for clients that
do not render Mermaid. Rendering depends on the chat client; do not claim editor support was tested.
Use only a fenced diagram, with no HTML, clickable actions or external rendering/upload service.
