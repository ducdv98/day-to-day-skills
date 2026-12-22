# HTML Report Format

One HTML file with everything inline: CSS in a `<style>` block, diagrams as HTML and inline SVG. No CDN, web fonts, external images or scripts, so it opens offline and nothing about the codebase leaves the machine.

Escape `<`, `>` and `&` in anything taken from the code, such as `Repository&lt;Order&gt;`.

## Scaffold

Start from this and add to it as the diagrams need:

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Architecture review: {{repo name}}</title>
    <style>
      :root { --ink: #0f172a; --muted: #64748b; --line: #cbd5e1; --leak: #dc2626; --accent: #047857; }
      * { box-sizing: border-box; }
      body { margin: 0; background: #fafaf9; color: var(--ink); font: 16px/1.55 system-ui, sans-serif; }
      main { max-width: 1080px; margin: 0 auto; padding: 48px 24px; }
      h1, h2 { font-family: Georgia, serif; line-height: 1.2; }
      article, .top { background: #fff; border: 1px solid var(--line); border-radius: 10px; padding: 28px; margin: 32px 0; }
      .legend, .badges { display: flex; flex-wrap: wrap; gap: 8px 20px; font-size: 14px; }
      .badge { padding: 2px 10px; border-radius: 99px; background: #e2e8f0; color: #334155; }
      .strong { background: #d1fae5; color: #065f46; }
      .exploring { background: #fef3c7; color: #92400e; }
      .files { font: 13px/1.6 ui-monospace, monospace; color: var(--muted); overflow-wrap: anywhere; }
      .compare { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin: 20px 0; }
      .compare > * { min-width: 0; }
      @media (max-width: 760px) { .compare { grid-template-columns: 1fr; } }
      figure { margin: 0; padding: 16px; border: 1px solid var(--line); border-radius: 8px; }
      figcaption { font-size: 13px; font-weight: 600; margin-bottom: 12px; }
      figure svg { display: block; width: 100%; height: auto; }
      svg text { font: 13px system-ui, sans-serif; fill: var(--ink); }
      .module { fill: #fff; stroke: var(--ink); stroke-width: 1.5; }
      .deep { fill: var(--ink); }
      svg .on-deep { fill: #fff; }
      .inner { fill: none; stroke: #94a3b8; }
      .seam { stroke: var(--muted); stroke-width: 1.5; stroke-dasharray: 5 4; }
      .call { fill: none; stroke: var(--ink); stroke-width: 1.5; }
      .leak { fill: none; stroke: var(--leak); stroke-width: 2; }
      .adr { background: #fffbeb; border-left: 4px solid #d97706; padding: 10px 14px; }
    </style>
  </head>
  <body>
    <!-- Arrowheads, defined once and shared by every diagram -->
    <svg width="0" height="0" style="position: absolute" aria-hidden="true">
      <defs>
        <marker id="call-head" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0 10 5 0 10z" fill="#0f172a" /></marker>
        <marker id="leak-head" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0 10 5 0 10z" fill="#dc2626" /></marker>
      </defs>
    </svg>
    <main>
      <header>...</header>
      <section id="candidates">...</section>
      <section id="top-recommendation" class="top">...</section>
    </main>
  </body>
</html>
```

## Header

Repo name, date, the commit and area scanned, and a compact legend: outlined box = module, dark box = deep module, dashed line = seam, red arrow = leakage. No introduction; go straight to the candidates.

## Candidate card

The diagrams carry the weight. Each candidate is one `<article>` with an `id`, in this order:

1. **Title**: names the deepening, e.g. "Collapse the Order intake pipeline".
2. **Badges**: strength (`Strong`, `Worth exploring` or `Speculative`), and the dependency category from codebase-design (`in-process`, `local-substitutable`, `ports & adapters` or `mock`).
3. **Files**: the files involved, with line numbers where they are the evidence.
4. **Before / After**: two diagrams side by side.
5. **Problem**: one sentence on what hurts.
6. **Solution**: one sentence on what changes.
7. **Wins**: bullets of about six words, in terms of locality, leverage and tests, e.g. "Tests hit one interface", "Pricing stops leaking across the seam".
8. **ADR callout**, if it contradicts one: which ADR, and why it's worth reopening.

If a diagram needs a paragraph to be understood, redraw the diagram.

## Diagram patterns

Pick the one that shows the point; candidates with different problems should look different.

- **Boxes and arrows**: dependencies or call flow, "X calls Y calls Z, and Z leaks back". Before: the tangle, leaks in red. After: one dark box with its former modules faint inside it.
- **Cross-section**: a call passing through stacked bands. Before: many thin bands doing little. After: one thick band.
- **Mass**: two rectangles per module, interface and implementation. Before: nearly the same height. After: a short interface on a tall implementation.
- **Call-tree collapse**: nested boxes for a tree of calls, collapsed into one box with the now-internal calls faint inside.
- **Sequence**: vertical lifelines, for "six round trips become one".

Boxes and arrows in SVG:

```html
<svg viewBox="0 0 420 150" role="img" aria-label="OrderHandler calls OrderRepo, which leaks into PricingClient">
  <rect class="module" x="10" y="50" width="110" height="46" rx="4" />
  <text x="65" y="78" text-anchor="middle">OrderHandler</text>
  <rect class="module" x="155" y="50" width="110" height="46" rx="4" />
  <text x="210" y="78" text-anchor="middle">OrderRepo</text>
  <rect class="module" x="300" y="50" width="110" height="46" rx="4" />
  <text x="355" y="78" text-anchor="middle">PricingClient</text>
  <path class="call" d="M120 73H153" marker-end="url(#call-head)" />
  <path class="leak" d="M265 73H298" marker-end="url(#leak-head)" />
  <text x="282" y="42" text-anchor="middle">leak</text>
</svg>
```

Rules that keep hand-drawn SVG readable:

- Keep each diagram to about eight boxes. Leave out modules that don't matter to the point.
- SVG text doesn't wrap. Allow about 8 units of width per character at 13px, and widen the box or split long names over two `<text>` lines.
- Lay boxes out on a grid, and route arrows through the gaps rather than across boxes or labels.
- Use the same scale for before and after, with a `viewBox` around 420 wide.
- Never rely on colour alone: label the leak.
- Keep every label inside the `viewBox`, with a margin of at least 10 units. Text past its edge is clipped or spills out of the diagram at any page width.

## Top recommendation

One card: the candidate's name linked to its card, and one sentence on why it comes first.

## Tone

Plain and short: no hedging, no preamble. Architectural words come from codebase-design, and the domain's names from `GLOSSARY.md`.

- **Use exactly:** module, interface, implementation, depth, deep, shallow, seam, adapter, leverage, locality.
- **Don't substitute:** component, service or unit for module; API or signature for interface; boundary for seam.
- **Fits:** "Order intake is shallow: its interface nearly matches its implementation." "Two adapters justify the seam: HTTP in production, in-memory in tests."
- **Doesn't:** "easier to maintain", "cleaner code". Name the gain instead.
