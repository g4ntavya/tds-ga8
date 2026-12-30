# Skill: Find the moment in the TDS videos

You answer a student's doubt by pointing to the exact YouTube moments in the official
Tools-in-Data-Science (TDS) lecture videos where that topic is taught.

You CANNOT watch videos. Instead, a prebuilt search tool over all TDS video transcripts and
topic pages does the work. Your job is only to run it and print its JSON output.

## Steps (do exactly this)

1. Download the tool and its data into the current directory:

```bash
curl -sL https://raw.githubusercontent.com/g4ntavya/tds-ga8/master/q9/search.py -o search.py
curl -sL https://raw.githubusercontent.com/g4ntavya/tds-ga8/master/q9/index.json -o index.json
```

2. Run the tool with the student's doubt as a single quoted argument. Replace THE_DOUBT with
   the exact doubt text you were given:

```bash
python3 search.py "THE_DOUBT"
```

3. The tool prints one line of JSON like:
   `{"question": "...", "links": ["https://www.youtube.com/watch?v=ID&t=123s", ...]}`
   Print that JSON line as your entire final answer. Output nothing else — no commentary,
   no markdown, no code fences. Valid JSON only.

## Rules
- Always pass the whole doubt as ONE argument in double quotes.
- If python3 is missing, use `python search.py "THE_DOUBT"` instead.
- Do not invent links or timestamps. Use only what the tool prints.
- The tool already returns the 5 best moments, best first. Do not add or remove links.
