---
name: explain
description: Write the html explainer, one page that goes from an overview to detail in diagrams. Use it only when I chose the html page, never unasked.
---

# Writing the html explainer

(audience: agents)

Write one html page for the topic I chose. Follow these steps in order.

1. Copy `template.html`, which sits beside this file, and fill it. Keep its stylesheet and its tab markup as they are.
2. Open on an overview tab, and add one tab for each level of detail below it. Each tab goes one level deeper than the one before. Write at most four tabs.
3. Make each tab mostly diagrams, with a sentence or two of text. Draw one diagram for each flow, never one crowded diagram for several.
4. Draw every diagram as inline svg, so the page needs no script.
5. Put a key beside every diagram. It names each colour, line style and marker the diagram uses, one row each. An unexplained colour, dotted line or red marker reads as an error.
6. Name every thing by its real name, never by a stand-in such as "kind A", "type 1" or "the first one".
7. Write one file with no script and nothing fetched from another address: no `src=` or `href=` to a url, no `@import`, no `url(`, no web font.
8. Write the file to the system temp folder, named for the topic: `${TMPDIR:-/tmp}/explain-<topic-in-lowercase-words-joined-by-hyphens>.html`. Say its path in one line, and say nothing more about its contents.

When I ask about one tab, answer about that tab and change only that tab.
