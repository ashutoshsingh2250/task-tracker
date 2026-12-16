# CSS color contract

Declare on :root and override on [data-theme="dark"]. Synchronize color-scheme with theme initialization. Expose semantic Tailwind aliases. Components consume tokens only.

| Token | Light | Dark |
|---|---|---|
| canvas | #F5F7FA | #0C1220 |
| surface | #FFFFFF | #151E2E |
| navigation | #111C34 | #080F1D |
| navigation-selected | #253353 | #202E49 |
| navigation-text | #FFFFFF | #FFFFFF |
| primary | #4F46E5 | #A5B4FC |
| primary-hover | #4338CA | #C7D2FE |
| on-primary | #FFFFFF | #101828 |
| primary-subtle | #EEF2FF | #252B50 |
| heading | #101828 | #F1F5F9 |
| body | #344054 | #D8E2F0 |
| secondary | #475569 | #B8C4D8 |
| divider | #E2E8F0 | #2D3B52 |
| control-border | #758196 | #8495B0 |
| focus | #4338CA | #C7D2FE |
| success | #047857 | #6EE7B7 |
| warning | #B45309 | #FCD34D |
| danger | #B91C1C | #FCA5A5 |
| information | #1D4ED8 | #93C5FD |

Map paper to canvas, ink to heading, ink-muted to secondary, rule to divider, signal to primary and ink-on-signal to on-primary. Keep semantic status and priority aliases separate. Use navigation-text or a light focus ring against navy. Use divider for decoration only. Validate normal, hover, focus, selected and error pairs on actual backgrounds. Pair status color with a word or shape.
